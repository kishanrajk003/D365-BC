codeunit 50108 "TMS Sales Order Post API"
{
    // Published as a web service, so Odoo can call these as OData unbound actions:
    //   POST .../ODataV4/TMSSalesOrder_PostShipment?company=CRONUS%20IN   body: {"orderNo":"SO-1001"}
    //   POST .../ODataV4/TMSSalesOrder_PostInvoice?company=CRONUS%20IN    body: {"orderNo":"SO-1001","podReference":"POD-8891"}
    // Register once: search "Web Services" > New > Object Type Codeunit, Object ID 50105,
    // Service Name TMSSalesOrder, tick Published.

    var
        OrderNotFoundErr: Label 'Sales order %1 was not found.';
        NoWhseShipmentErr: Label 'No warehouse shipment exists for sales order %1. Create it and register the pick first.';
        NothingToInvoiceErr: Label 'Sales order %1 has nothing to invoice. Post the shipment first.';

    // ---------------------------------------------------------------
    // Ship at dispatch
    // ---------------------------------------------------------------
    [ServiceEnabled]
    procedure PostShipment(orderNo: Text): Text
    var
        SalesHeader: Record "Sales Header";
    begin
        if not SalesHeader.Get(SalesHeader."Document Type"::Order, CopyStr(orderNo, 1, MaxStrLen(SalesHeader."No."))) then begin
            // Already shipped and invoiced earlier? Then the order no longer exists.
            if LastShipmentNo(orderNo) <> '' then
                exit(BuildResult('AlreadyProcessed', 'shipmentNo', LastShipmentNo(orderNo)));
            Error(OrderNotFoundErr, orderNo);
        end;

        SalesHeader.TestField(Status, SalesHeader.Status::Released);

        // Safe to call twice: a fully shipped order is not posted again
        SalesHeader.CalcFields("Completely Shipped");
        if SalesHeader."Completely Shipped" then
            exit(BuildResult('AlreadyProcessed', 'shipmentNo', LastShipmentNo(SalesHeader."No.")));

        if RequiresWarehouseShipment(SalesHeader) then
            PostWarehouseShipment(SalesHeader)
        else
            PostSalesShipment(SalesHeader);

        exit(BuildResult('Processed', 'shipmentNo', LastShipmentNo(SalesHeader."No.")));
    end;

    // ---------------------------------------------------------------
    // Invoice after delivery
    // ---------------------------------------------------------------
    [ServiceEnabled]
    procedure PostInvoice(orderNo: Text; podReference: Text): Text
    var
        SalesHeader: Record "Sales Header";
        SalesLine: Record "Sales Line";
        SalesPost: Codeunit "Sales-Post";
    begin
        if not SalesHeader.Get(SalesHeader."Document Type"::Order, CopyStr(orderNo, 1, MaxStrLen(SalesHeader."No."))) then begin
            // Fully invoiced earlier: BC deletes the order, so return the existing invoice
            if LastInvoiceNo(orderNo) <> '' then
                exit(BuildResult('AlreadyProcessed', 'invoiceNo', LastInvoiceNo(orderNo)));
            Error(OrderNotFoundErr, orderNo);
        end;

        SalesLine.SetRange("Document Type", SalesHeader."Document Type");
        SalesLine.SetRange("Document No.", SalesHeader."No.");
        SalesLine.SetFilter("Qty. Shipped Not Invoiced", '<>0');
        if SalesLine.IsEmpty() then
            Error(NothingToInvoiceErr, SalesHeader."No.");

        // POD reference is kept in "Your Reference" (35 characters). Use a dedicated field later if needed.
        if podReference <> '' then begin
            SalesHeader."Your Reference" := CopyStr(podReference, 1, MaxStrLen(SalesHeader."Your Reference"));
            SalesHeader.Modify();
        end;

        SalesHeader.Ship := false;
        SalesHeader.Invoice := true;
        SalesPost.Run(SalesHeader);

        exit(BuildResult('Processed', 'invoiceNo', LastInvoiceNo(orderNo)));
    end;

    // ---------------------------------------------------------------
    // Posting helpers
    // ---------------------------------------------------------------

    // Locations with "Require Shipment": stock leaves through the warehouse shipment
    local procedure PostWarehouseShipment(SalesHeader: Record "Sales Header")
    var
        WhseShptLine: Record "Warehouse Shipment Line";
        WhsePostShipment: Codeunit "Whse.-Post Shipment";
        ShipmentNo: Code[20];
    begin
        WhseShptLine.SetRange("Source Type", Database::"Sales Line");
        WhseShptLine.SetRange("Source Subtype", SalesHeader."Document Type".AsInteger());
        WhseShptLine.SetRange("Source No.", SalesHeader."No.");
        if not WhseShptLine.FindFirst() then
            Error(NoWhseShipmentErr, SalesHeader."No.");

        ShipmentNo := WhseShptLine."No.";
        WhseShptLine.Reset();
        WhseShptLine.SetRange("No.", ShipmentNo);

        WhsePostShipment.SetPostingSettings(false); // false = ship only, invoice later
        WhsePostShipment.Run(WhseShptLine);
    end;

    // Locations without warehouse handling: post the shipment from the order itself
    local procedure PostSalesShipment(var SalesHeader: Record "Sales Header")
    var
        SalesPost: Codeunit "Sales-Post";
    begin
        SalesHeader.Ship := true;
        SalesHeader.Invoice := false;
        SalesPost.Run(SalesHeader);
    end;

    local procedure RequiresWarehouseShipment(SalesHeader: Record "Sales Header"): Boolean
    var
        SalesLine: Record "Sales Line";
        Location: Record Location;
    begin
        SalesLine.SetRange("Document Type", SalesHeader."Document Type");
        SalesLine.SetRange("Document No.", SalesHeader."No.");
        SalesLine.SetRange(Type, SalesLine.Type::Item);
        SalesLine.SetFilter("Location Code", '<>%1', '');
        if SalesLine.FindSet() then
            repeat
                if Location.Get(SalesLine."Location Code") then
                    if Location."Require Shipment" then
                        exit(true);
            until SalesLine.Next() = 0;
        exit(false);
    end;

    // ---------------------------------------------------------------
    // Results
    // ---------------------------------------------------------------

    local procedure LastShipmentNo(OrderNo: Code[20]): Code[20]
    var
        SalesShipmentHeader: Record "Sales Shipment Header";
    begin
        SalesShipmentHeader.SetRange("Order No.", OrderNo);
        if SalesShipmentHeader.FindLast() then
            exit(SalesShipmentHeader."No.");
        exit('');
    end;

    local procedure LastInvoiceNo(OrderNo: Code[20]): Code[20]
    var
        SalesInvoiceHeader: Record "Sales Invoice Header";
    begin
        SalesInvoiceHeader.SetRange("Order No.", OrderNo);
        if SalesInvoiceHeader.FindLast() then
            exit(SalesInvoiceHeader."No.");
        exit('');
    end;

    local procedure BuildResult(Status: Text; FieldName: Text; FieldValue: Text): Text
    var
        Obj: JsonObject;
        ResultText: Text;
    begin
        Obj.Add('status', Status);
        Obj.Add(FieldName, FieldValue);
        Obj.WriteTo(ResultText);
        exit(ResultText);
    end;
}
