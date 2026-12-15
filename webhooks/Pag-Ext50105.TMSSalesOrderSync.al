pageextension 50105 "TMS Sales Order Sync" extends "Sales Order"
{
    actions
    {
        addlast(processing)
        {
            action(TMSSyncToOdoo)
            {
                ApplicationArea = All;
                Caption = 'Sync to Transminds';
                ToolTip = 'Sends this sales order, with all its lines, to Odoo now.';
                Image = SendTo;

                trigger OnAction()
                begin
                    // Save what is on screen, and commit, because BC does not allow
                    // an HTTP call while a write transaction is still open.
                    CurrPage.SaveRecord();
                    Commit();

                    Codeunit.Run(Codeunit::"TMS Sales Order Webhook", Rec);
                    Message('Sales order %1 sent to Odoo.', Rec."No.");
                end;
            }
        }
    }
}
