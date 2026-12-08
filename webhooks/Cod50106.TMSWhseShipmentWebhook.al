codeunit 50106 "TMS Whse Shipment Webhook"
{
    TableNo = "Warehouse Shipment Header";

    // Manual sync: runs only when the "Sync to Odoo" button on the Warehouse Shipment page
    // calls this codeunit with the shipment. No automatic triggers.

    trigger OnRun()
    begin
        // Safety check: the shipment must still exist
        if not Rec.Get(Rec."No.") then
            exit;

        SendWebhook(Rec);
    end;

    local procedure SendWebhook(Header: Record "Warehouse Shipment Header")
    var
        Line: Record "Warehouse Shipment Line";
        Client: HttpClient;
        Content: HttpContent;
        Headers: HttpHeaders;
        Response: HttpResponseMessage;
        JsonObject: JsonObject;
        LinesArray: JsonArray;
        JsonText: Text;
    begin
        // ---- Header payload ----
        JsonObject.Add('systemId', GuidText(Header.SystemId));
        JsonObject.Add('number', Header."No.");
        JsonObject.Add('externalDocumentNumber', Header."External Document No.");
        JsonObject.Add('locationCode', Header."Location Code");
        JsonObject.Add('zoneCode', Header."Zone Code");
        JsonObject.Add('binCode', Header."Bin Code");
        JsonObject.Add('status', Format(Header.Status, 0, 9));
        JsonObject.Add('documentStatus', Format(Header."Document Status", 0, 9));
        JsonObject.Add('postingDate', DateText(Header."Posting Date"));
        JsonObject.Add('shipmentDate', DateText(Header."Shipment Date"));
        JsonObject.Add('shipmentMethodCode', Header."Shipment Method Code");
        JsonObject.Add('shippingAgentCode', Header."Shipping Agent Code");
        JsonObject.Add('shippingAgentServiceCode', Header."Shipping Agent Service Code");
        JsonObject.Add('assignedUserId', Header."Assigned User ID");
        JsonObject.Add('assignmentDate', DateText(Header."Assignment Date"));
        JsonObject.Add('assignmentTime', Format(Header."Assignment Time", 0, 9));
        JsonObject.Add('sortingMethod', Format(Header."Sorting Method", 0, 9));
        JsonObject.Add('createdAt', Format(Header.SystemCreatedAt, 0, 9));
        JsonObject.Add('lastModifiedAt', Format(Header.SystemModifiedAt, 0, 9));

        // ---- Lines (each with its item tracking) ----
        Line.SetRange("No.", Header."No.");
        if Line.FindSet() then
            repeat
                LinesArray.Add(BuildLine(Line));
            until Line.Next() = 0;
        JsonObject.Add('warehouseShipmentLines', LinesArray);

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
            GuidText(Header.SystemId) + '-' + Format(CurrentDateTime(), 0, '<Year4><Month,2><Day,2><Hours24,2><Minutes,2><Seconds,2>'));

        // Change this line to the public HTTPS URL when it is ready
        if not Client.Post('http://103.79.222.11:8084/api/v1/bc/webhook/shipments', Content, Response) then
            Error(GetLastErrorText());

        // Shows an error message if Odoo rejects it.
        if not Response.IsSuccessStatusCode() then
            Error('Odoo returned HTTP %1', Response.HttpStatusCode());
    end;

    local procedure BuildLine(Line: Record "Warehouse Shipment Line") Obj: JsonObject
    begin
        Obj.Add('systemId', GuidText(Line.SystemId));
        Obj.Add('shipmentNumber', Line."No.");
        Obj.Add('sequence', Line."Line No.");

        // Source document (e.g. the sales order this line ships)
        Obj.Add('sourceDocument', Format(Line."Source Document", 0, 9));
        Obj.Add('sourceType', Line."Source Type");
        Obj.Add('sourceSubtype', Line."Source Subtype");
        Obj.Add('sourceNumber', Line."Source No.");
        Obj.Add('sourceLineNumber', Line."Source Line No.");
        Obj.Add('destinationType', Format(Line."Destination Type", 0, 9));
        Obj.Add('destinationNumber', Line."Destination No.");

        // Item
        Obj.Add('itemNumber', Line."Item No.");
        Obj.Add('variantCode', Line."Variant Code");
        Obj.Add('description', Line.Description);
        Obj.Add('description2', Line."Description 2");

        // Location
        Obj.Add('locationCode', Line."Location Code");
        Obj.Add('zoneCode', Line."Zone Code");
        Obj.Add('binCode', Line."Bin Code");
        Obj.Add('shelfNumber', Line."Shelf No.");

        // Quantities
        Obj.Add('unitOfMeasureCode', Line."Unit of Measure Code");
        Obj.Add('qtyPerUnitOfMeasure', Line."Qty. per Unit of Measure");
        Obj.Add('quantity', Line.Quantity);
        Obj.Add('quantityBase', Line."Qty. (Base)");
        Obj.Add('quantityToShip', Line."Qty. to Ship");
        Obj.Add('quantityToShipBase', Line."Qty. to Ship (Base)");
        Obj.Add('quantityPicked', Line."Qty. Picked");
        Obj.Add('quantityPickedBase', Line."Qty. Picked (Base)");
        Obj.Add('quantityShipped', Line."Qty. Shipped");
        Obj.Add('quantityShippedBase', Line."Qty. Shipped (Base)");
        Obj.Add('quantityOutstanding', Line."Qty. Outstanding");
        Obj.Add('quantityOutstandingBase', Line."Qty. Outstanding (Base)");
        Obj.Add('pickQuantity', Line."Pick Qty.");
        Obj.Add('pickQuantityBase', Line."Pick Qty. (Base)");
        Obj.Add('completelyPicked', Line."Completely Picked");

        // Dates and shipping
        Obj.Add('dueDate', DateText(Line."Due Date"));
        Obj.Add('shipmentDate', DateText(Line."Shipment Date"));
        Obj.Add('shippingAdvice', Format(Line."Shipping Advice", 0, 9));
        Obj.Add('assembleToOrder', Line."Assemble to Order");
        Obj.Add('sortingSequenceNumber', Line."Sorting Sequence No.");

        // Item tracking (serial / lot / package) for this line
        Obj.Add('itemTracking', BuildItemTracking(Line));
    end;

    // ---------------------------------------------------------------
    // Item tracking for one shipment line.
    // 1) Reservation entries of the source document line (normal case).
    // 2) If none, tracking lines entered directly on the shipment line.
    // ---------------------------------------------------------------
    local procedure BuildItemTracking(Line: Record "Warehouse Shipment Line") TrackingArray: JsonArray
    var
        ReservEntry: Record "Reservation Entry";
        WhseTracking: Record "Whse. Item Tracking Line";
        TrackObj: JsonObject;
    begin
        ReservEntry.SetRange("Source Type", Line."Source Type");
        ReservEntry.SetRange("Source Subtype", Line."Source Subtype");
        ReservEntry.SetRange("Source ID", Line."Source No.");
        ReservEntry.SetRange("Source Ref. No.", Line."Source Line No.");
        ReservEntry.SetRange(Positive, false);
        ReservEntry.SetFilter("Item Tracking", '<>%1', ReservEntry."Item Tracking"::None);
        if ReservEntry.FindSet() then begin
            repeat
                Clear(TrackObj);
                TrackObj.Add('origin', 'reservationEntry');
                TrackObj.Add('entryNumber', ReservEntry."Entry No.");
                TrackObj.Add('serialNumber', ReservEntry."Serial No.");
                TrackObj.Add('lotNumber', ReservEntry."Lot No.");
                TrackObj.Add('packageNumber', ReservEntry."Package No.");
                TrackObj.Add('quantityBase', Abs(ReservEntry."Quantity (Base)"));
                TrackObj.Add('quantityToHandleBase', Abs(ReservEntry."Qty. to Handle (Base)"));
                TrackObj.Add('quantityToInvoiceBase', Abs(ReservEntry."Qty. to Invoice (Base)"));
                TrackObj.Add('expirationDate', DateText(ReservEntry."Expiration Date"));
                TrackObj.Add('warrantyDate', DateText(ReservEntry."Warranty Date"));
                TrackingArray.Add(TrackObj);
            until ReservEntry.Next() = 0;
            exit;
        end;

        WhseTracking.SetRange("Source Type", Database::"Warehouse Shipment Line");
        WhseTracking.SetRange("Source ID", Line."No.");
        WhseTracking.SetRange("Source Ref. No.", Line."Line No.");
        if WhseTracking.FindSet() then
            repeat
                Clear(TrackObj);
                TrackObj.Add('origin', 'whseTrackingLine');
                TrackObj.Add('entryNumber', WhseTracking."Entry No.");
                TrackObj.Add('serialNumber', WhseTracking."Serial No.");
                TrackObj.Add('lotNumber', WhseTracking."Lot No.");
                TrackObj.Add('packageNumber', WhseTracking."Package No.");
                TrackObj.Add('quantityBase', WhseTracking."Quantity (Base)");
                TrackObj.Add('quantityToHandleBase', WhseTracking."Qty. to Handle (Base)");
                TrackObj.Add('quantityHandledBase', WhseTracking."Quantity Handled (Base)");
                TrackObj.Add('expirationDate', DateText(WhseTracking."Expiration Date"));
                TrackingArray.Add(TrackObj);
            until WhseTracking.Next() = 0;
    end;

    // ---------------------------------------------------------------
    // Helpers
    // ---------------------------------------------------------------

    local procedure GuidText(Id: Guid): Text
    begin
        exit(LowerCase(Format(Id, 0, 4)));
    end;

    // ISO date (YYYY-MM-DD), empty text when the date is blank
    local procedure DateText(Value: Date): Text
    begin
        if Value = 0D then
            exit('');
        exit(Format(Value, 0, 9));
    end;
}
