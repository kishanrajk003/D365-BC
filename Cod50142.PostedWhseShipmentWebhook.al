codeunit 50142 "Posted Whse Shipment Webhook"
{
    [EventSubscriber(ObjectType::Table, Database::"Posted Whse. Shipment Header", 'OnAfterInsertEvent', '', false, false)]
    local procedure PostedWhseShipmentHeader_OnAfterInsert(var Rec: Record "Posted Whse. Shipment Header"; RunTrigger: Boolean)
    begin
        if Rec.IsTemporary then
            exit;

        TrySendWebhook(Rec);
    end;

    [TryFunction]
    local procedure TrySendWebhook(PostedWhseShptHeader: Record "Posted Whse. Shipment Header")
    var
        Client: HttpClient;
        Content: HttpContent;
        Headers: HttpHeaders;
        Response: HttpResponseMessage;
        JsonObject: JsonObject;
        JsonText: Text;
    begin
        // Build payload
        JsonObject.Add('documentNo', PostedWhseShptHeader."No.");
        JsonObject.Add('whseShipmentNo', PostedWhseShptHeader."Whse. Shipment No.");
        JsonObject.Add('type', 'Posted Warehouse Shipment');
        JsonObject.Add('status', 'Dispatched');
        JsonObject.Add('locationCode', PostedWhseShptHeader."Location Code");
        JsonObject.Add('postingDate', Format(PostedWhseShptHeader."Posting Date", 0, 9));
        JsonObject.Add('systemId', DelChr(Format(PostedWhseShptHeader.SystemId), '=', '{}'));
        JsonObject.Add('timestamp', Format(CurrentDateTime, 0, 9));
        JsonObject.WriteTo(JsonText);

        Content.WriteFrom(JsonText);
        Content.GetHeaders(Headers);
        Headers.Clear();
        Headers.Add('Content-Type', 'application/json');

        Client.Post('https://inspect.hookdeck.com/e/f0j8zkd2n7gut2', Content, Response);
    end;
}