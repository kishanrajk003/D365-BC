// Adds a "Send to Odoo (TMS)" button to the Sales Return Order page (Home tab, with Post and Release).
pageextension 50107 "TMS Return Order Button" extends "Sales Return Order"
{
    actions
    {
        addlast(processing)
        {
            action(TMSSendToOdoo)
            {
                ApplicationArea = All;
                Caption = 'Send to Odoo (TMS)';
                Image = SendTo;
                ToolTip = 'Sends this return order, with its lines and lot/serial numbers, to Odoo so the pickup can be planned.';

                trigger OnAction()
                begin
                    // Runs the send right now, so any error shows on screen
                    Codeunit.Run(Codeunit::"TMS Return Order Webhook", Rec);
                    Message('Return order %1 sent to Odoo.', Rec."No.");
                end;
            }
        }
    }
}
