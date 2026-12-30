permissionset 50150 "TMS LOST POST"
{
    Assignable = true;
    Caption = 'Post lost returns';
    Permissions =
        table "TMS Lost Return Setup" = X,
        tabledata "TMS Lost Return Setup" = R,
        table "TMS Lost Return Log" = X,
        tabledata "TMS Lost Return Log" = Rim,
        page "TMS Lost Return Log" = X,
        codeunit "TMS Lost Return Job" = X,
        codeunit "TMS Lost Sales Post" = X,
        codeunit "TMS Lost Adjustment" = X,
        codeunit "Sales-Post" = X,
        codeunit "Item Jnl.-Post Line" = X,
        codeunit "Create Reserv. Entry" = X,
        tabledata "Reason Code" = R,
        tabledata "Sales Header" = RM,
        tabledata "Sales Line" = RM,
        tabledata "Reservation Entry" = RIMD,
        tabledata "Sales Shipment Line" = R,
        tabledata "Item Ledger Entry" = R,
        tabledata "Return Receipt Header" = R,
        tabledata "Return Receipt Line" = R,
        tabledata "Sales Cr.Memo Header" = R,
        tabledata Item = R,
        tabledata Location = R;
}

permissionset 50152 "TMS LOST SETUP"
{
    Assignable = true;
    Caption = 'Set up lost returns';
    Permissions =
        table "TMS Lost Return Setup" = X,
        tabledata "TMS Lost Return Setup" = RIM,
        page "TMS Lost Return Setup" = X,
        tabledata "Reason Code" = R;
}
