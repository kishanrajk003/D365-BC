table 50100 "TMS Setup"
{
    Caption = 'TMS Setup';
    DataClassification = CustomerContent;
    ObsoleteState = Removed;
    ObsoleteReason = 'No longer used.';
    ObsoleteTag = '1.0.0.5'; // use your app version

    fields
    {
        field(1; "Primary Key"; Code[10]) { Caption = 'Primary Key'; }
        field(2; "Webhook Base URL"; Text[250]) { Caption = 'Webhook Base URL'; }
    }

    keys
    {
        key(PK; "Primary Key") { Clustered = true; }
    }
}