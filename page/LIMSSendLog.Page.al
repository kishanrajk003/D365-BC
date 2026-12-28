page 50151 "LIMS Send Log"
{
    PageType = List;
    SourceTable = "LIMS Send Log";
    SourceTableView = sorting("Entry No.") order(descending);
    UsageCategory = Lists;
    ApplicationArea = All;
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field("Sales Order No."; Rec."Sales Order No.") { ApplicationArea = All; }
                field("Sent At"; Rec."Sent At") { ApplicationArea = All; }
                field("Sent By"; Rec."Sent By") { ApplicationArea = All; }
                field(Status; Rec.Status) { ApplicationArea = All; }
                field(Message; Rec.Message) { ApplicationArea = All; }
                field("HTTP Status Code"; Rec."HTTP Status Code") { ApplicationArea = All; }
                field(Response; Rec.Response) { ApplicationArea = All; }
            }
        }
    }
}