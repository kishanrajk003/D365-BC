pageextension 50103 "TMS Location Card Sync" extends "Location Card"
{
    actions
    {
        addlast(processing)
        {
            action(TMSSyncToOdoo)
            {
                ApplicationArea = All;
                Caption = 'Sync to Transminds';
                ToolTip = 'Sends this location to Odoo now.';
                Image = SendTo;

                trigger OnAction()
                begin
                    // Save what is on screen, and commit, because BC does not allow
                    // an HTTP call while a write transaction is still open.
                    CurrPage.SaveRecord();
                    Commit();

                    Codeunit.Run(Codeunit::"TMS Location Webhook", Rec);
                    Message('Location %1 sent to Odoo.', Rec.Code);
                end;
            }
        }
    }
}
