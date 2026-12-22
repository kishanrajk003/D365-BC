page 50103 "Invoice API Setup"
{
    PageType = Card;
    SourceTable = "Invoice API Setup";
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
                field("Tenant ID"; Rec."Tenant ID") { ApplicationArea = All; }
                field("Environment Name"; Rec."Environment Name") { ApplicationArea = All; }
                field("Company ID"; Rec."Company ID") { ApplicationArea = All; }
                field("Client ID"; Rec."Client ID") { ApplicationArea = All; }
                field(Secret; SecretValue)
                {
                    ApplicationArea = All;
                    Caption = 'Client Secret';
                    ExtendedDatatype = Masked;

                    trigger OnValidate()
                    begin
                        IsolatedStorage.Set('D2Secret', SecretValue, DataScope::Module);
                    end;
                }
            }
        }
    }
    actions
    {
        area(Processing)
        {
            action(ShowCompanies)
            {
                ApplicationArea = All;
                Caption = 'Show D2 Companies';

                trigger OnAction()
                var
                    D2: Codeunit "D2 Integration";
                begin
                    CurrPage.SaveRecord();
                    D2.ShowCompanies();
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        if not Rec.Get() then begin
            Rec.Init();
            Rec.Insert();
        end;

        Rec."Tenant ID" := 'be8e1ebd-14f4-4d64-984b-a0c616ddcea4';
        Rec."Environment Name" := 'Sandbox';
        Rec."Company ID" := '5e1bd5c8-36d7-f111-925e-70a8a551cc01';
        Rec."Client ID" := '463dbc84-99df-441d-ba03-eefd53f283c9';
        Rec.Modify();

        if IsolatedStorage.Contains('D2Secret', DataScope::Module) then
            SecretValue := '********';
    end;

    var
        SecretValue: Text;
}