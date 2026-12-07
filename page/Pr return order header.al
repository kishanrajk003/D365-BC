page 50136 "Purchase Return Order API"
{
    PageType = API;
    APIPublisher = 'warehouse';
    APIGroup = 'wms';
    APIVersion = 'v1.0';
    EntityName = 'purchaseReturnOrder';
    EntitySetName = 'purchaseReturnOrders';
    SourceTable = "Purchase Header";
    SourceTableView = where("Document Type" = const("Return Order"));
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
                field(vendorNo; Rec."Buy-from Vendor No.")
                {
                    Caption = 'Vendor No';
                }
                field(vendorName; Rec."Buy-from Vendor Name")
                {
                    Caption = 'Vendor Name';
                }
                field(vendorAddress; Rec."Buy-from Address")
                {
                    Caption = 'Vendor Address';
                }
                field(vendorCity; Rec."Buy-from City")
                {
                    Caption = 'Vendor City';
                }
                field(vendorPostCode; Rec."Buy-from Post Code")
                {
                    Caption = 'Vendor Post Code';
                }
                field(vendorCountryRegionCode; Rec."Buy-from Country/Region Code")
                {
                    Caption = 'Vendor Country Region Code';
                }
                field(vendorCreditMemoNo; Rec."Vendor Cr. Memo No.")
                {
                    Caption = 'Vendor Credit Memo No';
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
                field(documentDate; Rec."Document Date")
                {
                    Caption = 'Document Date';
                }
                field(currencyCode; Rec."Currency Code")
                {
                    Caption = 'Currency Code';
                }
                field(totalAmountExcludingTax; Rec.Amount)
                {
                    Caption = 'Total Amount Excluding Tax';
                }
                field(totalAmountIncludingTax; Rec."Amount Including VAT")
                {
                    Caption = 'Total Amount Including Tax';
                }
                part(lines; "Purchase Return Line API")
                {
                    Caption = 'Lines';
                    EntityName = 'purchaseReturnLine';
                    EntitySetName = 'purchaseReturnLines';
                    SubPageLink = "Document Type" = field("Document Type"), "Document No." = field("No.");
                }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Rec.CalcFields(Amount, "Amount Including VAT");
    end;
}