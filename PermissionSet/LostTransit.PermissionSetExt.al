permissionsetextension 50122 "TMS Lost Transit Access" extends "TMS WEBHOOK EXEC"
{
    Permissions =
        codeunit "TMS Lost Return API" = X,
        codeunit "Create Reserv. Entry" = X,
        tabledata "Sales Header" = RIM,
        tabledata "Sales Line" = RIM,
        tabledata "Reservation Entry" = RIM,
        tabledata "Return Receipt Header" = R,
        tabledata "Return Reason" = R,
        tabledata "Sales Shipment Header" = R,
        tabledata "Sales Shipment Line" = R,
        tabledata "Item Ledger Entry" = R,
        tabledata "No. Series" = R,
        tabledata "No. Series Line" = Rm,
        tabledata "Sales & Receivables Setup" = R,
        tabledata Customer = R,
        tabledata Item = R,
        tabledata "Item Unit of Measure" = R,
        tabledata "Item Tracking Code" = R,
        tabledata Location = R;
}
