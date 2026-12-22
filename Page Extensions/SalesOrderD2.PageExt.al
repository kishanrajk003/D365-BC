pageextension 50134 "Sales Order D2" extends "Sales Order"
{
    layout
    {
        addlast(General)
        {
            field("D2 Order No."; Rec."D2 Order No.") { ApplicationArea = All; }
        }
    }
    actions
    {
        addlast(processing)
        {
            action(SendToD2)
            {
                ApplicationArea = All;
                Caption = 'Create Sales Invoice';
                ToolTip = 'Creates a draft sales invoice from this order through the API.';
                Image = SendTo;

                trigger OnAction()
                var
                    D2: Codeunit "D2 Integration";
                begin
                    CurrPage.SaveRecord();
                    Commit();
                    D2.SendInvoice(Rec);
                    CurrPage.Update(false);
                end;
            }
        }
        addlast(Category_Process)
        {
            actionref(SendToD2_Promoted; SendToD2) { }
        }
    }
}