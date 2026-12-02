codeunit 50107 "Whse Shipment Pick API"
{
    [ServiceEnabled]
    procedure PickShipment(shipmentNo: Code[20]): Text
    var
        WhseShptHeader: Record "Warehouse Shipment Header";
        WhseShptLine: Record "Warehouse Shipment Line";
        WhseActivityLine: Record "Warehouse Activity Line";
        CreatePickReport: Report "Whse.-Shipment - Create Pick";
    begin
        if not WhseShptHeader.Get(shipmentNo) then
            Error('Warehouse shipment %1 not found.', shipmentNo);

        if WhseShptHeader.Status <> WhseShptHeader.Status::Released then
            Error('Warehouse shipment %1 must be released.', shipmentNo);

        WhseShptLine.SetRange("No.", shipmentNo);
        if WhseShptLine.IsEmpty() then
            Error('Warehouse shipment %1 has no lines.', shipmentNo);

        CreatePickReport.SetWhseShipmentLine(WhseShptLine, WhseShptHeader);
        CreatePickReport.SetHideValidationDialog(true);
        CreatePickReport.UseRequestPage(false);
        CreatePickReport.RunModal();

        WhseActivityLine.SetRange("Activity Type", WhseActivityLine."Activity Type"::Pick);
        WhseActivityLine.SetRange("Whse. Document Type", WhseActivityLine."Whse. Document Type"::Shipment);
        WhseActivityLine.SetRange("Whse. Document No.", shipmentNo);
        if WhseActivityLine.FindFirst() then
            exit('Pick created: ' + WhseActivityLine."No.");

        Error('No pick was created for shipment %1.', shipmentNo);
    end;
}