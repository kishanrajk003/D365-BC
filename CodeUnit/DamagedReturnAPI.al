codeunit 50161 "Damaged Return API"
{
    procedure ProcessDamaged(invoiceNo: Code[20]; serialNo: Code[50]): Text
    var
        Invoice: Record "Sales Invoice Header";
        ItemEntry: Record "Item Ledger Entry";
        ValueEntry: Record "Value Entry";
        ShptLine: Record "Sales Shipment Line";
        Header: Record "Sales Header";
        Line: Record "Sales Line";
        NewOrder: Record "Sales Header";
        DamagedMgt: Codeunit "Damaged Return Mgt";
        SalesPost: Codeunit "Sales-Post";
        ReturnNo: Code[20];
        Found: Boolean;
    begin
        Invoice.Get(invoiceNo);

        // find the shipment of this serial number billed on this invoice
        ItemEntry.SetRange("Document Type", ItemEntry."Document Type"::"Sales Shipment");
        ItemEntry.SetRange("Serial No.", serialNo);
        ValueEntry.SetRange("Document Type", ValueEntry."Document Type"::"Sales Invoice");
        ValueEntry.SetRange("Document No.", invoiceNo);
        if ItemEntry.FindSet() then
            repeat
                ValueEntry.SetRange("Item Ledger Entry No.", ItemEntry."Entry No.");
                Found := not ValueEntry.IsEmpty();
            until Found or (ItemEntry.Next() = 0);
        if (serialNo = '') or (not Found) then
            Error('Serial number %1 is not on posted sales invoice %2.', serialNo, invoiceNo);

        // 1. create the sales return order
        ShptLine.Get(ItemEntry."Document No.", ItemEntry."Document Line No.");
        ReturnNo := DamagedMgt.CreateReturnOrder(ShptLine, serialNo);

        Header.Get(Header."Document Type"::"Return Order", ReturnNo);
        Invoice.CalcFields("Remaining Amount");
        if Invoice."Remaining Amount" > 0 then begin
            Header."Applies-to Doc. Type" := Header."Applies-to Doc. Type"::Invoice;
            Header.Validate("Applies-to Doc. No.", invoiceNo);
            Header.Modify(true);
        end;

        Line.Get(Header."Document Type", Header."No.", 10000);
        Line.Validate("Return Qty. to Receive", 1);
        Line.Modify(true);

        // 2. receive and invoice: posted return receipt + posted credit memo
        // 3 and 4 (scrap, new sales order) run from codeunit 50160 during posting
        Header.Receive := true;
        Header.Invoice := true;
        SalesPost.SetSuppressCommit(true); // a failure rolls back everything
        SalesPost.Run(Header);

        NewOrder.SetRange("Document Type", NewOrder."Document Type"::Order);
        NewOrder.SetRange("Your Reference", Header."Last Return Receipt No.");
        NewOrder.FindFirst();
        exit(StrSubstNo('Return order %1, credit memo %2, new sales order %3',
            ReturnNo, Header."Last Posting No.", NewOrder."No."));
    end;
}