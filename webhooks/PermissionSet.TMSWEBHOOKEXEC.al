permissionset 50104 "TMS WEBHOOK EXEC"
{
    Assignable = true;
    Caption = 'TMS Webhook Execute';

    Permissions =
        codeunit "TMS Item Webhook" = X,
        codeunit "TMS Customer Webhook" = X,
        codeunit "TMS Sales Order Webhook" = X,
        codeunit "TMS Location Webhook" = X,
        codeunit "TMS Return Order Webhook" = X,
        codeunit "TMS Whse Shipment Webhook" = X;

}
