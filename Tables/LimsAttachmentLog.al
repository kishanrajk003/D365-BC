table 50145 "LIMS Attachment Log"
{
    Caption = 'LIMS Attachment Log';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Entry No."; Integer) { Caption = 'Entry No.'; AutoIncrement = true; }
        field(2; "LIMS Report ID"; Text[50]) { Caption = 'LIMS Report ID'; }
        field(3; "Sales Order No."; Code[20]) { Caption = 'Sales Order No.'; }
        field(4; "File Name"; Text[250]) { Caption = 'File Name'; }
        field(5; "File Size"; Integer) { Caption = 'File Size (bytes)'; }
        field(6; Status; Option)
        {
            Caption = 'Status';
            OptionMembers = Success,Failed;
            OptionCaption = 'Success,Failed';
        }
        field(7; "Result Text"; Text[250]) { Caption = 'Result'; }
        field(8; "Received At"; DateTime) { Caption = 'Received At'; }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
        key(ReportStatus; "LIMS Report ID", Status) { }
    }
}