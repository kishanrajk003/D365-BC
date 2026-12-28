table 50151 "LIMS Send Log"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Entry No."; Integer) { AutoIncrement = true; }
        field(2; "Sales Order No."; Code[20]) { }
        field(3; "Sent At"; DateTime) { }
        field(4; "Sent By"; Code[50]) { DataClassification = EndUserIdentifiableInformation; }
        field(5; Status; Option) { OptionMembers = Success,Failed; }
        field(6; "HTTP Status Code"; Integer) { BlankZero = true; }
        field(7; Message; Text[2048]) { }
        field(8; Response; Text[2048]) { }
    }
    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
        key(Order; "Sales Order No.") { }
    }
}