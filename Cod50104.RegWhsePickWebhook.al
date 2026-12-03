codeunit 50104 "Reg Whse Pick Webhook"
{
    [EventSubscriber(ObjectType::Table, Database::"Registered Whse. Activity Hdr.", 'OnAfterInsertEvent', '', false, false)]
    local procedure RegisteredWhseActivityHdr_OnAfterInsert(var Rec: Record "Registered Whse. Activity Hdr."; RunTrigger: Boolean)
    begin
        if Rec.IsTemporary then
            exit;

        // Only process registered Pick documents
        if Rec.Type <> Rec.Type::Pick then
            exit;

        TrySendWebhook(Rec);
    end;

    [TryFunction]
    local procedure TrySendWebhook(RegWhseActivityHdr: Record "Registered Whse. Activity Hdr.")
    var
        Client: HttpClient;
        Content: HttpContent;
        Headers: HttpHeaders;
        Response: HttpResponseMessage;
        JsonObject: JsonObject;
        JsonText: Text;
    begin
        // Build payload
        JsonObject.Add('documentNo', RegWhseActivityHdr."No.");
        JsonObject.Add('type', 'Registered ' + Format(RegWhseActivityHdr.Type));
        JsonObject.Add('whseActivityNo', RegWhseActivityHdr."Whse. Activity No.");
        JsonObject.Add('locationCode', RegWhseActivityHdr."Location Code");
        JsonObject.Add('assignedUserId', RegWhseActivityHdr."Assigned User ID");
        JsonObject.Add('registeringDate', Format(RegWhseActivityHdr."Registering Date", 0, 9));
        JsonObject.Add('systemId', DelChr(Format(RegWhseActivityHdr.SystemId), '=', '{}'));
        JsonObject.Add('timestamp', Format(CurrentDateTime, 0, 9));
        JsonObject.WriteTo(JsonText);

        Content.WriteFrom(JsonText);
        Content.GetHeaders(Headers);
        Headers.Clear();
        Headers.Add('Content-Type', 'application/json');

        Client.Post('https://inspect.hookdeck.com/e/fum8yoix0mh3oq', Content, Response);
    end;
}