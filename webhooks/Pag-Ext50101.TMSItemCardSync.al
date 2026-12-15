pageextension 50101 "TMS Item Card Sync" extends "Item Card"
{
    actions
    {
        addlast(processing)
        {
            action(TMSSyncToOdoo)
            {
                ApplicationArea = All;
                Caption = 'Sync to Transminds';
                ToolTip = 'Sends this item to Odoo now.';
                Image = SendTo;

                trigger OnAction()
                begin
                    // Save what is on screen, and commit, because BC does not allow
                    // an HTTP call while a write transaction is still open.
                    CurrPage.SaveRecord();
                    Commit();

                    Codeunit.Run(Codeunit::"TMS Item Webhook", Rec);
                    Message('Item %1 sent to Odoo.', Rec."No.");
                end;
            }
        }
        addfirst(Promoted)
        {
            actionref(TMSSyncToOdoo_Promoted; TMSSyncToOdoo)
            {
            }
        }
    }
}
