codeunit 50109 "TMS Whse Shipment Update"
{
    // Updates custom header fields on a Warehouse Shipment. The shipment no. is sent in the body, not in the URL.
    //
    //   POST https://api.businesscentral.dynamics.com/v2.0/{tenantId}/{environment}/ODataV4/TMSWhseShipment_UpdateShipment?company=CRONUS%20IN
    //   Body: { "shipmentNo": "WSHIP-00012", "tripId": "TRIP-0045", "driverCode": "DRIVER01", "vehicleNo": "KL-01-AB-1234" }
    //
    // Register once: search "Web Services" > New > Object Type Codeunit, Object ID 50107,
    // Service Name TMSWhseShipment, tick Published.
    //
    // A field that is not sent (or sent empty) is left unchanged.
    // Call this BEFORE the shipment is posted: BC deletes a warehouse shipment once it is fully posted.

    var
        MissingShipmentNoErr: Label 'shipmentNo is required.';
        NotFoundErr: Label 'Warehouse shipment %1 was not found. It may already be posted.';

    [ServiceEnabled]
    procedure UpdateShipment(shipmentNo: Text; tripId: Text; driverCode: Text; vehicleNo: Text; batchId: Text): Text
    var
        WhseShptHeader: Record "Warehouse Shipment Header";
    begin
        if shipmentNo = '' then
            Error(MissingShipmentNoErr);

        if not WhseShptHeader.Get(CopyStr(shipmentNo, 1, MaxStrLen(WhseShptHeader."No."))) then
            Error(NotFoundErr, shipmentNo);

        // ------------------------------------------------------------------
        // CHANGE THESE: one line per custom field.
        //   left side  = your field name on Warehouse Shipment Header
        //   right side = the parameter above (what Odoo sends)
        // ------------------------------------------------------------------
        if tripId <> '' then
            WhseShptHeader.Validate("Trip ID", CopyStr(tripId, 1, MaxStrLen(WhseShptHeader."Trip ID")));
        if driverCode <> '' then
            WhseShptHeader.Validate("Driver", CopyStr(driverCode, 1, MaxStrLen(WhseShptHeader."Driver")));
        if vehicleNo <> '' then
            WhseShptHeader.Validate("Vehicle", CopyStr(vehicleNo, 1, MaxStrLen(WhseShptHeader."Vehicle")));
        if batchId <> '' then
            WhseShptHeader.Validate("Batch ID", CopyStr(batchId, 1, MaxStrLen(WhseShptHeader."Batch ID")));

        WhseShptHeader.Modify(true);

        exit(BuildResult(WhseShptHeader."No."));
    end;

    local procedure BuildResult(ShipmentNo: Code[20]): Text
    var
        Obj: JsonObject;
        ResultText: Text;
    begin
        Obj.Add('status', 'Updated');
        Obj.Add('shipmentNo', ShipmentNo);
        Obj.WriteTo(ResultText);
        exit(ResultText);
    end;
}
