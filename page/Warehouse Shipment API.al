page 50130 "Warehouse Shipment API"
{
    PageType = API;
    APIPublisher = 'warehouse';
    APIGroup = 'wms';
    APIVersion = 'v1.0';
    EntityName = 'warehouseShipment';
    EntitySetName = 'warehouseShipments';
    SourceTable = "Warehouse Shipment Header";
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
                field(locationCode; Rec."Location Code")
                {
                    Caption = 'Location Code';
                }
                field(status; Rec.Status)
                {
                    Caption = 'Status';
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
                part(lines; "Warehouse Shipment Line API")
                {
                    Caption = 'Lines';
                    EntityName = 'line';
                    EntitySetName = 'lines';
                    SubPageLink = "No." = field("No.");
                }
            }
        }
    }

    var
        SourceDocumentText: Text[50];
        SourceNoText: Code[20];
        CustomerNoText: Code[20];
        CustomerNameText: Text[100];
        ShipToCodeText: Code[10];
        ShipToAddressText: Text[100];
        ShipToCityText: Text[30];
        ShipToPostCodeText: Code[20];

    trigger OnAfterGetRecord()
    var
        WhseShipmentLine: Record "Warehouse Shipment Line";
        SalesHeader: Record "Sales Header";
    begin
        SourceDocumentText := '';
        SourceNoText := '';
        CustomerNoText := '';
        CustomerNameText := '';
        ShipToCodeText := '';
        ShipToAddressText := '';
        ShipToCityText := '';
        ShipToPostCodeText := '';

        WhseShipmentLine.SetRange("No.", Rec."No.");
        if WhseShipmentLine.FindFirst() then begin
            SourceDocumentText := Format(WhseShipmentLine."Source Document");
            SourceNoText := WhseShipmentLine."Source No.";

            if WhseShipmentLine."Source Document" = WhseShipmentLine."Source Document"::"Sales Order" then
                if SalesHeader.Get(SalesHeader."Document Type"::Order, WhseShipmentLine."Source No.") then begin
                    CustomerNoText := SalesHeader."Sell-to Customer No.";
                    CustomerNameText := SalesHeader."Sell-to Customer Name";
                    ShipToCodeText := SalesHeader."Ship-to Code";
                    ShipToAddressText := SalesHeader."Ship-to Address";
                    ShipToCityText := SalesHeader."Ship-to City";
                    ShipToPostCodeText := SalesHeader."Ship-to Post Code";
                end;
        end;
    end;

    // Same as: Post Shipment -> Ship
    [ServiceEnabled]
    procedure Ship(var ActionContext: WebServiceActionContext)
    begin
        PostShipment(ActionContext, false);
    end;

    // Same as: Post Shipment -> Ship and Invoice
    [ServiceEnabled]
    procedure ShipAndInvoice(var ActionContext: WebServiceActionContext)
    begin
        PostShipment(ActionContext, true);
    end;

    local procedure PostShipment(var ActionContext: WebServiceActionContext; PostInvoice: Boolean)
    var
        WhseShptHeader: Record "Warehouse Shipment Header";
        WhseShptLine: Record "Warehouse Shipment Line";
        WhsePostShipment: Codeunit "Whse.-Post Shipment";
    begin
        WhseShptLine.SetRange("No.", Rec."No.");
        if not WhseShptLine.FindFirst() then
            Error('Warehouse shipment %1 has no lines.', Rec."No.");

        WhsePostShipment.SetPostingSettings(PostInvoice); // false = Ship, true = Ship and Invoice
        WhsePostShipment.SetPrint(false);
        WhsePostShipment.Run(WhseShptLine);

        ActionContext.SetObjectType(ObjectType::Page);
        ActionContext.SetObjectId(Page::"Warehouse Shipment API");
        ActionContext.AddEntityKey(Rec.FieldNo(SystemId), Rec.SystemId);

        // Fully shipped shipments are removed; partially shipped ones remain
        if WhseShptHeader.Get(Rec."No.") then
            ActionContext.SetResultCode(WebServiceActionResultCode::Updated)
        else
            ActionContext.SetResultCode(WebServiceActionResultCode::Deleted);
    end;
}