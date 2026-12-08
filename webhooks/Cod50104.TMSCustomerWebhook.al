codeunit 50104 "TMS Customer Webhook"
{
    TableNo = Customer;

    // Manual sync: runs when the "Sync to Odoo" button on the Customer Card
    // calls this codeunit with the customer.

    trigger OnRun()
    begin
        SendWebhook(Rec);
    end;

    local procedure SendWebhook(Customer: Record Customer)
    var
        ShipTo: Record "Ship-to Address";
        Client: HttpClient;
        Content: HttpContent;
        Headers: HttpHeaders;
        Response: HttpResponseMessage;
        JsonObject: JsonObject;
        ShipToArray: JsonArray;
        JsonText: Text;
    begin
        // Build payload
        JsonObject.Add('systemId', LowerCase(Format(Customer.SystemId, 0, 4)));
        JsonObject.Add('number', Customer."No.");
        JsonObject.Add('displayName', Customer.Name);
        JsonObject.Add('phoneNumber', Customer."Phone No.");
        JsonObject.Add('mobilePhone', Customer."Mobile Phone No.");
        JsonObject.Add('email', Customer."E-Mail");
        JsonObject.Add('addressLine1', Customer.Address);
        JsonObject.Add('addressLine2', Customer."Address 2");
        JsonObject.Add('city', Customer.City);
        JsonObject.Add('state', Customer.County);
        JsonObject.Add('postalCode', Customer."Post Code");
        JsonObject.Add('countryLetterCode', GetCountryLetterCode(Customer."Country/Region Code"));
        // latitude / longitude: standard BC has no such fields on customers (see notes)
        JsonObject.Add('blocked', Customer.Blocked <> Customer.Blocked::" ");

        ShipTo.SetRange("Customer No.", Customer."No.");
        if ShipTo.FindSet() then
            repeat
                ShipToArray.Add(BuildShipTo(ShipTo));
            until ShipTo.Next() = 0;
        JsonObject.Add('shipToAddresses', ShipToArray);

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
            LowerCase(Format(Customer.SystemId, 0, 4)) + '-' + Format(CurrentDateTime(), 0, '<Year4><Month,2><Day,2><Hours24,2><Minutes,2><Seconds,2>'));

        // Change this line to the public HTTPS URL when it is ready
        if not Client.Post('http://103.79.222.11:8084/api/v1/bc/webhook/customers', Content, Response) then
            Error(GetLastErrorText());

        // Shows an error message if Odoo rejects it.
        if not Response.IsSuccessStatusCode() then
            Error('Odoo returned HTTP %1', Response.HttpStatusCode());
    end;

    local procedure BuildShipTo(ShipTo: Record "Ship-to Address") Obj: JsonObject
    begin
        Obj.Add('systemId', LowerCase(Format(ShipTo.SystemId, 0, 4)));
        Obj.Add('code', ShipTo.Code);
        Obj.Add('name', ShipTo.Name);
        Obj.Add('phoneNumber', ShipTo."Phone No.");
        Obj.Add('addressLine1', ShipTo.Address);
        Obj.Add('addressLine2', ShipTo."Address 2");
        Obj.Add('city', ShipTo.City);
        Obj.Add('state', ShipTo.County);
        Obj.Add('postalCode', ShipTo."Post Code");
        Obj.Add('countryLetterCode', GetCountryLetterCode(ShipTo."Country/Region Code"));
        // latitude / longitude: standard BC has no such fields on ship-to addresses (see notes)
    end;

    // Odoo wants the 2-letter code (AE). Uses the ISO Code of the country if it is filled in.
    local procedure GetCountryLetterCode(CountryCode: Code[10]): Text
    var
        CountryRegion: Record "Country/Region";
    begin
        if CountryCode = '' then
            exit('');
        if CountryRegion.Get(CountryCode) then
            if CountryRegion."ISO Code" <> '' then
                exit(CountryRegion."ISO Code");
        exit(CountryCode);
    end;
}
