pageextension 50134 "LIMS Sales Order" extends "Sales Order"
{
    layout
    {
        addlast(General)
        {
            field("LIMS Sent"; Rec."LIMS Sent") { ApplicationArea = All; }
        }
    }
    actions
    {
        addlast(processing)
        {
            action(SendToLIMS)
            {
                ApplicationArea = All;
                Caption = 'Send to LIMS';
                ToolTip = 'Sends this order to LIMS as a sample.';
                Image = SendTo;

                trigger OnAction()
                var
                    Lims: Codeunit "LIMS Integration";
                begin
                    CurrPage.SaveRecord();
                    Commit();
                    Lims.SendSample(Rec);
                    CurrPage.Update(false);
                end;
            }
        }
        addlast(Category_Process)
        {
            actionref(SendToLIMS_Promoted; SendToLIMS) { }
        }
    }
}