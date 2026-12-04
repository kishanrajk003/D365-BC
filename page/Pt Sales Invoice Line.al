page 50140 "Posted Sales Inv Line API"
{
    PageType = API;
    APIPublisher = 'warehouse';
    APIGroup = 'wms';
    APIVersion = 'v1.0';
    EntityName = 'postedSalesInvoiceLine';
    EntitySetName = 'postedSalesInvoiceLines';
    SourceTable = "Sales Invoice Line";
    ODataKeyFields = SystemId;
    Editable = false;
    DelayedInsert = true;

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
                field(lineNo; Rec."Line No.")
                {
                    Caption = 'Line No';
                }
                field(lineType; Rec.Type)
                {
                    Caption = 'Type';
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
                field(unitPrice; Rec."Unit Price")
                {
                    Caption = 'Unit Price';
                }
                field(lineDiscountPercent; Rec."Line Discount %")
                {
                    Caption = 'Line Discount %';
                }
                field(lineAmount; Rec."Line Amount")
                {
                    Caption = 'Line Amount';
                }
                field(locationCode; Rec."Location Code")
                {
                    Caption = 'Location Code';
                }

                // Lot / serial tracking for this invoice line
                part(tracking; "Posted Sales Inv Track API")
                {
                    Caption = 'Tracking';
                    EntityName = 'postedSalesInvoiceTrackingLine';
                    EntitySetName = 'postedSalesInvoiceTrackingLines';
                    SubPageLink = "Document No." = field("Document No."),
                                  "Document Line No." = field("Line No.");
                }
            }
        }
    }
}
