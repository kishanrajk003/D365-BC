permissionset 50134 "LIMS SAMPLE"
{
    Assignable = true;
    Permissions =
        table "LIMS API Setup" = X,
        tabledata "LIMS API Setup" = RIMD,
        page "LIMS API Setup" = X,
        codeunit "LIMS Integration" = X,
        table "LIMS Send Log" = X,
        tabledata "LIMS Send Log" = RI,
        page "LIMS Send Log" = X;
}