page 50124 "TMS Lost Return Setup"
{
    PageType = Card;
    SourceTable = "TMS Lost Return Setup";
    UsageCategory = Administration;
    ApplicationArea = All;
    InsertAllowed = false;
    DeleteAllowed = false;
    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Hold Hours"; Rec."Hold Hours")
                {
                    ApplicationArea = All;
                    ToolTip = 'Hours from order creation before automatic posting. Zero posts on the next job run.';
                }
                field("Adjustment Reason Code"; Rec."Adjustment Reason Code") { ApplicationArea = All; }
            }
        }
    }
    trigger OnOpenPage()
    begin
        if not Rec.Get('') then begin
            Rec.Init();
            Rec.Insert();
        end;
    end;
}
