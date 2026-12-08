query 50103 "Stock By Location"
{
    QueryType = Normal;

    elements
    {
        dataitem(ItemLedgerEntry; "Item Ledger Entry")
        {
            column(Location_Code; "Location Code") { }
            column(Item_No; "Item No.") { }
            column(Quantity; Quantity)
            {
                Method = Sum;
            }
            dataitem(Item; Item)
            {
                DataItemLink = "No." = ItemLedgerEntry."Item No.";
                SqlJoinType = InnerJoin;
                column(Description; Description) { }
            }
        }
    }
}