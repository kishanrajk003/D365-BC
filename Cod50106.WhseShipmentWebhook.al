codeunit 50106 "Whse Shipment Webhook"
{
    [EventSubscriber(ObjectType::Table, Database::"Warehouse Shipment Header", 'OnAfterInsertEvent', '', false, false)]
    local procedure WarehouseShipmentHeader_OnAfterInsert(var Rec: Record "Warehouse Shipment Header"; RunTrigger: Boolean)
    begin
        if Rec.IsTemporary then
            exit;

        TrySendWebhook(Rec);
    end;

    [TryFunction]
    local procedure TrySendWebhook(WhseShipmentHeader: Record "Warehouse Shipment Header")
    var
        Client: HttpClient;
        Content: HttpContent;
        Headers: HttpHeaders;
        Response: HttpResponseMessage;
        JsonObject: JsonObject;
        JsonText: Text;
    begin
        // Build payload
        JsonObject.Add('documentNo', WhseShipmentHeader."No.");
        JsonObject.Add('type', 'Warehouse Shipment');
        JsonObject.Add('locationCode', WhseShipmentHeader."Location Code");
        JsonObject.Add('assignedUserId', WhseShipmentHeader."Assigned User ID");
        JsonObject.Add('postingDate', Format(WhseShipmentHeader."Posting Date", 0, 9));
        JsonObject.Add('systemId', DelChr(Format(WhseShipmentHeader.SystemId), '=', '{}'));
        JsonObject.Add('timestamp', Format(CurrentDateTime, 0, 9));
        JsonObject.WriteTo(JsonText);

        Content.WriteFrom(JsonText);
        Content.GetHeaders(Headers);
        Headers.Clear();
        Headers.Add('Content-Type', 'application/json');

        Client.Post('https://inspect.hookdeck.com/e/flw8xs5dgx5nzt', Content, Response);
    end;
}