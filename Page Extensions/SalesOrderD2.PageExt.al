pageextension 50134 "LIMS Sales Order" extends "Sales Order"
{
    layout
    {
        addlast(General)
        {
            field("Manufacturing Date"; Rec."Manufacturing Date") { ApplicationArea = All; }
            field("Expiry Type"; Rec."Expiry Type") { ApplicationArea = All; }
            field("Expiry Date"; Rec."Expiry Date") { ApplicationArea = All; }
            field("Sample Sent"; Rec."LIMS Sent") { ApplicationArea = All; }
        }
    }
    actions
    {
        addlast(processing)
        {
            action(SendToLIMS)
            {
                ApplicationArea = All;
                Caption = 'Send to LIMS';
                Image = SendTo;

                trigger OnAction()
                var
                    Lims: Codeunit "LIMS Integration";
                begin
                    CurrPage.SaveRecord();
                    Commit();
                    Lims.SendSample(Rec);
                    CurrPage.Update(false);
                end;
            }
            action(LIMSLog)
            {
                ApplicationArea = All;
                Caption = 'LIMS Log';
                Image = Log;
                RunObject = page "LIMS Send Log";
                RunPageLink = "Sales Order No." = field("No.");
            }
        }
        addlast(Category_Process)
        {
            actionref(SendToLIMS_Promoted; SendToLIMS) { }
            actionref(LIMSLog_Promoted; LIMSLog) { }
        }
    }
}