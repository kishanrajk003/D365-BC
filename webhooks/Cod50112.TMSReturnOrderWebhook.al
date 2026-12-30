codeunit 50112 "TMS Return Order Webhook"
{
    TableNo = "Sales Header";

    // Sends a Sales Return Order (header, lines and lot/serial tracking) to Odoo so it can plan the pickup.
    //  - automatically when a return order is RELEASED
    //  - on demand with the "Send to Odoo (TMS)" button on the Sales Return Order page
    //
    // The endpoint name below is a PROPOSAL. Odoo's Swagger currently has only /items, /customers and /locations,
    // so agree the return-order endpoint and payload with the Odoo team.

    // ---------------------------------------------------------------
    // 1. Trigger: a return order is released
    // ---------------------------------------------------------------
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Release Sales Document", 'OnAfterReleaseSalesDoc', '', false, false)]
    local procedure OnAfterReleaseSalesDoc(var SalesHeader: Record "Sales Header"; PreviewMode: Boolean)
    begin
        if PreviewMode then
            exit;
        if SalesHeader."Document Type" <> SalesHeader."Document Type"::"Return Order" then
            exit;

        if SalesHeader."Lost In Transit" then
            exit;

        QueueWebhook(SalesHeader);
    end;

    // BC does not allow an HTTP call while the release is still being saved,
    // so the send runs in the background right after the release is committed.
    local procedure QueueWebhook(SalesHeader: Record "Sales Header")
    begin
        TaskScheduler.CreateTask(
            Codeunit::"TMS Return Order Webhook", 0, true, CompanyName(),
            CurrentDateTime() + 3000, SalesHeader.RecordId);
    end;

    // ---------------------------------------------------------------
    // 2. Send: runs in the background task, and from the button (Rec = the return order)
    // ---------------------------------------------------------------
    trigger OnRun()
    begin
        if not Rec."Lost In Transit" then
            SendWebhook(Rec);
    end;

    local procedure SendWebhook(SalesHeader: Record "Sales Header")
    var
        SalesLine: Record "Sales Line";
        Client: HttpClient;
        Content: HttpContent;
        Headers: HttpHeaders;
        Response: HttpResponseMessage;
        JsonObject: JsonObject;
        LinesArray: JsonArray;
        JsonText: Text;
    begin
        // Build payload
        JsonObject.Add('systemId', LowerCase(Format(SalesHeader.SystemId, 0, 4)));
        JsonObject.Add('number', SalesHeader."No.");
        JsonObject.Add('externalDocumentNo', SalesHeader."External Document No.");
        JsonObject.Add('customerNo', SalesHeader."Sell-to Customer No.");
        JsonObject.Add('customerName', SalesHeader."Sell-to Customer Name");
        JsonObject.Add('status', Format(SalesHeader.Status, 0, 9));
        JsonObject.Add('postingDate', Format(SalesHeader."Posting Date", 0, 9));

        SalesLine.SetRange("Document Type", SalesHeader."Document Type");
        SalesLine.SetRange("Document No.", SalesHeader."No.");
        SalesLine.SetRange(Type, SalesLine.Type::Item);
        if SalesLine.FindSet() then
            repeat
                LinesArray.Add(BuildLine(SalesLine));
            until SalesLine.Next() = 0;
        JsonObject.Add('lines', LinesArray);

        JsonObject.WriteTo(JsonText);

        // Write JSON to content
        Content.WriteFrom(JsonText);

        Content.GetHeaders(Headers);
        Headers.Clear();
        Headers.Add('Content-Type', 'application/json');

        // Authentication: shared secret configured in Odoo (TMS / BC Sync -> Configuration)
        Client.DefaultRequestHeaders.Add('X-BC-Webhook-Secret', 'test');

        // Odoo uses this to ignore duplicates
        Client.DefaultRequestHeaders.Add('X-Idempotency-Key',
            LowerCase(Format(SalesHeader.SystemId, 0, 4)) + '-' + Format(CurrentDateTime(), 0, '<Year4><Month,2><Day,2><Hours24,2><Minutes,2><Seconds,2>'));

        // Change this line to the agreed return-order endpoint (public HTTPS URL when ready)
        if not Client.Post('https://inspect.hookdeck.com/e/7gjuqhynwbrzjf', Content, Response) then
            Error(GetLastErrorText());

        // Shows an error if Odoo rejects it. Delete these 2 lines to stay silent.
        if not Response.IsSuccessStatusCode() then
            Error('Odoo returned HTTP %1', Response.HttpStatusCode());
    end;

    local procedure BuildLine(SalesLine: Record "Sales Line") Obj: JsonObject
    var
        TrackingArray: JsonArray;
    begin
        Obj.Add('lineNo', SalesLine."Line No.");
        Obj.Add('itemNo', SalesLine."No.");
        Obj.Add('description', SalesLine.Description);
        Obj.Add('quantity', SalesLine.Quantity);
        Obj.Add('unitOfMeasureCode', SalesLine."Unit of Measure Code");
        Obj.Add('locationCode', SalesLine."Location Code");
        Obj.Add('binCode', SalesLine."Bin Code");
        Obj.Add('returnReasonCode', SalesLine."Return Reason Code");
        AddTracking(SalesLine, TrackingArray);
        Obj.Add('tracking', TrackingArray);
    end;

    // Lots and serials assigned on the line (item tracking lines)
    local procedure AddTracking(SalesLine: Record "Sales Line"; var TrackingArray: JsonArray)
    var
        ReservEntry: Record "Reservation Entry";
        TrackingObj: JsonObject;
    begin
        ReservEntry.SetRange("Source Type", Database::"Sales Line");
        ReservEntry.SetRange("Source Subtype", SalesLine."Document Type".AsInteger());
        ReservEntry.SetRange("Source ID", SalesLine."Document No.");
        ReservEntry.SetRange("Source Ref. No.", SalesLine."Line No.");
        if ReservEntry.FindSet() then
            repeat
                if (ReservEntry."Lot No." <> '') or (ReservEntry."Serial No." <> '') then begin
                    Clear(TrackingObj);
                    TrackingObj.Add('lotNo', ReservEntry."Lot No.");
                    TrackingObj.Add('serialNo', ReservEntry."Serial No.");
                    TrackingObj.Add('quantity', Abs(ReservEntry."Quantity (Base)"));
                    TrackingArray.Add(TrackingObj);
                end;
            until ReservEntry.Next() = 0;
    end;
}
