tableextension 50113 "Item Category Name Ext" extends Item
{
    fields
    {
        field(50244; "Item Category Name"; Text[100])
        {
            Caption = 'Item Category Name';
            FieldClass = FlowField;
            CalcFormula = lookup("Item Category".Description where(Code = field("Item Category Code")));
            Editable = false;
        }
    }
}