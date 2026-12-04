page 50138 "Purchase Return Track API"
{
    PageType = API;
    APIPublisher = 'warehouse';
    APIGroup = 'wms';
    APIVersion = 'v1.0';
    EntityName = 'returntrackingLine';
    EntitySetName = 'trackingLines';
    SourceTable = "Reservation Entry";
    ODataKeyFields = "Entry No.";
    Editable = false;
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            repeater(Control1)
            {
                field(entryNo; Rec."Entry No.")
                {
                    Caption = 'Entry No';
                }
                field(itemNo; Rec."Item No.")
                {
                    Caption = 'Item No';
                }
                field(lotNo; Rec."Lot No.")
                {
                    Caption = 'Lot No';
                }
                field(serialNo; Rec."Serial No.")
                {
                    Caption = 'Serial No';
                }
                field(quantity; Rec.Quantity)
                {
                    Caption = 'Quantity';
                }
                field(expirationDate; Rec."Expiration Date")
                {
                    Caption = 'Expiration Date';
                }
                field(sourceId; Rec."Source ID")
                {
                    Caption = 'Source ID';
                }
                field(sourceRefNo; Rec."Source Ref. No.")
                {
                    Caption = 'Source Ref No';
                }
            }
        }
    }

    // Filter to Purchase Return Order tracking entries only
    trigger OnOpenPage()
    begin
        Rec.SetRange("Source Type", 39); // 39 = Purchase Line
        Rec.SetRange(Positive, false);
    end;
}