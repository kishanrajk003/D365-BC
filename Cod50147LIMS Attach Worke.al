codeunit 50147 "LIMS Attach Worker"
{
    // Checks and attaches one file. Run with Worker.Run so errors roll back.
    TableNo = "LIMS Attachment Log";

    var
        Base64Content: Text;

    procedure SetContent(NewContent: Text)
    begin
        Base64Content := NewContent;
    end;

    trigger OnRun()
    var
        SalesHeader: Record "Sales Header";
        SalesInvoiceHeader: Record "Sales Invoice Header";
        DocumentAttachment: Record "Document Attachment";
        FileMgt: Codeunit "File Management";
        Base64Convert: Codeunit "Base64 Convert";
        TempBlob: Codeunit "Temp Blob";
        RecRef: RecordRef;
        OutStr: OutStream;
        InStr: InStream;
    begin
        CheckInput(Rec);

        if not SalesHeader.Get(SalesHeader."Document Type"::Order, Rec."Sales Order No.") then begin
            SalesInvoiceHeader.SetRange("Order No.", Rec."Sales Order No.");
            if not SalesInvoiceHeader.IsEmpty() then
                Error('Sales order %1 has already been posted and can no longer receive attachments.', Rec."Sales Order No.");
            Error('Sales order %1 was not found.', Rec."Sales Order No.");
        end;

        // Same file name already on this order.
        DocumentAttachment.SetRange("Table ID", Database::"Sales Header");
        DocumentAttachment.SetRange("No.", Rec."Sales Order No.");
        DocumentAttachment.SetRange("Document Type", DocumentAttachment."Document Type"::Order);
        DocumentAttachment.SetRange("File Name",
            CopyStr(FileMgt.GetFileNameWithoutExtension(Rec."File Name"), 1, MaxStrLen(DocumentAttachment."File Name")));
        DocumentAttachment.SetRange("File Extension",
            CopyStr(FileMgt.GetExtension(Rec."File Name"), 1, MaxStrLen(DocumentAttachment."File Extension")));
        if not DocumentAttachment.IsEmpty() then begin
            Rec."Result Text" := 'Already attached';
            exit;
        end;
        DocumentAttachment.Reset();

        TempBlob.CreateOutStream(OutStr);
        Base64Convert.FromBase64(Base64Content, OutStr);
        Rec."File Size" := TempBlob.Length();
        if Rec."File Size" = 0 then
            Error('The file content is empty after decoding.');
        if Rec."File Size" > 10485760 then
            Error('The file is larger than 10 MB.');
        TempBlob.CreateInStream(InStr);

        RecRef.GetTable(SalesHeader);
        DocumentAttachment.SaveAttachmentFromStream(InStr, RecRef, Rec."File Name");

        // Carry the file to the posted shipment and invoice.
        DocumentAttachment."Document Flow Sales" := true;
        DocumentAttachment.Modify();

        Rec."Result Text" := 'Attached';
    end;

    local procedure CheckInput(var LogEntry: Record "LIMS Attachment Log")
    var
        FileMgt: Codeunit "File Management";
        Extension: Text;
    begin
        if LogEntry."Sales Order No." = '' then
            Error('The order number is required.');
        if LogEntry."File Name" = '' then
            Error('The file name is required.');
        if Base64Content = '' then
            Error('The file content is empty.');

        Extension := LowerCase(FileMgt.GetExtension(LogEntry."File Name"));
        if not (Extension in ['pdf', 'docx', 'xlsx', 'csv']) then
            Error('File type "%1" is not allowed. Allowed types: pdf, docx, xlsx, csv.', Extension);
    end;
}