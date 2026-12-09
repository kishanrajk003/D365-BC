pageextension 50114 "Item Card Category Name Ext" extends "Item Card"
{
    layout
    {
        addafter("Item Category Code")
        {
            field("Item Category Name"; Rec."Item Category Name")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the description of the selected item category.';
            }
        }

        modify("Item Category Code")
        {
            trigger OnAfterValidate()
            begin
                CurrPage.Update(false);
            end;
        }
    }
}