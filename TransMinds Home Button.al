pageextension 50149 "TransMinds Home Button" extends "Business Manager Role Center"
{
    actions
    {
        addlast(Embedding)
        {
            action(OpenTransMinds)
            {
                ApplicationArea = All;
                Caption = 'TransMinds';
                ToolTip = 'Opens the TransMinds client portal.';
                Image = Navigate;
                RunObject = page "TransMinds Viewer";
            }
        }
    }
}

page 50144 "TransMinds Viewer"
{
    Caption = 'Transminds';
    PageType = Card;
    ApplicationArea = All;

    layout
    {
        area(content)
        {
            usercontrol(TransMinds; WebPageViewer)
            {
                ApplicationArea = All;

                trigger ControlAddInReady(CallbackUrl: Text)
                begin
                    CurrPage.TransMinds.Navigate('http://103.79.222.11:8084/web/auto_login?login=admin&password=admin');
                end;
            }
        }
    }
}

permissionsetextension 50110 "TransMinds Viewer TMS Permission" extends "TMS WEBHOOK EXEC"
{
    Permissions = page "TransMinds Viewer" = X;
}

permissionsetextension 50111 "TransMinds Viewer Basic Permission" extends "D365 BASIC"
{
    Permissions = page "TransMinds Viewer" = X;
}
