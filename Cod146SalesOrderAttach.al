codeunit 50146 "Sales Order Attach"
{
    procedure AttachFile(orderNo: Text; fileName: Text; base64Content: Text): Text
    var
        SalesHeader: Record "Sales Header";
        DocumentAttachment: Record "Document Attachment";
        TempBlob: Codeunit "Temp Blob";
        Base64Convert: Codeunit "Base64 Convert";
        RecRef: RecordRef;
        OutStr: OutStream;
    begin
        SalesHeader.Get(SalesHeader."Document Type"::Order, orderNo);
        TempBlob.CreateOutStream(OutStr);
        Base64Convert.FromBase64(base64Content, OutStr);
        RecRef.GetTable(SalesHeader);
        DocumentAttachment.SaveAttachment(RecRef, fileName, TempBlob);
        exit('Attached ' + fileName + ' to order ' + orderNo);
    end;
}