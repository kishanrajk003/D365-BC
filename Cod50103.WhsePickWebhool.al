codeunit 50103 "Whse Pick Webhook"
{
    [EventSubscriber(ObjectType::Table, Database::"Warehouse Activity Header", 'OnAfterInsertEvent', '', false, false)]
    local procedure WarehouseActivityHeader_OnAfterInsert(var Rec: Record "Warehouse Activity Header"; RunTrigger: Boolean)
    begin
        if Rec.IsTemporary then
            exit;

        // Only process Pick documents
        if Rec.Type <> Rec.Type::Pick then
            exit;

        TrySendWebhook(Rec);
    end;

    [TryFunction]
    local procedure TrySendWebhook(WhseActivityHeader: Record "Warehouse Activity Header")
    var
        Client: HttpClient;
        Content: HttpContent;
        Headers: HttpHeaders;
        Response: HttpResponseMessage;
        JsonObject: JsonObject;
        JsonText: Text;
    begin
        // Build payload
        JsonObject.Add('documentNo', WhseActivityHeader."No.");
        JsonObject.Add('type', Format(WhseActivityHeader.Type));
        JsonObject.Add('locationCode', WhseActivityHeader."Location Code");
        JsonObject.Add('assignedUserId', WhseActivityHeader."Assigned User ID");
        JsonObject.Add('systemId', DelChr(Format(WhseActivityHeader.SystemId), '=', '{}'));
        JsonObject.Add('timestamp', Format(CurrentDateTime, 0, 9));
        JsonObject.WriteTo(JsonText);

        Content.WriteFrom(JsonText);
        Content.GetHeaders(Headers);
        Headers.Clear();
        Headers.Add('Content-Type', 'application/json');

        Client.Post('https://inspect.hookdeck.com/e/qrzmgin95uonx3', Content, Response);
    end;
}