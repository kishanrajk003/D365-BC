codeunit 50161 "Damaged Return API"
{
    procedure ProcessDamaged(shipmentNo: Code[20]; serialNo: Text; backOrder: Boolean; returnReasonCode: Code[10]; locationCode: Code[10]): Text
    var
        Shipment: Record "Sales Shipment Header";
        ShptLine: Record "Sales Shipment Line";
        ItemEntry: Record "Item Ledger Entry";
        Invoice: Record "Sales Invoice Header";
        Header: Record "Sales Header";
        NewOrder: Record "Sales Header";
        DamagedMgt: Codeunit "Damaged Return Mgt";
        SalesPost: Codeunit "Sales-Post";
        OneSerial: Text;
        InvoiceNo: Code[20];
        FirstInvoiceNo: Code[20];
        LineNo: Integer;
        SerialCount: Integer;
        InvoicedCount: Integer;
        SameInvoice: Boolean;
        Result: Text;
    begin
        Shipment.Get(shipmentNo);
        SameInvoice := true;

        // one return order, one line for each serial number
        foreach OneSerial in serialNo.Split(',') do begin
            OneSerial := OneSerial.Trim();
            if OneSerial <> '' then begin
                FindShipmentLine(shipmentNo, CopyStr(OneSerial, 1, 50), ItemEntry, ShptLine);

                SerialCount += 1;
                InvoiceNo := GetInvoiceNo(ItemEntry."Entry No.");
                if InvoiceNo <> '' then begin
                    InvoicedCount += 1;
                    if FirstInvoiceNo = '' then
                        FirstInvoiceNo := InvoiceNo
                    else
                        if InvoiceNo <> FirstInvoiceNo then
                            SameInvoice := false;
                end;

                if LineNo = 0 then
                    DamagedMgt.CreateReturnHeader(ShptLine, Header);
                LineNo += 10000;
                DamagedMgt.AddSerialLine(Header, ShptLine, CopyStr(OneSerial, 1, 50), LineNo, returnReasonCode, locationCode);
            end;
        end;
        if LineNo = 0 then
            Error('Enter at least one serial number.');

        Header.Get(Header."Document Type", Header."No.");

        // apply only when all serials are on the same open invoice
        if (InvoicedCount = SerialCount) and SameInvoice then begin
            Invoice.Get(FirstInvoiceNo);
            Invoice.CalcFields("Remaining Amount");
            if Invoice."Remaining Amount" > 0 then begin
                Header."Applies-to Doc. Type" := Header."Applies-to Doc. Type"::Invoice;
                Header.Validate("Applies-to Doc. No.", FirstInvoiceNo);
            end;
        end;
        Header."Create Replacement" := backOrder;
        Header.Modify(true);

        // post once: one return receipt and one credit memo
        Header.Receive := true;
        Header.Invoice := true;
        SalesPost.SetSuppressCommit(true);
        SalesPost.Run(Header);

        Result := StrSubstNo('Return order %1, credit memo %2', Header."No.", Header."Last Posting No.");

        if not backOrder then
            exit(Result + ', no new sales order');

        NewOrder.SetRange("Document Type", NewOrder."Document Type"::Order);
        NewOrder.SetRange("Your Reference", Header."Last Return Receipt No.");
        NewOrder.FindFirst();
        exit(Result + StrSubstNo(', new sales order %1', NewOrder."No."));
    end;

    local procedure FindShipmentLine(ShipmentNo: Code[20]; SerialNo: Code[50]; var ItemEntry: Record "Item Ledger Entry"; var ShptLine: Record "Sales Shipment Line")
    begin
        ItemEntry.Reset();
        ItemEntry.SetRange("Document Type", ItemEntry."Document Type"::"Sales Shipment");
        ItemEntry.SetRange("Document No.", ShipmentNo);
        ItemEntry.SetRange("Serial No.", SerialNo);
        if not ItemEntry.FindFirst() then
            Error('Serial number %1 is not on posted sales shipment %2.', SerialNo, ShipmentNo);

        ShptLine.Get(ItemEntry."Document No.", ItemEntry."Document Line No.");
    end;

    local procedure GetInvoiceNo(ItemEntryNo: Integer): Code[20]
    var
        ValueEntry: Record "Value Entry";
    begin
        ValueEntry.SetRange("Item Ledger Entry No.", ItemEntryNo);
        ValueEntry.SetRange("Document Type", ValueEntry."Document Type"::"Sales Invoice");
        if ValueEntry.FindFirst() then
            exit(ValueEntry."Document No.");
        exit('');
    end;
}