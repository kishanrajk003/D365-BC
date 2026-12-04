page 50137 "Purchase Return Line API"
{
    PageType = API;
    APIPublisher = 'warehouse';
    APIGroup = 'wms';
    APIVersion = 'v1.0';
    EntityName = 'returnOrderLine';
    EntitySetName = 'returnOrderLines';
    SourceTable = "Purchase Line";
    ODataKeyFields = SystemId;
    Editable = false;
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            repeater(Control1)
            {
                // Line fields
                field(id; Rec.SystemId)
                {
                    Caption = 'Id';
                }
                field(documentNo; Rec."Document No.")
                {
                    Caption = 'Document No';
                }
                field(lineNo; Rec."Line No.")
                {
                    Caption = 'Line No';
                }
                field(itemNo; Rec."No.")
                {
                    Caption = 'Item No';
                }
                field(description; Rec.Description)
                {
                    Caption = 'Description';
                }
                field(quantity; Rec.Quantity)
                {
                    Caption = 'Quantity';
                }
                field(unitOfMeasureCode; Rec."Unit of Measure Code")
                {
                    Caption = 'Unit Of Measure Code';
                }
                field(unitCost; Rec."Direct Unit Cost")
                {
                    Caption = 'Unit Cost';
                }
                field(locationCode; Rec."Location Code")
                {
                    Caption = 'Location Code';
                }
                field(returnReasonCode; Rec."Return Reason Code")
                {
                    Caption = 'Return Reason Code';
                }

                // EMBED LOT/SERIAL TRACKING INSIDE EACH LINE
                part(tracking; "Purchase Return Track API")
                {
                    Caption = 'Tracking';
                    EntityName = 'returntrackingLine';
                    EntitySetName = 'trackingLines';
                    SubPageLink = "Source Type" = const(39),
                                  "Source Subtype" = const(5),
                                  "Source ID" = field("Document No."),
                                  "Source Ref. No." = field("Line No.");
                }
            }
        }
    }

    // Filter to Return Order lines only
    trigger OnOpenPage()
    begin
        Rec.SetRange("Document Type", Rec."Document Type"::"Return Order");
    end;
}