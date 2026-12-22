page 50142 "LIMS Attachment Log"
{
    Caption = 'LIMS Attachment Log';
    PageType = List;
    ApplicationArea = All;
    UsageCategory = Lists;
    SourceTable = "LIMS Attachment Log";
    SourceTableView = sorting("Entry No.") order(descending);
    Editable = false;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                field("Received At"; Rec."Received At") { ToolTip = 'When the file arrived.'; }
                field("LIMS Report ID"; Rec."LIMS Report ID") { ToolTip = 'Report ID from LIMS.'; }
                field("Sales Order No."; Rec."Sales Order No.") { ToolTip = 'Target sales order.'; }
                field("File Name"; Rec."File Name") { ToolTip = 'File name.'; }
                field("File Size"; Rec."File Size") { ToolTip = 'Size in bytes.'; }
                field(Status; Rec.Status) { ToolTip = 'Success or failed.'; }
                field("Result Text"; Rec."Result Text") { ToolTip = 'Result or error message.'; }
            }
        }
    }
}