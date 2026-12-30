table 50171 "TMS Lost Request Line"
{
    DataClassification = CustomerContent;
    ObsoleteState = Removed;
    ObsoleteReason = 'Retired request API. Use TMSLostReturn instead.';

    fields
    {
        field(1; "Entry No."; Integer) { AutoIncrement = true; }
        field(2; "Request Id"; Guid) { TableRelation = "TMS Lost Request".SystemId; }
        field(3; "Item No."; Code[20]) { TableRelation = Item; }
        field(4; "Serial No."; Code[50]) { }
        field(5; "Lot No."; Code[50]) { }
        field(6; Quantity; Decimal) { DecimalPlaces = 0 : 5; }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
        key(Request; "Request Id", "Entry No.") { }
    }
}
