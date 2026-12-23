permissionset 50147 "SO Attach"
{
    Assignable = true;
    Permissions =
        codeunit "Sales Order Attach" = X,
        tabledata "Sales Header" = R,
        tabledata "Document Attachment" = RIMD;
}