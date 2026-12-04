page 50133 "Posted Whse Shipment API"
{
    PageType = API;
    APIPublisher = 'warehouse';
    APIGroup = 'wms';
    APIVersion = 'v1.0';
    EntityName = 'postedWarehouseShipment';
    EntitySetName = 'postedWarehouseShipments';
    SourceTable = "Posted Whse. Shipment Header";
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
                field(whseShipmentNo; Rec."Whse. Shipment No.")
                {
                    Caption = 'Whse Shipment No';
                }
                field(locationCode; Rec."Location Code")
                {
                    Caption = 'Location Code';
                }
                field(assignedUserId; Rec."Assigned User ID")
                {
                    Caption = 'Assigned User Id';
                }
                field(postingDate; Rec."Posting Date")
                {
                    Caption = 'Posting Date';
                }
                field(shipmentDate; Rec."Shipment Date")
                {
                    Caption = 'Shipment Date';
                }
                field(sourceDocument; SourceDocumentText)
                {
                    Caption = 'Source Document';
                }
                field(sourceNo; SourceNoText)
                {
                    Caption = 'Source No';
                }
                field(salesShipmentNo; PostedSourceNoText)
                {
                    Caption = 'Sales Shipment No';
                }
                field(customerNo; CustomerNoText)
                {
                    Caption = 'Customer No';
                }
                field(customerName; CustomerNameText)
                {
                    Caption = 'Customer Name';
                }
                field(shipToCode; ShipToCodeText)
                {
                    Caption = 'Ship To Code';
                }
                field(shipToAddress; ShipToAddressText)
                {
                    Caption = 'Ship To Address';
                }
                field(shipToCity; ShipToCityText)
                {
                    Caption = 'Ship To City';
                }
                field(shipToPostCode; ShipToPostCodeText)
                {
                    Caption = 'Ship To Post Code';
                }
                part(lines; "Posted Whse Shipment Line API")
                {
                    Caption = 'Lines';
                    EntityName = 'postedLine';
                    EntitySetName = 'postedLines';
                    SubPageLink = "No." = field("No.");
                }
            }
        }
    }

    var
        SourceDocumentText: Text[50];
        SourceNoText: Code[20];
        PostedSourceNoText: Code[20];
        CustomerNoText: Code[20];
        CustomerNameText: Text[100];
        ShipToCodeText: Code[10];
        ShipToAddressText: Text[100];
        ShipToCityText: Text[30];
        ShipToPostCodeText: Code[20];

    trigger OnAfterGetRecord()
    var
        PostedLine: Record "Posted Whse. Shipment Line";
        SalesShipmentHeader: Record "Sales Shipment Header";
    begin
        SourceDocumentText := '';
        SourceNoText := '';
        PostedSourceNoText := '';
        CustomerNoText := '';
        CustomerNameText := '';
        ShipToCodeText := '';
        ShipToAddressText := '';
        ShipToCityText := '';
        ShipToPostCodeText := '';

        PostedLine.SetRange("No.", Rec."No.");
        if PostedLine.FindFirst() then begin
            SourceDocumentText := Format(PostedLine."Source Document");
            SourceNoText := PostedLine."Source No.";
            PostedSourceNoText := PostedLine."Posted Source No.";

            if PostedLine."Source Document" = PostedLine."Source Document"::"Sales Order" then
                if SalesShipmentHeader.Get(PostedLine."Posted Source No.") then begin
                    CustomerNoText := SalesShipmentHeader."Sell-to Customer No.";
                    CustomerNameText := SalesShipmentHeader."Sell-to Customer Name";
                    ShipToCodeText := SalesShipmentHeader."Ship-to Code";
                    ShipToAddressText := SalesShipmentHeader."Ship-to Address";
                    ShipToCityText := SalesShipmentHeader."Ship-to City";
                    ShipToPostCodeText := SalesShipmentHeader."Ship-to Post Code";
                end;
        end;
    end;
}