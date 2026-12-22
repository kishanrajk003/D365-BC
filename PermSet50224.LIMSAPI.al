permissionset 50148 "LIMS API"
{
    Assignable = true;
    Caption = 'LIMS Attachment API';

    Permissions =
        codeunit "LIMS Attachment API" = X,
        codeunit "LIMS Attach Worker" = X,
        tabledata "LIMS Attachment Log" = RIMD,
        tabledata "Document Attachment" = RIMD,
        tabledata "Tenant Media" = RIMD,
        tabledata "Sales Header" = R,
        tabledata "Sales Invoice Header" = R;
}