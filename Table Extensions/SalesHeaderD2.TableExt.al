tableextension 50102 "LIMS Sales Header" extends "Sales Header"
{
    fields
    {
        field(50110; "LIMS Sent"; Boolean)
        {
            Caption = 'Sent to LIMS';
            Editable = false;
            DataClassification = CustomerContent;
        }
        field(50123; "Create Replacement"; Boolean)
        {
            DataClassification = CustomerContent;
        }
    }
}