pageextension 50118 "TMS Lost Transit Return" extends "Sales Return Order"
{
    layout
    {
        addlast(General)
        {
            field("Lost In Transit"; Rec."Lost In Transit") { ApplicationArea = All; }
            field("TMS Message"; Rec."TMS Message") { ApplicationArea = All; }
            field("TMS Reference No."; Rec."TMS Reference No.") { ApplicationArea = All; }
        }
    }

    actions
    {
        addlast(Processing)
        {
            action(PostLostReturnNow)
            {
                Caption = 'Post Lost Return Now';
                ApplicationArea = All;
                Image = Post;
                Visible = Rec."Lost In Transit";
                trigger OnAction()
                var
                    Job: Codeunit "TMS Lost Return Job";
                    OrderNo: Code[20];
                begin
                    OrderNo := Rec."No.";
                    if not Confirm('Skip the hold and post receipt, credit memo and negative adjustment for %1 now?', false, OrderNo) then
                        exit;
                    CurrPage.SaveRecord();
                    Job.PostNow(Rec);
                    if not Rec.Get(Rec."Document Type"::"Return Order", OrderNo) then
                        CurrPage.Close();
                end;
            }
        }
        modify(TMSSendToOdoo)
        {
            trigger OnBeforeAction()
            begin
                if Rec."Lost In Transit" then
                    Error('Return order %1 was not sent to Transmind. The goods were lost in transit, so no pickup is needed.', Rec."No.");
            end;
        }
    }

    trigger OnAfterGetCurrRecord()
    begin
        if not GuiAllowed() then
            exit;
        if NoticeSent then
            Notice.Recall();
        NoticeSent := Rec."Lost In Transit";
        if NoticeSent then begin
            Notice.Scope(NotificationScope::LocalScope);
            Notice.Message(Rec."TMS Message");
            Notice.Send();
        end;
    end;

    var
        Notice: Notification;
        NoticeSent: Boolean;
}
