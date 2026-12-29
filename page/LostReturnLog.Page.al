page 50126 "TMS Lost Return Log"
{
    PageType = List;
    SourceTable = "TMS Lost Return Log";
    UsageCategory = Lists;
    ApplicationArea = All;
    Editable = false;
    layout
    {
        area(Content)
        {
            repeater(Orders)
            {
                field("TMS Reference No."; Rec."TMS Reference No.") { ApplicationArea = All; }
                field("Return Order No."; Rec."Return Order No.") { ApplicationArea = All; }
                field("Receipt No."; Rec."Receipt No.") { ApplicationArea = All; }
                field("Credit Memo No."; Rec."Credit Memo No.") { ApplicationArea = All; }
                field(Adjusted; Rec.Adjusted) { ApplicationArea = All; }
                field("Last Error"; Rec."Last Error") { ApplicationArea = All; }
                field("Adjustment Reason Code"; Rec."Adjustment Reason Code") { ApplicationArea = All; }
                field("Adjusted At"; Rec."Adjusted At") { ApplicationArea = All; }
            }
        }
    }
}
