tableextension 50102 "LIMS Sales Header" extends "Sales Header"
{
    fields
    {
        field(50110; "LIMS Sent"; Boolean)
        {
            Caption = 'Sample Sent';
            Editable = false;
            DataClassification = CustomerContent;
        }

    }
}