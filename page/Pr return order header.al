page 50136 "Purchase Return Order API"
{
    PageType = API;
    APIPublisher = 'warehouse';
    APIGroup = 'wms';
    APIVersion = 'v1.0';
    EntityName = 'returnOrder';
    EntitySetName = 'returnOrders';
    SourceTable = "Purchase Header";
    ODataKeyFields = SystemId;
    Editable = false;
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            repeater(Control1)
            {
                // Header fields
                field(id; Rec.SystemId)
                {
                    Caption = 'Id';
                }
                field(number; Rec."No.")
                {
                    Caption = 'Number';
                }
                field(vendorNo; Rec."Buy-from Vendor No.")
                {
                    Caption = 'Vendor No';
                }
                field(vendorName; Rec."Buy-from Vendor Name")
                {
                    Caption = 'Vendor Name';
                }
                field(postingDate; Rec."Posting Date")
                {
                    Caption = 'Posting Date';
                }
                field(status; Rec.Status)
                {
                    Caption = 'Status';
                }
                field(currencyCode; Rec."Currency Code")
                {
                    Caption = 'Currency Code';
                }
                field(locationCode; Rec."Location Code")
                {
                    Caption = 'Location Code';
                }

                // EMBED LINES INSIDE HEADER
                part(lines; "Purchase Return Line API")
                {
                    Caption = 'Lines';
                    EntityName = 'returnOrderLine';
                    EntitySetName = 'returnOrderLines';
                    SubPageLink = "Document Type" = field("Document Type"),
                                  "Document No." = field("No.");
                }
            }
        }
    }

    // Filter to Return Orders only
    trigger OnOpenPage()
    begin
        Rec.SetRange("Document Type", Rec."Document Type"::"Return Order");
    end;
}