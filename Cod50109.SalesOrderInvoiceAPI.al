page 50109 "Sales Order Invoice API"
{
    PageType = API;
    APIPublisher = 'mycompany';
    APIGroup = 'warehouse';
    APIVersion = 'v1.0';
    EntityName = 'invoicingOrder';
    EntitySetName = 'invoicingOrders';
    Caption = 'invoicingOrders';
    SourceTable = "Sales Header";
    SourceTableView = where("Document Type" = const(Order));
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
                field(customerNumber; Rec."Sell-to Customer No.") { Caption = 'Customer No.'; }
                field(postingDate; Rec."Posting Date") { Caption = 'Posting Date'; }
                field(externalDocumentNumber; Rec."External Document No.") { Caption = 'External Document No.'; }
                field(lastModifiedDateTime; Rec.SystemModifiedAt) { Caption = 'Last Modified Date Time'; }
            }
        }
    }

    [ServiceEnabled]
    procedure Invoice(var ActionContext: WebServiceActionContext)
    var
        SalesHeader: Record "Sales Header";
        SalesPost: Codeunit "Sales-Post";
    begin
        SalesHeader.Get(Rec."Document Type", Rec."No.");
        SalesHeader.Ship := false;      // shipment is already posted
        SalesHeader.Invoice := true;    // invoice only
        SalesPost.Run(SalesHeader);

        ActionContext.SetObjectType(ObjectType::Page);
        ActionContext.SetObjectId(Page::"Sales Order Invoice API");
        ActionContext.AddEntityKey(Rec.FieldNo(SystemId), Rec.SystemId);

        // Fully invoiced orders are removed; partially invoiced ones remain
        if SalesHeader.Get(SalesHeader."Document Type", SalesHeader."No.") then
            ActionContext.SetResultCode(WebServiceActionResultCode::Updated)
        else
            ActionContext.SetResultCode(WebServiceActionResultCode::Deleted);
    end;
}