codeunit 50101 "Whse Putaway Webhook"
{
    [EventSubscriber(
        ObjectType::Table,
        Database::"Warehouse Activity Header",
        'OnAfterInsertEvent',
        '',
        false,
        false)]
    local procedure WarehouseActivityHeader_OnAfterInsert(
        var Rec: Record "Warehouse Activity Header";
        RunTrigger: Boolean)
    begin
        // Only process Put-away documents
        if Rec.Type <> Rec.Type::"Put-away" then
            exit;

        SendWebhook(Rec);
    end;

    local procedure SendWebhook(
        WhseActivityHeader: Record "Warehouse Activity Header")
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
        JsonObject.Add('systemId', Format(WhseActivityHeader.SystemId));
        JsonObject.Add('timestamp', Format(CurrentDateTime, 0, 9));

        JsonObject.WriteTo(JsonText);

        // Write JSON to content
        Content.WriteFrom(JsonText);

        Content.GetHeaders(Headers);
        Headers.Clear();
        Headers.Add('Content-Type', 'application/json');

        // Send webhook silently
        Client.Post(
            'https://inspect.hookdeck.com/e/f0j8zkd2n7gut2',
            Content,
            Response);
    end;
}