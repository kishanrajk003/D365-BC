page 50143 "Sales Order PDF API"
{
    PageType = API;
    APIPublisher = 'mycompany';
    APIGroup = 'sales';
    APIVersion = 'v1.0';
    EntityName = 'salesOrderPdf';
    EntitySetName = 'salesOrderPdfs';
    SourceTable = "Document Attachment";
    SourceTableView = where("Table ID" = const(36),          // Sales Header
                            "Document Type" = const(Order),
                            "File Type" = const(PDF));
    ODataKeyFields = SystemId;
    Editable = false;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                field(id; Rec.SystemId) { }
                field(orderNo; Rec."No.") { }
                field(fileName; Rec."File Name") { }
                field(fileExtension; Rec."File Extension") { }
                field(contentBase64; ContentBase64) { }
            }
        }
    }

    var
        ContentBase64: Text;

    trigger OnAfterGetRecord()
    var
        TempBlob: Codeunit "Temp Blob";
        Base64Convert: Codeunit "Base64 Convert";
        OutStr: OutStream;
        InStr: InStream;
    begin
        Clear(ContentBase64);
        if not Rec."Document Reference ID".HasValue() then
            exit;

        TempBlob.CreateOutStream(OutStr);
        Rec."Document Reference ID".ExportStream(OutStr);
        TempBlob.CreateInStream(InStr);
        ContentBase64 := Base64Convert.ToBase64(InStr);
    end;
}
