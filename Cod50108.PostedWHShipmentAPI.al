page 50108 "Posted WH Shipment API"
{
    PageType = API;
    APIPublisher = 'mycompany';
    APIGroup = 'warehouse';
    APIVersion = 'v1.0';
    EntityName = 'postedWarehouseShipment';
    EntitySetName = 'postedWarehouseShipments';
    Caption = 'postedWarehouseShipments';
    SourceTable = "Posted Whse. Shipment Header";
    ODataKeyFields = SystemId;
    DelayedInsert = true;
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                field(id; Rec.SystemId) { Caption = 'Id'; }
                field(number; Rec."No.") { Caption = 'No.'; }
                field(whseShipmentNo; Rec."Whse. Shipment No.") { Caption = 'Whse. Shipment No.'; }
                field(locationCode; Rec."Location Code") { Caption = 'Location Code'; }
                field(postingDate; Rec."Posting Date") { Caption = 'Posting Date'; }
                field(assignedUserId; Rec."Assigned User ID") { Caption = 'Assigned User ID'; }
                field(lastModifiedDateTime; Rec.SystemModifiedAt) { Caption = 'Last Modified Date Time'; }
            }
        }
    }
}