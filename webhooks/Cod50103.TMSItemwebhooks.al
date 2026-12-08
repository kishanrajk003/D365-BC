codeunit 50103 "TMS Item Webhook"
{
    TableNo = Item;

    // Manual sync: runs when the "Sync to Odoo" button on the Item Card
    // (or the test ping on the Item List) calls this codeunit with the item.

    trigger OnRun()
    begin
        SendWebhook(Rec);
    end;

    local procedure SendWebhook(Item: Record Item)
    var
        Client: HttpClient;
        Content: HttpContent;
        Headers: HttpHeaders;
        Response: HttpResponseMessage;
        JsonObject: JsonObject;
        JsonText: Text;
    begin
        // Build payload
        JsonObject.Add('systemId', LowerCase(Format(Item.SystemId, 0, 4)));
        JsonObject.Add('number', Item."No.");
        JsonObject.Add('displayName', Item.Description);
        JsonObject.Add('type', Format(Item.Type, 0, 9));
        JsonObject.Add('gtin', Item.GTIN);
        JsonObject.Add('unitPrice', Item."Unit Price");
        JsonObject.Add('unitWeight', Item."Net Weight");
        JsonObject.Add('unitVolume', Item."Unit Volume");
        JsonObject.Add('itemTrackingCode', Item."Item Tracking Code");
        JsonObject.Add('blocked', Item.Blocked);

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
            LowerCase(Format(Item.SystemId, 0, 4)) + '-' + Format(CurrentDateTime(), 0, '<Year4><Month,2><Day,2><Hours24,2><Minutes,2><Seconds,2>'));

        // Change this line to switch between Odoo and a webhook.site test URL
        if not Client.Post('http://103.79.222.11:8084/api/v1/bc/webhook/items', Content, Response) then
            Error(GetLastErrorText());

        // Shows an error message if Odoo rejects it.
        if not Response.IsSuccessStatusCode() then
            Error('Odoo returned HTTP %1', Response.HttpStatusCode());
    end;
}
