codeunit 50107 "TMS Location Webhook"
{
    TableNo = Location;

    // Manual sync: runs when the "Sync to Odoo" button on the Location Card
    // calls this codeunit with the location.

    trigger OnRun()
    begin
        SendWebhook(Rec);
    end;

    local procedure SendWebhook(Location: Record Location)
    var
        Client: HttpClient;
        Content: HttpContent;
        Headers: HttpHeaders;
        Response: HttpResponseMessage;
        JsonObject: JsonObject;
        JsonText: Text;
    begin
        // Build payload
        JsonObject.Add('systemId', LowerCase(Format(Location.SystemId, 0, 4)));
        JsonObject.Add('code', Location.Code);
        JsonObject.Add('displayName', Location.Name);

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
            LowerCase(Format(Location.SystemId, 0, 4)) + '-' + Format(CurrentDateTime(), 0, '<Year4><Month,2><Day,2><Hours24,2><Minutes,2><Seconds,2>'));

        // Change this line to the public HTTPS URL when it is ready
        if not Client.Post('http://103.79.222.11:8084/api/v1/bc/webhook/locations', Content, Response) then
            Error(GetLastErrorText());

        // Shows an error message if Odoo rejects it.
        if not Response.IsSuccessStatusCode() then
            Error('Odoo returned HTTP %1', Response.HttpStatusCode());
    end;
}
