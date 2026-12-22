table 50101 "Invoice API Setup"
{
    fields
    {
        field(1; "Primary Key"; Code[10]) { }
        field(2; "Tenant ID"; Text[50]) { }
        field(3; "Environment Name"; Text[50]) { }
        field(4; "Company ID"; Text[50]) { }
        field(5; "Client ID"; Text[50]) { }
    }
    keys { key(PK; "Primary Key") { Clustered = true; } }
}