codeunit 50105 "Whse Receipt Webhook"
{
    [EventSubscriber(ObjectType::Table, Database::"Warehouse Receipt Header", 'OnAfterInsertEvent', '', false, false)]
    local procedure WarehouseReceiptHeader_OnAfterInsert(var Rec: Record "Warehouse Receipt Header"; RunTrigger: Boolean)
    begin
        if Rec.IsTemporary then
            exit;

        TrySendWebhook(Rec);
    end;

    [TryFunction]
    local procedure TrySendWebhook(WhseReceiptHeader: Record "Warehouse Receipt Header")
    var
        Client: HttpClient;
        Content: HttpContent;
        Headers: HttpHeaders;
        Response: HttpResponseMessage;
        JsonObject: JsonObject;
        JsonText: Text;
    begin
        // Build payload
        JsonObject.Add('documentNo', WhseReceiptHeader."No.");
        JsonObject.Add('type', 'Warehouse Receipt');
        JsonObject.Add('locationCode', WhseReceiptHeader."Location Code");
        JsonObject.Add('assignedUserId', WhseReceiptHeader."Assigned User ID");
        JsonObject.Add('postingDate', Format(WhseReceiptHeader."Posting Date", 0, 9));
        JsonObject.Add('vendorShipmentNo', WhseReceiptHeader."Vendor Shipment No.");
        JsonObject.Add('systemId', DelChr(Format(WhseReceiptHeader.SystemId), '=', '{}'));
        JsonObject.Add('timestamp', Format(CurrentDateTime, 0, 9));
        JsonObject.WriteTo(JsonText);

        Content.WriteFrom(JsonText);
        Content.GetHeaders(Headers);
        Headers.Clear();
        Headers.Add('Content-Type', 'application/json');

        Client.Post('https://inspect.hookdeck.com/e/3xbdclcwetbfcm', Content, Response);
    end;
}