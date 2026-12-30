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
<<<<<<< HEAD

=======
        field(50114; "Manufacturing Date"; Date) { DataClassification = CustomerContent; }
        field(50120; "Expiry Date"; Date) { DataClassification = CustomerContent; }
        field(50122; "Expiry Type"; Option)
        {
            Caption = 'Expiry Date Type';
            OptionMembers = " ","Retest Date","Expiry Date";
            DataClassification = CustomerContent;
        }

        // old fields, not used; kept so publishing doesn't fail
        field(50111; "Batch Size Unit"; Integer) { DataClassification = CustomerContent; }
        field(50112; "Pack Size"; Decimal) { DataClassification = CustomerContent; }
        field(50113; "Pack Size Unit"; Integer) { DataClassification = CustomerContent; }
        field(50121; "Expiry Date Type"; Text[30]) { DataClassification = CustomerContent; }
        field(50118; "Mfg. Month"; Text[7]) { DataClassification = CustomerContent; }
        field(50119; "Expiry Month"; Text[7]) { DataClassification = CustomerContent; }
>>>>>>> deed13202996f63c103326eb5e8a0c46da4ec86e
    }
}