codeunit 50134 "D2 Integration"
{
    var
        Setup: Record "Invoice API Setup";

    procedure SendInvoice(var SalesHeader: Record "Sales Header")
    var
        SalesLine: Record "Sales Line";
        Body, Line, Result : JsonObject;
        Lines: JsonArray;
        Token: JsonToken;
        Payload: Text;
    begin
        if SalesHeader."D2 Order No." <> '' then
            Error('Already sent. D2 invoice: %1', SalesHeader."D2 Order No.");

        SalesHeader.TestField("Sell-to Customer No.");

        Body.Add('customerNumber', SalesHeader."Sell-to Customer No.");
        Body.Add('externalDocumentNumber', SalesHeader."No.");
        Body.Add('invoiceDate', SalesHeader."Document Date");
        if SalesHeader."Currency Code" <> '' then
            Body.Add('currencyCode', SalesHeader."Currency Code");

        SalesLine.SetRange("Document Type", SalesHeader."Document Type");
        SalesLine.SetRange("Document No.", SalesHeader."No.");
        if not SalesLine.FindSet() then
            Error('The order has no lines.');

        repeat
            Clear(Line);
            case SalesLine.Type of
                SalesLine.Type::Item:
                    Line.Add('lineType', 'Item');
                SalesLine.Type::"G/L Account":
                    Line.Add('lineType', 'Account');
                SalesLine.Type::Resource:
                    Line.Add('lineType', 'Resource');
                SalesLine.Type::" ":
                    Line.Add('lineType', 'Comment');
                else
                    Error('Line type %1 is not supported.', SalesLine.Type);
            end;
            SalesLine.TestField("Variant Code", '');
            Line.Add('description', SalesLine.Description);
            if SalesLine.Type <> SalesLine.Type::" " then begin
                Line.Add('lineObjectNumber', SalesLine."No.");
                Line.Add('unitOfMeasureCode', SalesLine."Unit of Measure Code");
                Line.Add('quantity', SalesLine.Quantity);
                Line.Add('unitPrice', SalesLine."Unit Price");
                Line.Add('discountPercent', SalesLine."Line Discount %");
            end;
            Lines.Add(Line);
        until SalesLine.Next() = 0;

        // Header and lines go in one request
        Body.Add('salesInvoiceLines', Lines);
        Body.WriteTo(Payload);

        GetSetup();
        Result := Call('POST', 'https://api.businesscentral.dynamics.com/v2.0/be8e1ebd-14f4-4d64-984b-a0c616ddcea4/Sandbox/api/v2.0/companies(5e1bd5c8-36d7-f111-925e-70a8a551cc01)/salesInvoices', Payload);
        Result.Get('number', Token);

        SalesHeader."D2 Order No." := CopyStr(Token.AsValue().AsText(), 1, 20);
        SalesHeader.Modify(false);
        Message('Created draft sales invoice %1.', SalesHeader."D2 Order No.");
    end;

    procedure ShowCompanies()
    var
        Result, Company : JsonObject;
        List, Item, Id, Name : JsonToken;
        Output: Text;
    begin
        GetSetup();
        Result := Call('GET', CompaniesUrl(), '');
        Result.Get('value', List);
        foreach Item in List.AsArray() do begin
            Company := Item.AsObject();
            Company.Get('id', Id);
            Company.Get('name', Name);
            Output += Name.AsValue().AsText() + ' : ' + Id.AsValue().AsText() + '\';
        end;
        Message(Output);
    end;

    local procedure GetSetup()
    begin
        Setup.Get();
        Setup.TestField("Tenant ID");
        Setup.TestField("Environment Name");
        Setup.TestField("Client ID");
    end;

    local procedure CompaniesUrl(): Text
    begin
        exit(StrSubstNo('https://api.businesscentral.dynamics.com/v2.0/%1/%2/api/v2.0/companies',
            Setup."Tenant ID", Setup."Environment Name"));
    end;

    local procedure Call(Method: Text; Url: Text; Payload: Text): JsonObject
    var
        Client: HttpClient;
        Request: HttpRequestMessage;
        Response: HttpResponseMessage;
        Content: HttpContent;
        Headers: HttpHeaders;
        Result: JsonObject;
        ResponseText: Text;
    begin
        Request.Method := Method;
        Request.SetRequestUri(Url);
        Request.GetHeaders(Headers);
        Headers.Add('Authorization', 'Bearer ' + GetToken());
        if Payload <> '' then begin
            Content.WriteFrom(Payload);
            Content.GetHeaders(Headers);
            Headers.Remove('Content-Type');
            Headers.Add('Content-Type', 'application/json');
            Request.Content := Content;
        end;

        if not Client.Send(Request, Response) then
            Error('Could not reach D2.');
        Response.Content.ReadAs(ResponseText);
        if not Response.IsSuccessStatusCode() then
            Error('D2 returned %1: %2', Response.HttpStatusCode(), ResponseText);

        Result.ReadFrom(ResponseText);
        exit(Result);
    end;

    local procedure GetToken(): Text
    var
        Uri: Codeunit Uri;
        Client: HttpClient;
        Content: HttpContent;
        Headers: HttpHeaders;
        Response: HttpResponseMessage;
        Result: JsonObject;
        Token: JsonToken;
        Secret, ResponseText : Text;
    begin
        if not IsolatedStorage.Get('D2Secret', DataScope::Module, Secret) then
            Error('Enter the client secret on the Invoice API Setup page.');

        Content.WriteFrom(
            'grant_type=client_credentials' +
            '&client_id=' + Uri.EscapeDataString(Setup."Client ID") +
            '&client_secret=' + Uri.EscapeDataString(Secret) +
            '&scope=' + Uri.EscapeDataString('https://api.businesscentral.dynamics.com/.default'));
        Content.GetHeaders(Headers);
        Headers.Remove('Content-Type');
        Headers.Add('Content-Type', 'application/x-www-form-urlencoded');

        if not Client.Post('https://login.microsoftonline.com/' + Setup."Tenant ID" + '/oauth2/v2.0/token', Content, Response) then
            Error('Could not reach the Microsoft login service.');
        Response.Content.ReadAs(ResponseText);
        if not Response.IsSuccessStatusCode() then
            Error('Login failed: %1', ResponseText);

        Result.ReadFrom(ResponseText);
        Result.Get('access_token', Token);
        exit(Token.AsValue().AsText());
    end;
}