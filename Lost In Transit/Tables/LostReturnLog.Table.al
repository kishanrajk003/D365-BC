table 50125 "TMS Lost Return Log"
{
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;

    DataClassification = CustomerContent;
    fields
    {
        field(1; "TMS Reference No."; Code[50]) { }
        field(2; "Return Order No."; Code[20]) { }
        field(3; "Receipt No."; Code[20]) { }
        field(4; "Credit Memo No."; Code[20]) { }
        field(5; Adjusted; Boolean) { }
        field(6; "Last Error"; Text[2048]) { }
        field(7; "Adjustment Reason Code"; Code[10]) { }
        field(8; "Adjusted At"; DateTime) { }
        field(9; "Sales Order No."; Code[20]) { }
        field(10; "Sales Invoice No."; Code[20]) { }
        field(11; "Return Reason Code"; Code[10]) { }
    }
    keys { key(PK; "TMS Reference No.") { Clustered = true; } }
}
