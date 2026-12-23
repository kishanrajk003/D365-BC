page 50103 "LIMS API Setup"
{
    PageType = Card;
    SourceTable = "LIMS API Setup";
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
                field("API URL"; Rec."API URL") { ApplicationArea = All; }
                field(ApiKey; ApiKeyValue)
                {
                    ApplicationArea = All;
                    Caption = 'API Key';
                    ExtendedDatatype = Masked;

                    trigger OnValidate()
                    begin
                        IsolatedStorage.Set('LimsApiKey', ApiKeyValue, DataScope::Module);
                    end;
                }
            }
        }
    }

    trigger OnOpenPage()
    begin
        if not Rec.Get() then begin
            Rec.Init();
            Rec.Insert();
        end;
        if IsolatedStorage.Contains('LimsApiKey', DataScope::Module) then
            ApiKeyValue := '********';
    end;

    var
        ApiKeyValue: Text;
}