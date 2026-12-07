page 50138 "Purchase Return Track API"
{
    PageType = API;
    APIPublisher = 'warehouse';
    APIGroup = 'wms';
    APIVersion = 'v1.0';
    EntityName = 'purchaseReturnTrackingLine';
    EntitySetName = 'purchaseReturnTracking';
    SourceTable = "Reservation Entry";
    SourceTableView = where("Item Tracking" = filter(<> None));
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
                field(trackingType; TrackingTypeText)
                {
                    Caption = 'Tracking Type';
                }
                field(lotNo; Rec."Lot No.")
                {
                    Caption = 'Lot No';
                }
                field(serialNo; Rec."Serial No.")
                {
                    Caption = 'Serial No';
                }
                field(quantity; QuantityPositive)
                {
                    Caption = 'Quantity';
                }
                field(expirationDate; Rec."Expiration Date")
                {
                    Caption = 'Expiration Date';
                }
            }
        }
    }

    var
        TrackingTypeText: Text[20];
        QuantityPositive: Decimal;

    trigger OnAfterGetRecord()
    begin
        if (Rec."Lot No." <> '') and (Rec."Serial No." <> '') then
            TrackingTypeText := 'Lot and Serial'
        else
            if Rec."Serial No." <> '' then
                TrackingTypeText := 'Serial'
            else
                TrackingTypeText := 'Lot';

        // Return shipments reduce stock, so the quantity is stored as negative
        QuantityPositive := Abs(Rec."Quantity (Base)");
    end;
}