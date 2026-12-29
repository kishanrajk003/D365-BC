codeunit 50119 "TMS Lost Return API"
{
    [ServiceEnabled]
    [CommitBehavior(CommitBehavior::Error)]
    procedure CreateLostReturn(payload: Text): Code[20]
    var
        Header: Record "Sales Header";
        Reason: Record "Return Reason";
        Request: JsonObject;
        Lines: JsonArray;
        Token: JsonToken;
        Reference: Code[50];
        OrderNo: Code[20];
        ExistingNo: Code[20];
        Total: Decimal;
        LineNo: Integer;
    begin
        Request.ReadFrom(payload);
        Reference := Request.GetText('reference');
        if Reference = '' then
            Error('A TMS reference is required.');
        ExistingNo := FindReturn(Reference);
        if ExistingNo <> '' then
            exit(ExistingNo);

        // Serialize competing requests on the shared reason until the transaction ends.
        Reason.LockTable();
        Reason.Get('LIT-SCRAP');
        ExistingNo := FindReturn(Reference);
        if ExistingNo <> '' then
            exit(ExistingNo);

        OrderNo := Request.GetText('salesOrderNo');
        Lines := Request.GetArray('lines');
        if (OrderNo = '') or (Lines.Count() = 0) then
            Error('Provide a sales order number and at least one line.');
        foreach Token in Lines do
            Total += AddShipmentLines(Header, LineNo, Reason, OrderNo, Token.AsObject());

        Header."Lost In Transit" := true;
        Header."TMS Reference No." := Reference;
        Header."TMS Message" := StrSubstNo('Lost during delivery. Sales order %1, lost qty %2.', OrderNo, Total);
        Header.Modify(true);
        exit(Header."No.");
    end;

    local procedure FindReturn(Reference: Code[50]): Code[20]
    var
        Header: Record "Sales Header";
        Receipt: Record "Return Receipt Header";
    begin
        Header.ReadIsolation := IsolationLevel::ReadCommitted;
        Header.SetRange("Document Type", Header."Document Type"::"Return Order");
        Header.SetRange("TMS Reference No.", Reference);
        if Header.FindFirst() then
            exit(Header."No.");
        Receipt.ReadIsolation := IsolationLevel::ReadCommitted;
        Receipt.SetRange("TMS Reference No.", Reference);
        if Receipt.FindFirst() then begin
            Receipt.TestField("Return Order No.");
            exit(Receipt."Return Order No.");
        end;
    end;

    local procedure AddShipmentLines(var Header: Record "Sales Header"; var LineNo: Integer; Reason: Record "Return Reason"; OrderNo: Code[20]; Input: JsonObject): Decimal
    var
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
                        if Available > 0 then begin
                            Shipment.TestField("Qty. per Unit of Measure");
                            if Remaining = Requested then
                                UnitCode := Shipment."Unit of Measure Code";
                            Shipment.TestField("Unit of Measure Code", UnitCode);
                            Take := Remaining;
                            if Take * Shipment."Qty. per Unit of Measure" > Available then
                                Take := Round(Available / Shipment."Qty. per Unit of Measure", 0.00001, '<');
                            if Take > 0 then begin
                                EnsureHeader(Header, Shipment);
                                LineNo += 10000;
                                InsertLine(Header, LineNo, Shipment, Entry, Reason, Take, Available);
                                Remaining -= Take;
                                if Remaining = 0 then
                                    exit(Requested);
                            end;
                        end;
                    until Entry.Next() = 0;
            until Shipment.Next() = 0;
        Error('Insufficient unreturned shipment quantity for order %1, item %2, serial %3, lot %4. Unmatched quantity %5.', OrderNo, ItemNo, SerialNo, LotNo, Remaining);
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
            Header.TestField("Currency Code", Source."Currency Code");
            Header.TestField("Prices Including VAT", Source."Prices Including VAT");
            exit;
        end;
        Header.Init();
        Header."Document Type" := Header."Document Type"::"Return Order";
        Header.Insert(true);
        Header.Validate("Sell-to Customer No.", Source."Sell-to Customer No.");
        Header.Validate("Currency Code", Source."Currency Code");
        Header.Validate("Prices Including VAT", Source."Prices Including VAT");
        Header."External Document No." := Source."External Document No.";
        Header.Modify(true);
    end;

    local procedure InsertLine(Header: Record "Sales Header"; LineNo: Integer; Shipment: Record "Sales Shipment Line"; Entry: Record "Item Ledger Entry"; Reason: Record "Return Reason"; Qty: Decimal; Available: Decimal)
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
        if Reason."Default Location Code" <> '' then
            Line.Validate("Location Code", Reason."Default Location Code")
        else
            Line.Validate("Location Code", Shipment."Location Code");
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
