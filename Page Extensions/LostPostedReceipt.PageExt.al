pageextension 50143 "TMS Lost Posted Receipt" extends "Posted Return Receipt"
{
    actions
    {
        addlast(Processing)
        {
            action(RetryLostAdjustment)
            {
                ApplicationArea = All;
                Caption = 'Retry Lost Return Adjustment';
                Visible = Rec."Lost In Transit";
                Image = Post;
                trigger OnAction()
                var
                    Job: Codeunit "TMS Lost Return Job";
                begin
                    if Confirm('Retry only the negative adjustment for receipt %1?', false, Rec."No.") then
                        Job.Retry(Rec);
                end;
            }
        }
    }
}
