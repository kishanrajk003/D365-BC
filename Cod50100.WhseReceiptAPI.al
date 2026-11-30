codeunit 50100 "Whse Receipt API"
{
    [ServiceEnabled]
    procedure PostReceipt(receiptNo: Code[20]): Text
    var
        WhseRcptLine: Record "Warehouse Receipt Line";
        WhsePostReceipt: Codeunit "Whse.-Post Receipt";
    begin
        WhseRcptLine.SetRange("No.", receiptNo);
        if not WhseRcptLine.FindFirst() then
            Error('Warehouse receipt %1 was not found or has no lines.', receiptNo);

        WhsePostReceipt.Run(WhseRcptLine);
        exit('Posted ' + receiptNo);
    end;
}