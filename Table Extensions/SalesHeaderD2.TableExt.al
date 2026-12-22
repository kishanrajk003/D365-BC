tableextension 50102 "Sales Header D2" extends "Sales Header"
{
    fields
    {
        field(50100; "D2 Order No."; Code[20])
        {
            Caption = 'D2 Invoice No.';
            Editable = false;
            DataClassification = CustomerContent;
        }
    }
}