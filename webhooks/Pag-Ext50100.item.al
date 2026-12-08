pageextension 50104 "TMS Item Test" extends "Item List"
{
    actions
    {
        addlast(processing)
        {
            action(TMSTestPing)
            {
                ApplicationArea = All;
                Caption = 'TMS Test Ping';
                Image = SendTo;

                trigger OnAction()
                begin
                    Codeunit.Run(Codeunit::"TMS Item Webhook", Rec);
                    Message('Sent. Odoo accepted item %1.', Rec."No.");
                end;
            }
        }
    }
}
