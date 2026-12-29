codeunit 50161 "Damaged Return API"
{
    procedure ProcessDamaged(invoiceNo: Code[20]; serialNo: Text; backOrder: Boolean): Text
    var
        Invoice: Record "Sales Invoice Header";
        ShptLine: Record "Sales Shipment Line";
        Header: Record "Sales Header";
        NewOrder: Record "Sales Header";
        DamagedMgt: Codeunit "Damaged Return Mgt";
        SalesPost: Codeunit "Sales-Post";
        OneSerial: Text;
        LineNo: Integer;
    begin
        Invoice.Get(invoiceNo);

        // one return order, one line for each serial number
        foreach OneSerial in serialNo.Split(',') do begin
            OneSerial := OneSerial.Trim();
            if OneSerial <> '' then begin
                FindShipmentLine(invoiceNo, CopyStr(OneSerial, 1, 50), ShptLine);
                if LineNo = 0 then
                    DamagedMgt.CreateReturnHeader(ShptLine, Header);
                LineNo += 10000;
                DamagedMgt.AddSerialLine(Header, ShptLine, CopyStr(OneSerial, 1, 50), LineNo);
            end;
        end;
        if LineNo = 0 then
            Error('Enter at least one serial number.');

        Header.Get(Header."Document Type", Header."No.");
        Invoice.CalcFields("Remaining Amount");
        if Invoice."Remaining Amount" > 0 then begin
            Header."Applies-to Doc. Type" := Header."Applies-to Doc. Type"::Invoice;
            Header.Validate("Applies-to Doc. No.", invoiceNo);
        end;
        Header."Create Replacement" := backOrder;
        Header.Modify(true);

        // post once: one return receipt and one credit memo
        Header.Receive := true;
        Header.Invoice := true;
        SalesPost.SetSuppressCommit(true);
        SalesPost.Run(Header);

        if not backOrder then
            exit(StrSubstNo('Return order %1, credit memo %2, no new sales order',
                Header."No.", Header."Last Posting No."));

        NewOrder.SetRange("Document Type", NewOrder."Document Type"::Order);
        NewOrder.SetRange("Your Reference", Header."Last Return Receipt No.");
        NewOrder.FindFirst();
        exit(StrSubstNo('Return order %1, credit memo %2, new sales order %3',
            Header."No.", Header."Last Posting No.", NewOrder."No."));
    end;

    local procedure FindShipmentLine(InvoiceNo: Code[20]; SerialNo: Code[50]; var ShptLine: Record "Sales Shipment Line")
    var
        ItemEntry: Record "Item Ledger Entry";
        ValueEntry: Record "Value Entry";
        Found: Boolean;
    begin
        ItemEntry.SetRange("Document Type", ItemEntry."Document Type"::"Sales Shipment");
        ItemEntry.SetRange("Serial No.", SerialNo);
        ValueEntry.SetRange("Document Type", ValueEntry."Document Type"::"Sales Invoice");
        ValueEntry.SetRange("Document No.", InvoiceNo);
        if ItemEntry.FindSet() then
            repeat
                ValueEntry.SetRange("Item Ledger Entry No.", ItemEntry."Entry No.");
                Found := not ValueEntry.IsEmpty();
            until Found or (ItemEntry.Next() = 0);
        if not Found then
            Error('Serial number %1 is not on posted sales invoice %2.', SerialNo, InvoiceNo);

        ShptLine.Get(ItemEntry."Document No.", ItemEntry."Document Line No.");
    end;
}