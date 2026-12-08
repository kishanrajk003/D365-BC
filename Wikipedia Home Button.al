pageextension 50149 "Wikipedia Home Button" extends "Business Manager Role Center"
{
    actions
    {
        addlast(Embedding)
        {
            action(OpenWikipedia)
            {
                ApplicationArea = All;
                Caption = 'Transmide';
                ToolTip = 'Opens Transmide inside Business Central.';
                Image = Navigate;
                RunObject = page "Wikipedia Viewer";
            }
        }
    }
}

page 50144 "Wikipedia Viewer"
{
    Caption = 'Transmide';
    PageType = Card;
    ApplicationArea = All;

    layout
    {
        area(content)
        {
            usercontrol(Wikipedia; WebPageViewer)
            {
                ApplicationArea = All;

                trigger ControlAddInReady(CallbackUrl: Text)
                begin
                    CurrPage.Wikipedia.Navigate('https://en.wikipedia.org');
                end;
            }
        }
    }
}

permissionsetextension 50110 "Wikipedia Viewer TMS Permission" extends "TMS WEBHOOK EXEC"
{
    Permissions = page "Wikipedia Viewer" = X;
}

permissionsetextension 50111 "Wikipedia Viewer Basic Permission" extends "D365 BASIC"
{
    Permissions = page "Wikipedia Viewer" = X;
}
