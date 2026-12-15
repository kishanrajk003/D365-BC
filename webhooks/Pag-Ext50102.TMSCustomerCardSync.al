pageextension 50102 "TMS Customer Card Sync" extends "Customer Card"
{
    actions
    {
        addlast(processing)
        {
            action(TMSSyncToOdoo)
            {
                ApplicationArea = All;
                Caption = 'Sync to Transminds';
                ToolTip = 'Sends this customer and its ship-to addresses to Odoo now.';
                Image = SendTo;

                trigger OnAction()
                begin
                    // Save what is on screen, and commit, because BC does not allow
                    // an HTTP call while a write transaction is still open.
                    CurrPage.SaveRecord();
                    Commit();

                    Codeunit.Run(Codeunit::"TMS Customer Webhook", Rec);
                    Message('Customer %1 sent to Odoo.', Rec."No.");
                end;
            }
        }
    }
}
