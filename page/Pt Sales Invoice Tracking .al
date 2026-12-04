page 50141 "Posted Sales Inv Track API"
{
    PageType = API;
    APIPublisher = 'warehouse';
    APIGroup = 'wms';
    APIVersion = 'v1.0';
    EntityName = 'postedSalesInvoiceTrackingLine';
    EntitySetName = 'postedSalesInvoiceTrackingLines';
    SourceTable = "Value Entry";
    ODataKeyFields = SystemId;
    Editable = false;
    DelayedInsert = true;

    // A posted invoice line is linked to its item ledger entries through
    // Value Entries (Document Type = Sales Invoice). Lot / serial numbers
    // are read from the related Item Ledger Entry.
    layout
    {
        area(Content)
        {
            repeater(Control1)
            {
                field(id; Rec.SystemId)
                {
                    Caption = 'Id';
                }
                field(documentNo; Rec."Document No.")
                {
                    Caption = 'Document No';
                }
                field(documentLineNo; Rec."Document Line No.")
                {
                    Caption = 'Document Line No';
                }
                field(itemNo; Rec."Item No.")
                {
                    Caption = 'Item No';
                }
                field(itemLedgerEntryNo; Rec."Item Ledger Entry No.")
                {
                    Caption = 'Item Ledger Entry No';
                }
                field(lotNo; LotNo)
                {
                    Caption = 'Lot No';
                }
                field(serialNo; SerialNo)
                {
                    Caption = 'Serial No';
                }
                field(expirationDate; ExpirationDate)
                {
                    Caption = 'Expiration Date';
                }
                field(quantity; InvoicedQty)
                {
                    Caption = 'Quantity';
                }
            }
        }
    }

    var
        LotNo: Code[50];
        SerialNo: Code[50];
        ExpirationDate: Date;
        InvoicedQty: Decimal;

    trigger OnOpenPage()
    begin
        // Only sales invoice direct cost entries (one per tracked ledger entry)
        Rec.SetRange("Document Type", Rec."Document Type"::"Sales Invoice");
        Rec.SetRange("Item Ledger Entry Type", Rec."Item Ledger Entry Type"::Sale);
        Rec.SetRange("Entry Type", Rec."Entry Type"::"Direct Cost");
    end;

    trigger OnAfterGetRecord()
    var
        ItemLedgerEntry: Record "Item Ledger Entry";
    begin
        LotNo := '';
        SerialNo := '';
        ExpirationDate := 0D;
        InvoicedQty := Abs(Rec."Invoiced Quantity");

        if ItemLedgerEntry.Get(Rec."Item Ledger Entry No.") then begin
            LotNo := ItemLedgerEntry."Lot No.";
            SerialNo := ItemLedgerEntry."Serial No.";
            ExpirationDate := ItemLedgerEntry."Expiration Date";
        end;
    end;
}
