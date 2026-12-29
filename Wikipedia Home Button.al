// pageextension 50149 "Wikipedia Home Button" extends "Business Manager Role Center"
// {
//     actions
//     {
//         addlast(Embedding)
//         {
//             action(OpenTransmide)
//             {
//                 ApplicationArea = All;
//                 Caption = 'TransMinds';
//                 ToolTip = 'Opens Transmide in a new browser tab.';
//                 Image = Navigate;
//                 RunObject = codeunit "Open Transmide";
//             }
//         }
//     }
// }

// codeunit 50145 "Open Transmide"
// {
//     trigger OnRun()
//     begin
//         Hyperlink('http://103.79.222.11:8084/odoo');
//     end;
// }

// page 50144 "Wikipedia Viewer"
// {
//     Caption = 'Transmide';
//     PageType = Card;
//     ApplicationArea = All;

//     layout
//     {
//         area(content)
//         {
//             usercontrol(Wikipedia; WebPageViewer)
//             {
//                 ApplicationArea = All;

//                 trigger ControlAddInReady(CallbackUrl: Text)
//                 begin
//                     CurrPage.Wikipedia.Navigate('http://103.79.222.11:8084/odoo');
//                 end;
//             }
//         }
//     }
// }

// permissionsetextension 50110 "Wikipedia Viewer TMS Permission" extends "TMS WEBHOOK EXEC"
// {
//     Permissions = page "Wikipedia Viewer" = X,
//                   codeunit "Open Transmide" = X;
// }

// permissionsetextension 50111 "Wikipedia Viewer Basic Permission" extends "D365 BASIC"
// {
//     Permissions = page "Wikipedia Viewer" = X,
//                   codeunit "Open Transmide" = X;
// }