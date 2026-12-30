table 50123 "TMS Lost Return Setup"
{
    InherentPermissions = RIMDX;
    InherentEntitlements = RIMDX;

    DataClassification = CustomerContent;
    fields
    {
        field(1; Code; Code[10]) { }
        field(2; "Hold Hours"; Integer)
        {
            InitValue = 24;
            MinValue = 0;
        }
        field(3; "Adjustment Reason Code"; Code[10]) { TableRelation = "Reason Code"; }
    }
    keys { key(PK; Code) { Clustered = true; } }
}
