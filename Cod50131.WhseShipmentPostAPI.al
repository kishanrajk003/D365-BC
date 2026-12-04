codeunit 50131 "Whse Shipment Post API"
{
    // Publish this codeunit on the Web Services page (Object Type = Codeunit,
    // Service Name = WhseShipmentPost, Published = on).
    // Body fields: shipmentId (GUID id or shipment number) and postInvoice (true/false).
    procedure PostShipment(shipmentId: Text; postInvoice: Boolean): Text
    var
        WhseShptHeader: Record "Warehouse Shipment Header";
        WhseShptLine: Record "Warehouse Shipment Line";
        WhsePostShipment: Codeunit "Whse.-Post Shipment";
        ShipmentGuid: Guid;
        ShipmentNo: Code[20];
    begin
        // shipmentId can be the GUID "id" or the shipment number (e.g. SH000026)
        if Evaluate(ShipmentGuid, '{' + DelChr(shipmentId, '=', '{} ') + '}') then begin
            if not WhseShptHeader.GetBySystemId(ShipmentGuid) then
                Error('Warehouse shipment with id %1 was not found.', shipmentId);
        end else
            if not WhseShptHeader.Get(CopyStr(shipmentId, 1, MaxStrLen(WhseShptHeader."No."))) then
                Error('Warehouse shipment %1 was not found.', shipmentId);

        ShipmentNo := WhseShptHeader."No.";

        WhseShptLine.SetRange("No.", ShipmentNo);
        if not WhseShptLine.FindFirst() then
            Error('Warehouse shipment %1 has no lines.', ShipmentNo);

        WhsePostShipment.SetPostingSettings(postInvoice); // false = Ship, true = Ship and Invoice
        WhsePostShipment.SetPrint(false);
        WhsePostShipment.Run(WhseShptLine);

        if postInvoice then
            exit(StrSubstNo('Warehouse shipment %1 shipped and invoiced.', ShipmentNo));
        exit(StrSubstNo('Warehouse shipment %1 shipped.', ShipmentNo));
    end;
}