pageextension 50106 "TMS Whse Shipment Sync" extends "Warehouse Shipment"
{
    actions
    {
        addlast(processing)
        {
            action(TMSSyncToOdoo)
            {
                ApplicationArea = All;
                Caption = 'Sync to Transminds';
                ToolTip = 'Sends this warehouse shipment, with its lines and item tracking, to Odoo now.';
                Image = SendTo;

                trigger OnAction()
                begin
                    // Save what is on screen, and commit, because BC does not allow
                    // an HTTP call while a write transaction is still open.
                    CurrPage.SaveRecord();
                    Commit();

                    Codeunit.Run(Codeunit::"TMS Whse Shipment Webhook", Rec);
                    Message('Warehouse shipment %1 sent to Odoo.', Rec."No.");
                end;
            }
        }
    }
}
