codeunit 50134 "LIMS Integration"
{
    procedure SendSample(var SalesHeader: Record "Sales Header")
    var
        Setup: Record "LIMS API Setup";
        Client: HttpClient;
        Content: HttpContent;
        Headers: HttpHeaders;
        Response: HttpResponseMessage;
        ApiKey, ResponseText : Text;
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
        Response.Content().ReadAs(ResponseText);
        if not Response.IsSuccessStatusCode() then
            Error('LIMS returned %1: %2', Response.HttpStatusCode(), ResponseText);

        SalesHeader."LIMS Sent" := true;
        SalesHeader.Modify(false);
        Message('Sample sent to LIMS.');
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

        // Hardcoded (yellow cells)
        Values.Add('sampledBy', 2);
        Values.Add('sampleType', 8);
        Values.Add('noOfDrumsSampled', 1);
        Values.Add('noOfSamplesToBePooled', 1);
        Values.Add('manufacturersBatchNumber', '1');
        Values.Add('grade', 'Standard');
        Values.Add('supplier', 1);
        Values.Add('manufacturer', 9);
        Values.Add('batchSizeUnit', 1);
        Values.Add('packSize', 1);
        Values.Add('packSizeUnit', 1);
        Values.Add('sampleSize', 1);
        Values.Add('sampleSizeUnit', 1);
        Values.Add('manufacturingDate', '08/2026'); // MM/YYYY, year can't be in the future
        Values.Add('expiryDateType', 'Retest Date');
        Values.Add('expiryDate', '08/2028');        // MM/YYYY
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