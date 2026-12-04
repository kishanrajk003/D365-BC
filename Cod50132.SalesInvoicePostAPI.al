codeunit 50132 "Sales Invoice Post API"
{
    // Publish this codeunit on the Web Services page (Object Type = Codeunit,
    // Service Name = SalesInvoicePostAPI, Published = on).
    // Body fields: invoiceId (GUID id or draft invoice number) and podReference (proof of delivery reference).
    procedure PostInvoice(invoiceId: Text; podReference: Text): Text
    var
        SalesHeader: Record "Sales Header";
        SalesInvHeader: Record "Sales Invoice Header";
        SalesPost: Codeunit "Sales-Post";
        InvoiceGuid: Guid;
        InvoiceNo: Code[20];
    begin
        if DelChr(podReference, '=', ' ') = '' then
            Error('podReference is required.');

        // invoiceId can be the GUID "id" or the draft invoice number
        if Evaluate(InvoiceGuid, '{' + DelChr(invoiceId, '=', '{} ') + '}') then begin
            if not SalesHeader.GetBySystemId(InvoiceGuid) then
                Error('Sales invoice with id %1 was not found. It may already be posted.', invoiceId);
        end else
            if not SalesHeader.Get(SalesHeader."Document Type"::Invoice, CopyStr(invoiceId, 1, MaxStrLen(SalesHeader."No."))) then
                Error('Sales invoice %1 was not found. It may already be posted.', invoiceId);

        if SalesHeader."Document Type" <> SalesHeader."Document Type"::Invoice then
            Error('Document %1 is not a sales invoice.', SalesHeader."No.");

        InvoiceNo := SalesHeader."No.";

        // Store the POD reference on the invoice, then post it
        SalesHeader."External Document No." := CopyStr(podReference, 1, MaxStrLen(SalesHeader."External Document No."));
        SalesHeader.Modify(true);

        SalesPost.Run(SalesHeader);

        // Find the posted invoice number
        SalesInvHeader.SetRange("Pre-Assigned No.", InvoiceNo);
        if SalesInvHeader.FindLast() then
            exit(StrSubstNo('Sales invoice %1 posted as %2 with POD reference %3.', InvoiceNo, SalesInvHeader."No.", podReference));

        exit(StrSubstNo('Sales invoice %1 posted with POD reference %2.', InvoiceNo, podReference));
    end;
}