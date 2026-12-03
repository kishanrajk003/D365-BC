query 50108 "Sales Order All Data"
{
    Caption = 'Sales Order All Data';
    QueryType = Normal;

    elements
    {
        dataitem(SalesHeader; "Sales Header")
        {
            DataItemTableFilter = "Document Type" = const(Order);

            column(OrderNo; "No.")
            {
            }
            column(ExternalDocumentNo; "External Document No.")
            {
            }
            column(OrderDate; "Order Date")
            {
            }
            column(ShipmentDate; "Shipment Date")
            {
            }
            column(CustomerNo; "Sell-to Customer No.")
            {
            }
            column(CustomerName; "Sell-to Customer Name")
            {
            }
            column(HeaderLocationCode; "Location Code")
            {
            }
            column(Status; Status)
            {
            }
            column(CurrencyCode; "Currency Code")
            {
            }

            dataitem(SalesLine; "Sales Line")
            {
                DataItemLink = "Document Type" = SalesHeader."Document Type", "Document No." = SalesHeader."No.";
                SqlJoinType = LeftOuterJoin;

                column(LineNo; "Line No.")
                {
                }
                column(LineType; Type)
                {
                }
                column(ItemNo; "No.")
                {
                }
                column(LineDescription; Description)
                {
                }
                column(LineLocationCode; "Location Code")
                {
                }
                column(BinCode; "Bin Code")
                {
                }
                column(UnitOfMeasureCode; "Unit of Measure Code")
                {
                }
                column(Quantity; Quantity)
                {
                }
                column(QuantityShipped; "Quantity Shipped")
                {
                }
                column(OutstandingQuantity; "Outstanding Quantity")
                {
                }
                column(UnitPrice; "Unit Price")
                {
                }
                column(LineAmount; "Line Amount")
                {
                }
            }
        }
    }
}