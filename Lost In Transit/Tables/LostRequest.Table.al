table 50170 "TMS Lost Request"
{
    DataClassification = CustomerContent;
    ObsoleteState = Removed;
    ObsoleteReason = 'Retired request API. Use TMSLostReturn instead.';

    fields
    {
        field(1; Reference; Code[50]) { }
        field(2; "Sales Order No."; Code[20]) { }
        field(3; "Location Code"; Code[10]) { TableRelation = Location; }
        field(4; "Return Reason Code"; Code[10]) { TableRelation = "Return Reason"; }
        field(5; "Return Order No."; Code[20]) { Editable = false; }
    }

    keys
    {
        key(PK; Reference) { Clustered = true; }
    }
}
