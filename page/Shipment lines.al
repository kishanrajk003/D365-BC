page 50131 "Warehouse Shipment Line API"
{
    PageType = API;
    APIPublisher = 'warehouse';
    APIGroup = 'wms';
    APIVersion = 'v1.0';
    EntityName = 'line';
    EntitySetName = 'lines';
    SourceTable = "Warehouse Shipment Line";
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
                field(lineNo; Rec."Line No.")
                {
                    Caption = 'Line No';
                }
                field(sourceLineNo; Rec."Source Line No.")
                {
                    Caption = 'Source Line No';
                }
                field(itemNo; Rec."Item No.")
                {
                    Caption = 'Item No';
                }
                field(description; Rec.Description)
                {
                    Caption = 'Description';
                }
                field(variantCode; Rec."Variant Code")
                {
                    Caption = 'Variant Code';
                }
                field(unitOfMeasureCode; Rec."Unit of Measure Code")
                {
                    Caption = 'Unit Of Measure Code';
                }
                field(binCode; Rec."Bin Code")
                {
                    Caption = 'Bin Code';
                }
                field(quantity; Rec.Quantity)
                {
                    Caption = 'Quantity';
                }
                field(qtyToShip; Rec."Qty. to Ship")
                {
                    Caption = 'Qty To Ship';
                }
                field(qtyPicked; Rec."Qty. Picked")
                {
                    Caption = 'Qty Picked';
                }
                field(qtyShipped; Rec."Qty. Shipped")
                {
                    Caption = 'Qty Shipped';
                }
                part(tracking; "Warehouse Shipment Track API")
                {
                    Caption = 'Tracking';
                    EntityName = 'trackingLine';
                    EntitySetName = 'tracking';
                    SubPageLink = "Source Type" = field("Source Type"), "Source Subtype" = field("Source Subtype"), "Source ID" = field("Source No."), "Source Ref. No." = field("Source Line No.");
                }
            }
        }
    }
}