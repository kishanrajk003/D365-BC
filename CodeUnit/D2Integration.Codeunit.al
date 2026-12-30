codeunit 50134 "LIMS Integration"
{
    procedure SendSample(var SalesHeader: Record "Sales Header")
    var
        ResponseText, ErrorText : Text;
        StatusCode: Integer;
    begin
        if TrySend(SalesHeader, StatusCode, ResponseText) then begin
            SalesHeader."LIMS Sent" := true;
            SalesHeader.Modify(false);
            AddLog(SalesHeader."No.", true, StatusCode, 'Sent successfully to LIMS.', ResponseText);
            Message('Sent successfully to LIMS.');
        end else begin
            ErrorText := GetLastErrorText();
            AddLog(SalesHeader."No.", false, StatusCode, ErrorText, ResponseText);
            Commit(); // keeps the log when the error is shown
            Error(ErrorText);
        end;
    end;

    [TryFunction]
    local procedure TrySend(SalesHeader: Record "Sales Header"; var StatusCode: Integer; var ResponseText: Text)
    var
        Setup: Record "LIMS API Setup";
        Client: HttpClient;
        Content: HttpContent;
        Headers: HttpHeaders;
        Response: HttpResponseMessage;
        ApiKey: Text;
    begin
        if SalesHeader."LIMS Sent" then
            Error('Order %1 was already sent to LIMS.', SalesHeader."No.");

        Setup.Get();
        Setup.TestField("API URL");
        if not IsolatedStorage.Get('LimsApiKey', DataScope::Module, ApiKey) then
            Error('Enter the API key on the LIMS API Setup page.');

        Content.WriteFrom(BuildJson(SalesHeader));
        Content.GetHeaders(Headers);
        if Headers.Contains('Content-Type') then
            Headers.Remove('Content-Type');
        Headers.Add('Content-Type', 'application/json');
        Client.DefaultRequestHeaders().Add('X-Api-Key', ApiKey);

        if not Client.Post(Setup."API URL", Content, Response) then
            Error('Could not reach LIMS. %1', GetLastErrorText());

        StatusCode := Response.HttpStatusCode();
        Response.Content().ReadAs(ResponseText);
        if not Response.IsSuccessStatusCode() then
            Error('LIMS returned %1: %2', StatusCode, ResponseText);
    end;

    local procedure AddLog(OrderNo: Code[20]; Success: Boolean; StatusCode: Integer; MessageText: Text; ResponseText: Text)
    var
        Log: Record "LIMS Send Log";
    begin
        Log.Init();
        Log."Entry No." := 0;
        Log."Sales Order No." := OrderNo;
        Log."Sent At" := CurrentDateTime();
        Log."Sent By" := CopyStr(UserId(), 1, MaxStrLen(Log."Sent By"));
        if Success then
            Log.Status := Log.Status::Success
        else
            Log.Status := Log.Status::Failed;
        Log."HTTP Status Code" := StatusCode;
        Log.Message := CopyStr(MessageText, 1, MaxStrLen(Log.Message));
        Log.Response := CopyStr(ResponseText, 1, MaxStrLen(Log.Response));
        Log.Insert();
    end;

    local procedure BuildJson(SalesHeader: Record "Sales Header") Payload: Text
    var
        SalesLine: Record "Sales Line";
        Item: Record Item;
        Body, Values, Attachment : JsonObject;
        Attachments: JsonArray;
        NullValue: JsonValue;
    begin
        SalesHeader.TestField("Order Date");
        SalesHeader.TestField("Manufacturing Date");
        SalesHeader.TestField("Expiry Type");
        SalesHeader.TestField("Expiry Date");

        SalesLine.SetRange("Document Type", SalesHeader."Document Type");
        SalesLine.SetRange("Document No.", SalesHeader."No.");
        SalesLine.SetRange(Type, SalesLine.Type::Item);
        SalesLine.SetFilter("No.", '<>%1', '');
        if not SalesLine.FindFirst() then
            Error('The order has no item line.');
        Item.Get(SalesLine."No.");

        // From the sales order
        Values.Add('dateSampled', Format(SalesHeader."Order Date", 0, '<Year4>-<Month,2>-<Day,2>'));
        Values.Add('qcReferenceNo', SalesHeader."No.");
        Values.Add('sampleName', Item.Description);
        Values.Add('remarks', SalesHeader."External Document No.");
        Values.Add('batchSize', SalesLine.Quantity);
        Values.Add('manufacturingDate', Format(SalesHeader."Manufacturing Date", 0, '<Month,2>/<Year4>'));
        Values.Add('expiryDateType', Format(SalesHeader."Expiry Type"));
        Values.Add('expiryDate', Format(SalesHeader."Expiry Date", 0, '<Month,2>/<Year4>'));

        // Hardcoded
        Values.Add('batchSizeUnit', 1);
        Values.Add('packSize', 1);
        Values.Add('packSizeUnit', 1);
        Values.Add('sampledBy', 2);
        Values.Add('sampleType', 8);
        Values.Add('noOfDrumsSampled', 1);
        Values.Add('noOfSamplesToBePooled', 1);
        Values.Add('manufacturersBatchNumber', '1');
        Values.Add('grade', 'Standard');
        Values.Add('supplier', 1);
        Values.Add('manufacturer', 9);
        Values.Add('sampleSize', 1);
        Values.Add('sampleSizeUnit', 1);
        Values.Add('markAsApi', false);
        Values.Add('sendToMicrobiology', false);
        Values.Add('sendForRetention', false);

        Attachment.Add('fieldKey', '');
        Attachment.Add('fileName', '');
        Attachment.Add('base64', '');
        Attachments.Add(Attachment);

        NullValue.SetValueToNull();
        Body.Add('initialStage', NullValue);
        Body.Add('values', Values);
        Body.Add('attachments', Attachments);
        Body.WriteTo(Payload);
    end;
}