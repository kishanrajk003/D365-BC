page 50134 "Posted Whse Shipment Line API"
{
    PageType = API;
    APIPublisher = 'warehouse';
    APIGroup = 'wms';
    APIVersion = 'v1.0';
    EntityName = 'postedLine';
    EntitySetName = 'postedLines';
    SourceTable = "Posted Whse. Shipment Line";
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
                field(postedSourceNo; Rec."Posted Source No.")
                {
                    Caption = 'Posted Source No';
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
                field(postingDate; Rec."Posting Date")
                {
                    Caption = 'Posting Date';
                }
                part(tracking; "Posted Whse Shipment Track API")
                {
                    Caption = 'Tracking';
                    EntityName = 'postedTrackingLine';
                    EntitySetName = 'postedTracking';
                    SubPageLink = "Document No." = field("Posted Source No."), "Document Line No." = field("Source Line No."), "Item No." = field("Item No.");
                }
            }
        }
    }
}