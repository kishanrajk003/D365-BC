// Temporary sandbox action. Remove after verifying the return.
pageextension 50120 "TMS Lost Test" extends "Sales Return Order List"
{
    actions
    {
        addlast(Processing)
        {
            action(TestLostReturn)
            {
                Caption = 'Test Lost Return';
                ApplicationArea = All;

                trigger OnAction()
                var
                    Api: Codeunit "TMS Lost Return API";
                begin
                    Message('Created: %1', Api.CreateLostReturn(
                        '{"reference":"TMS-001","salesOrderNo":"101130","lines":[' +
                        '{"itemNo":"1003","serialNo":"SN00260","lotNo":"LOT0031","quantity":1},' +
                        '{"itemNo":"1003","serialNo":"SN00261","lotNo":"LOT0031","quantity":1}]}'));
                end;
            }
        }
    }
}
