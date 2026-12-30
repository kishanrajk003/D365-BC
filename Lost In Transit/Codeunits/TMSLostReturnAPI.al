codeunit 50119 "TMS Lost Return API"
{
    Permissions = tabledata "TMS Lost Return Log" = I;

    [ServiceEnabled]
    [CommitBehavior(CommitBehavior::Error)]
    procedure CreateLostReturn(payload: Text): Text
    var
        Header: Record "Sales Header";
        Reason: Record "Return Reason";
        Log: Record "TMS Lost Return Log";
        AdjustmentReason: Record "Reason Code";
        SalesWorker: Codeunit "TMS Lost Sales Post";
        Adjustment: Codeunit "TMS Lost Adjustment";
        InvoiceNo: Code[20];
        Request: JsonObject;
        Lines: JsonArray;
        Token: JsonToken;
        Reference: Code[50];
        OrderNo: Code[20];
        ExistingResponse: Text;
        Total: Decimal;
        Plan: Record "Sales Line" temporary;
        ReasonCode: Code[10];
        LocationCode: Code[10];
        ApplyInvoice: Boolean;
    begin
        Request.ReadFrom(payload);
        Reference := Request.GetText('reference');
        if Reference = '' then
            Error('A TMS reference is required.');
        ExistingResponse := FindReturn(Reference);
        if ExistingResponse <> '' then
            exit(ExistingResponse);

        // Use the same lock even when callers choose different return reasons.
        AdjustmentReason.LockTable();
        AdjustmentReason.Get('LIT');
        ExistingResponse := FindReturn(Reference);
        if ExistingResponse <> '' then
            exit(ExistingResponse);

        ReasonCode := Request.GetText('returnReasonCode', true);
        if ReasonCode = '' then
            ReasonCode := 'LIT-SCRAP';
        if ReasonCode = 'DAMAGED' then
            Error('DAMAGED is reserved for the damaged return process.');
        Reason.Get(ReasonCode);
        LocationCode := Request.GetText('locationCode', true);
        if LocationCode = '' then
            LocationCode := Reason."Default Location Code";

        OrderNo := Request.GetText('salesOrderNo');
        Lines := Request.GetArray('lines');
        if (OrderNo = '') or (Lines.Count() = 0) then
            Error('Provide a sales order number and at least one line.');
        foreach Token in Lines do
            Total += PlanShipmentLines(Plan, LocationCode, OrderNo, Token.AsObject());

        InvoiceNo := ResolveInvoice(Plan);
        CreateReturnLines(Plan, Header, Reason);

        Header.Get(Header."Document Type", Header."No.");
        Header."Lost In Transit" := true;
        Header."TMS Reference No." := Reference;
        Header."TMS Message" := StrSubstNo('Lost during delivery. Sales order %1, lost qty %2.', OrderNo, Total);
        // A default balancing account would post a payment alongside the credit memo.
        Header."Bal. Account No." := '';
        ApplyInvoice := ApplyOpenInvoice(Header, InvoiceNo);
        Header.Modify(true);

        Log."TMS Reference No." := Reference;
        Log."Return Order No." := Header."No.";
        Log."Sales Order No." := OrderNo;
        Log."Sales Invoice No." := InvoiceNo;
        Log."Return Reason Code" := ReasonCode;
        Log.Insert();
        if not ApplyInvoice then
            BindSubscription(SalesWorker);
        SalesWorker.PostSales(Log);
        if not ApplyInvoice then
            UnbindSubscription(SalesWorker);

        VerifyCredit(Log, ApplyInvoice);
        Adjustment.Adjust(Log, AdjustmentReason.Code);
        Log.TestField("Adjustment Reason Code", 'LIT');
        Log.TestField(Adjusted);
        exit(PostedResponse(Log));
    end;

    local procedure ApplyOpenInvoice(var Header: Record "Sales Header"; var InvoiceNo: Code[20]): Boolean
    var
        Invoice: Record "Sales Invoice Header";
    begin
        if InvoiceNo = '' then
            exit(false);
        if not Invoice.Get(InvoiceNo) then begin
            Clear(InvoiceNo);
            exit(false);
        end;
        Invoice.CalcFields("Remaining Amount");
        if Invoice."Remaining Amount" <= 0 then
            exit(false);

        Invoice.TestField("Bill-to Customer No.", Header."Bill-to Customer No.");
        Header."Applies-to Doc. Type" := Header."Applies-to Doc. Type"::Invoice;
        Header.Validate("Applies-to Doc. No.", InvoiceNo);
        exit(true);
    end;

    local procedure VerifyCredit(Log: Record "TMS Lost Return Log"; ApplyInvoice: Boolean)
    var
        Credit: Record "Sales Cr.Memo Header";
        Invoice: Record "Sales Invoice Header";
    begin
        Credit.Get(Log."Credit Memo No.");
        Credit.CalcFields("Remaining Amount");
        if not ApplyInvoice then begin
            Credit.TestField("Applies-to Doc. No.", '');
            Credit.CalcFields("Amount Including VAT");
            if Abs(Credit."Remaining Amount") <> Abs(Credit."Amount Including VAT") then
                Error('Credit memo %1 must remain unapplied.', Credit."No.");
            exit;
        end;

        Credit.TestField("Applies-to Doc. Type", Credit."Applies-to Doc. Type"::Invoice);
        Credit.TestField("Applies-to Doc. No.", Log."Sales Invoice No.");
        // A partially paid invoice can leave a residual credit.
        if Credit."Remaining Amount" <> 0 then begin
            Invoice.Get(Log."Sales Invoice No.");
            Invoice.CalcFields("Remaining Amount");
            if Invoice."Remaining Amount" > 0 then
                Error('Credit memo %1 could not be applied to invoice %2.', Credit."No.", Invoice."No.");
        end;
    end;

    local procedure ResolveInvoice(var Plan: Record "Sales Line" temporary) InvoiceNo: Code[20]
    var
        ValueEntry: Record "Value Entry";
    begin
        // Only target an invoice shared by every shipment entry in this return.
        ValueEntry.SetRange("Document Type", ValueEntry."Document Type"::"Sales Invoice");
        ValueEntry.SetFilter("Invoiced Quantity", '<0');
        Plan.FindSet();
        repeat
            ValueEntry.SetRange("Item Ledger Entry No.", Plan."Line No.");
            if not ValueEntry.FindSet() then
                exit('');
            repeat
                if (InvoiceNo <> '') and (InvoiceNo <> ValueEntry."Document No.") then
                    exit('');
                InvoiceNo := ValueEntry."Document No.";
            until ValueEntry.Next() = 0;
        until Plan.Next() = 0;
    end;

    local procedure FindReturn(Reference: Code[50]): Text
    var
        Header: Record "Sales Header";
        Receipt: Record "Return Receipt Header";
        Log: Record "TMS Lost Return Log";
    begin
        Log.ReadIsolation := IsolationLevel::ReadCommitted;
        if Log.Get(Reference) then
            exit(PostedResponse(Log));
        Header.ReadIsolation := IsolationLevel::ReadCommitted;
        Header.SetRange("Document Type", Header."Document Type"::"Return Order");
        Header.SetRange("TMS Reference No.", Reference);
        if Header.FindFirst() then
            Error('Reference %1 already has return order %2 without a posting log.', Reference, Header."No.");
        Receipt.ReadIsolation := IsolationLevel::ReadCommitted;
        Receipt.SetRange("TMS Reference No.", Reference);
        if Receipt.FindFirst() then
            Error('Reference %1 already has receipt %2 without a posting log.', Reference, Receipt."No.");
    end;

    local procedure PostedResponse(Log: Record "TMS Lost Return Log"): Text
    var
        Line: Record "Return Receipt Line";
        Credit: Record "Sales Cr.Memo Header";
        Invoice: Record "Sales Invoice Header";
        LocationCode: Code[10];
        Total: Decimal;
        Response: JsonObject;
        Result: Text;
    begin
        Log.TestField(Adjusted);
        Log.TestField("Return Order No.");
        Log.TestField("Receipt No.");
        Log.TestField("Credit Memo No.");
        Line.SetRange("Document No.", Log."Receipt No.");
        Line.SetRange(Type, Line.Type::Item);
        if not Line.FindSet() then
            Error('Cannot determine the posted quantity for receipt %1.', Log."Receipt No.");
        LocationCode := Line."Location Code";
        // Older logs predate the API source fields.
        if Log."Return Reason Code" = '' then begin
            Log."Return Reason Code" := Line."Return Reason Code";
            Credit.Get(Log."Credit Memo No.");
            if Credit."Applies-to Doc. Type" = Credit."Applies-to Doc. Type"::Invoice then
                if Invoice.Get(Credit."Applies-to Doc. No.") then begin
                    Log."Sales Order No." := Invoice."Order No.";
                    Log."Sales Invoice No." := Invoice."No.";
                end;
        end;
        repeat
            Total += Line.Quantity;
            if LocationCode <> Line."Location Code" then
                LocationCode := '';
        until Line.Next() = 0;

        Response.Add('salesOrderNo', Log."Sales Order No.");
        Response.Add('salesInvoiceNo', Log."Sales Invoice No.");
        Response.Add('returnOrderNo', Log."Return Order No.");
        Response.Add('returnReceiptNo', Log."Receipt No.");
        Response.Add('creditMemoNo', Log."Credit Memo No.");
        // TMS Lost Adjustment uses the receipt number on the item journal.
        Response.Add('adjustmentDocumentNo', Log."Receipt No.");
        Response.Add('returnReasonCode', Log."Return Reason Code");
        Response.Add('locationCode', LocationCode);
        Response.Add('totalLostQty', Total);
        Response.Add('status', 'Posted');
        Response.Add('message', StrSubstNo(
            'Posted the return receipt, credit memo and negative adjustment for return order %1. Total quantity %2.',
            Log."Return Order No.", Format(Total, 0, 9)));
        Response.WriteTo(Result);
        exit(Result);
    end;

    local procedure PlanShipmentLines(var Plan: Record "Sales Line" temporary; LocationCode: Code[10]; OrderNo: Code[20]; Input: JsonObject): Decimal
    var
        Worker: Codeunit "TMS Lost Sales Post";
        Shipment: Record "Sales Shipment Line";
        Entry: Record "Item Ledger Entry";
        ItemNo: Code[20];
        SerialNo: Code[50];
        LotNo: Code[50];
        Requested: Decimal;
        Remaining: Decimal;
        Available: Decimal;
        Take: Decimal;
        UnitCode: Code[10];
    begin
        ItemNo := Input.GetText('itemNo');
        SerialNo := Input.GetText('serialNo', true);
        LotNo := Input.GetText('lotNo', true);
        Requested := Input.GetDecimal('quantity');
        if (ItemNo = '') or (Requested <= 0) then
            Error('Each line needs an item number and a positive quantity.');
        Remaining := Requested;
        Shipment.SetRange("Order No.", OrderNo);
        Shipment.SetRange(Type, Shipment.Type::Item);
        Shipment.SetRange("No.", ItemNo);
        Shipment.SetFilter(Quantity, '>0');
        Entry.ReadIsolation := IsolationLevel::UpdLock;
        Entry.SetRange("Document Type", Entry."Document Type"::"Sales Shipment");
        Entry.SetRange("Entry Type", Entry."Entry Type"::Sale);
        Entry.SetRange("Item No.", ItemNo);
        Entry.SetRange("Serial No.", SerialNo);
        Entry.SetRange("Lot No.", LotNo);
        Entry.SetFilter("Shipped Qty. Not Returned", '<0');
        if Shipment.FindSet() then
            repeat
                Entry.SetRange("Document No.", Shipment."Document No.");
                Entry.SetRange("Document Line No.", Shipment."Line No.");
                if Entry.FindSet() then
                    repeat
                        Available := -Entry."Shipped Qty. Not Returned" - PendingBase(Entry);
                        if Plan.Get(Plan."Document Type"::"Return Order", '', Entry."Entry No.") then
                            Available -= Plan."Quantity (Base)";
                        if Available > 0 then begin
                            Shipment.TestField("Qty. per Unit of Measure");
                            if Remaining = Requested then
                                UnitCode := Shipment."Unit of Measure Code";
                            Shipment.TestField("Unit of Measure Code", UnitCode);
                            Take := Remaining;
                            if Take * Shipment."Qty. per Unit of Measure" > Available then
                                Take := Round(Available / Shipment."Qty. per Unit of Measure", 0.00001, '<');
                            if Take > 0 then begin
                                if not Plan.Get(Plan."Document Type"::"Return Order", '', Entry."Entry No.") then begin
                                    Plan.Init();
                                    Plan."Document Type" := Plan."Document Type"::"Return Order";
                                    Plan."Line No." := Entry."Entry No.";
                                    Plan."Location Code" := LocationCode;
                                    if Plan."Location Code" = '' then
                                        Plan."Location Code" := Shipment."Location Code";
                                    Worker.CheckLocation(Plan."Location Code");
                                    Plan.Insert();
                                end;
                                Plan.Quantity += Take;
                                Plan."Quantity (Base)" := Round(Plan.Quantity * Shipment."Qty. per Unit of Measure", 0.00001);
                                Plan.Modify();
                                Remaining -= Take;
                                if Remaining = 0 then
                                    exit(Requested);
                            end;
                        end;
                    until Entry.Next() = 0;
            until Shipment.Next() = 0;
        Error('Insufficient unreturned shipment quantity for order %1, item %2, serial %3, lot %4. Unmatched quantity %5.', OrderNo, ItemNo, SerialNo, LotNo, Remaining);
    end;

    local procedure CreateReturnLines(var Plan: Record "Sales Line" temporary; var Header: Record "Sales Header"; Reason: Record "Return Reason")
    var
        Entry: Record "Item Ledger Entry";
        Shipment: Record "Sales Shipment Line";
        LineNo: Integer;
    begin
        Plan.FindSet();
        repeat
            Entry.Get(Plan."Line No.");
            Shipment.Get(Entry."Document No.", Entry."Document Line No.");
            EnsureHeader(Header, Shipment);
            LineNo += 10000;
            InsertLine(Header, LineNo, Shipment, Entry, Reason, Plan.Quantity, -Entry."Shipped Qty. Not Returned" - PendingBase(Entry), Plan."Location Code");
        until Plan.Next() = 0;
    end;

    local procedure PendingBase(Entry: Record "Item Ledger Entry") Qty: Decimal
    var
        Line: Record "Sales Line";
        Tracking: Record "Reservation Entry";
    begin
        Line.SetRange(Type, Line.Type::Item);
        Line.SetRange("No.", Entry."Item No.");
        Line.SetFilter("Document Type", '%1|%2', Line."Document Type"::"Return Order", Line."Document Type"::"Credit Memo");
        Line.SetRange("Appl.-from Item Entry", Entry."Entry No.");
        Line.SetFilter("Outstanding Qty. (Base)", '>0');
        Line.CalcSums("Outstanding Qty. (Base)");
        Qty := Line."Outstanding Qty. (Base)";

        Tracking.SetRange("Source Type", Database::"Sales Line");
        Tracking.SetRange("Item No.", Entry."Item No.");
        Tracking.SetRange(Positive, true);
        // A manually tracked serial can already be pending without an application.
        if Entry."Serial No." <> '' then begin
            Tracking.SetRange("Serial No.", Entry."Serial No.");
            Tracking.SetFilter("Source Subtype", '%1|%2',
                Line."Document Type"::"Return Order".AsInteger(), Line."Document Type"::"Credit Memo".AsInteger());
            if not Tracking.IsEmpty() then
                exit(-Entry."Shipped Qty. Not Returned");
        end;
        Tracking.SetRange("Appl.-from Item Entry", Entry."Entry No.");
        if Tracking.FindSet() then
            repeat
                if Line.Get(Tracking."Source Subtype", Tracking."Source ID", Tracking."Source Ref. No.") then
                    if Line."Appl.-from Item Entry" <> Entry."Entry No." then
                        Qty += Tracking."Quantity (Base)";
            until Tracking.Next() = 0;
    end;

    local procedure EnsureHeader(var Header: Record "Sales Header"; Shipment: Record "Sales Shipment Line")
    var
        Source: Record "Sales Shipment Header";
    begin
        Source.Get(Shipment."Document No.");
        if Header."No." <> '' then begin
            Header.TestField("Sell-to Customer No.", Source."Sell-to Customer No.");
            Header.TestField("Bill-to Customer No.", Source."Bill-to Customer No.");
            Header.TestField("Currency Code", Source."Currency Code");
            Header.TestField("Prices Including VAT", Source."Prices Including VAT");
            exit;
        end;
        Header.Init();
        Header."Document Type" := Header."Document Type"::"Return Order";
        Header.Insert(true);
        Header.Validate("Sell-to Customer No.", Source."Sell-to Customer No.");
        if Header."Bill-to Customer No." <> Source."Bill-to Customer No." then
            Header.Validate("Bill-to Customer No.", Source."Bill-to Customer No.");
        Header.Validate("Currency Code", Source."Currency Code");
        Header.Validate("Prices Including VAT", Source."Prices Including VAT");
        Header."External Document No." := Source."External Document No.";
        Header.Modify(true);
    end;

    local procedure InsertLine(Header: Record "Sales Header"; LineNo: Integer; Shipment: Record "Sales Shipment Line"; Entry: Record "Item Ledger Entry"; Reason: Record "Return Reason"; Qty: Decimal; Available: Decimal; LocationCode: Code[10])
    var
        Line: Record "Sales Line";
        Tracking: Record "Reservation Entry";
        CreateReserv: Codeunit "Create Reserv. Entry";
    begin
        Line.Init();
        Line."Document Type" := Header."Document Type";
        Line."Document No." := Header."No.";
        Line."Line No." := LineNo;
        Line.Validate(Type, Line.Type::Item);
        Line.Validate("No.", Shipment."No.");
        Line.Validate("Variant Code", Shipment."Variant Code");
        Line.Validate("Return Reason Code", Reason.Code);
        Line.Validate("Location Code", LocationCode);
        Line.Validate("Unit of Measure Code", Shipment."Unit of Measure Code");
        Line.TestField("Qty. per Unit of Measure", Shipment."Qty. per Unit of Measure");
        Line.Validate(Quantity, Qty);
        Line.TestField(Quantity, Qty);
        if (Line."Quantity (Base)" <= 0) or (Line."Quantity (Base)" > Available) then
            Error('Invalid base quantity for shipment %1.', Shipment."Document No.");
        if Entry."Serial No." <> '' then
            Line.TestField("Quantity (Base)", 1);
        Line.Validate("Unit Price", Shipment."Unit Price");
        Line.Validate("Line Discount %", Shipment."Line Discount %");
        if (Entry."Serial No." = '') and (Entry."Lot No." = '') then begin
            Line.Validate("Appl.-from Item Entry", Entry."Entry No.");
            Line.Insert(true);
            exit;
        end;

        Line.Insert(true);
        Tracking."Serial No." := Entry."Serial No.";
        Tracking."Lot No." := Entry."Lot No.";
        CreateReserv.SetApplyFromEntryNo(Entry."Entry No.");
        CreateReserv.CreateReservEntryFor(
            Database::"Sales Line", Line."Document Type".AsInteger(), Header."No.", '', 0,
            LineNo, Line."Qty. per Unit of Measure", Qty, Line."Quantity (Base)", Tracking);
        CreateReserv.CreateEntry(
            Line."No.", Line."Variant Code", Line."Location Code", Line.Description,
            WorkDate(), 0D, 0, Enum::"Reservation Status"::Surplus);
    end;
}
