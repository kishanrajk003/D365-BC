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
<<<<<<< HEAD:Lost In Transit/Table Extensions/LostTransitReceipt.TableExt.al
=======

>>>>>>> deed13202996f63c103326eb5e8a0c46da4ec86e:Table Extensions/LostTransitReceipt.TableExt.al
    }
    keys
    {
        key(TMSReference; "TMS Reference No.") { }
    }
}
