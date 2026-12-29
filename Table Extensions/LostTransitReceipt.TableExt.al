tableextension 50116 "TMS Lost Transit Receipt" extends "Return Receipt Header"
{
    fields
    {
        field(50115; "Lost In Transit"; Boolean)
        {
            DataClassification = CustomerContent;
            Editable = false;
        }
        field(50116; "TMS Message"; Text[250])
        {
            DataClassification = CustomerContent;
            Editable = false;
        }
        field(50117; "TMS Reference No."; Code[50])
        {
            DataClassification = CustomerContent;
            Editable = false;
        }
        field(50123; "Create Replacement"; Boolean)
        {
            DataClassification = CustomerContent;
            Editable = false;
        }
    }
    keys
    {
        key(TMSReference; "TMS Reference No.") { }
    }
}
