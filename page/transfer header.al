page 50142 "Posted Transfer Shpt Hdr API"
{
    PageType = API;
    APIPublisher = 'warehouse';
    APIGroup = 'wms';
    APIVersion = 'v1.0';
    EntityName = 'postedTransferShipment';
    EntitySetName = 'postedTransferShipments';
    SourceTable = "Transfer Shipment Header";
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
                field(no; Rec."No.")
                {
                    Caption = 'No';
                }
                field(transferOrderNo; Rec."Transfer Order No.")
                {
                    Caption = 'Transfer Order No';
                }
                field(transferFromCode; Rec."Transfer-from Code")
                {
                    Caption = 'Transfer-from Code';
                }
                field(transferToCode; Rec."Transfer-to Code")
                {
                    Caption = 'Transfer-to Code';
                }
                field(inTransitCode; Rec."In-Transit Code")
                {
                    Caption = 'In-Transit Code';
                }
                field(postingDate; Rec."Posting Date")
                {
                    Caption = 'Posting Date';
                }
                field(shipmentDate; Rec."Shipment Date")
                {
                    Caption = 'Shipment Date';
                }
                field(lastModifiedDateTime; Rec.SystemModifiedAt)
                {
                    Caption = 'Last Modified';
                }
                part(lines; "Posted Transfer Shpt Line API")
                {
                    Caption = 'Lines';
                    EntityName = 'postedTransferShipmentLine';
                    EntitySetName = 'postedTransferShipmentLines';
                    SubPageLink = "Document No." = field("No.");
                }
            }
        }
    }
}