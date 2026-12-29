codeunit 50160 "Damaged Return Mgt"
{
    procedure CreateReturnHeader(ShptLine: Record "Sales Shipment Line"; var Header: Record "Sales Header")
    var
        ShptHeader: Record "Sales Shipment Header";
    begin
        ShptHeader.Get(ShptLine."Document No.");

        Header.Init();
        Header."Document Type" := Header."Document Type"::"Return Order";
        Header."No." := '';
        Header.Insert(true);
        Header.Validate("Sell-to Customer No.", ShptHeader."Sell-to Customer No.");
        Header.Validate("Currency Code", ShptHeader."Currency Code");
        Header."External Document No." := ShptHeader."External Document No.";
        Header.Modify(true);
    end;

    procedure AddSerialLine(Header: Record "Sales Header"; ShptLine: Record "Sales Shipment Line"; SerialNo: Code[50]; LineNo: Integer; ReasonCode: Code[10]; LocationCode: Code[10])
    var
        Line: Record "Sales Line";
        Reason: Record "Return Reason";
        ItemEntry: Record "Item Ledger Entry";
        Pending: Record "Reservation Entry";
        Tracking: Record "Reservation Entry";
        CreateReserv: Codeunit "Create Reserv. Entry";
    begin
        ShptLine.TestField(Type, ShptLine.Type::Item);
        ShptLine.TestField("Qty. per Unit of Measure", 1);

        ItemEntry.SetRange("Document Type", ItemEntry."Document Type"::"Sales Shipment");
        ItemEntry.SetRange("Document No.", ShptLine."Document No.");
        ItemEntry.SetRange("Document Line No.", ShptLine."Line No.");
        ItemEntry.SetRange("Serial No.", SerialNo);
        ItemEntry.FindFirst();
        if ItemEntry."Shipped Qty. Not Returned" = 0 then
            Error('Serial number %1 has already been returned.', SerialNo);

        Pending.SetRange("Source Type", Database::"Sales Line");
        Pending.SetRange("Source Subtype", 5); // Return Order
        Pending.SetRange("Item No.", ShptLine."No.");
        Pending.SetRange("Serial No.", SerialNo);
        if not Pending.IsEmpty() then
            Error('Serial number %1 is already on a return order or was sent twice.', SerialNo);

        if ReasonCode = '' then
            ReasonCode := 'DAMAGED';
        Reason.Get(ReasonCode);
        if LocationCode = '' then begin
            Reason.TestField("Default Location Code");
            LocationCode := Reason."Default Location Code";
        end;

        Line.Init();
        Line."Document Type" := Header."Document Type";
        Line."Document No." := Header."No.";
        Line."Line No." := LineNo;
        Line.Validate(Type, Line.Type::Item);
        Line.Validate("No.", ShptLine."No.");
        Line.Validate("Variant Code", ShptLine."Variant Code");
        Line.Validate("Return Reason Code", Reason.Code);
        Line.Validate("Location Code", LocationCode);
        Line.Validate("Unit of Measure Code", ShptLine."Unit of Measure Code");
        Line.Validate(Quantity, 1);
        Line.Validate("Unit Price", ShptLine."Unit Price");
        Line.Validate("Line Discount %", ShptLine."Line Discount %");
        Line.Validate("Return Qty. to Receive", 1);
        Line."Damaged Shipment No." := ShptLine."Document No.";
        Line."Damaged Shipment Line No." := ShptLine."Line No.";
        Line.Insert(true);

        Tracking."Serial No." := SerialNo;
        Tracking."Lot No." := ItemEntry."Lot No.";
        CreateReserv.SetApplyFromEntryNo(ItemEntry."Entry No.");
        CreateReserv.CreateReservEntryFor(
            Database::"Sales Line", Line."Document Type".AsInteger(), Line."Document No.", '', 0,
            Line."Line No.", 1, 1, 1, Tracking);
        CreateReserv.CreateEntry(
            Line."No.", Line."Variant Code", Line."Location Code", Line.Description,
            WorkDate(), 0D, 0, Enum::"Reservation Status"::Surplus);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Sales-Post", 'OnAfterPostSalesDoc', '', false, false)]
    local procedure HandleDamagedReceipt(RetRcpHdrNo: Code[20])
    var
        RcptHeader: Record "Return Receipt Header";
        RcptLine: Record "Return Receipt Line";
    begin
        if RetRcpHdrNo = '' then
            exit;

        RcptLine.SetRange("Document No.", RetRcpHdrNo);
        RcptLine.SetRange(Type, RcptLine.Type::Item);
        RcptLine.SetFilter("Damaged Shipment No.", '<>%1', '');
        RcptLine.SetFilter(Quantity, '>0');
        if not RcptLine.FindSet() then
            exit;

        repeat
            PostScrap(RcptLine);
        until RcptLine.Next() = 0;

        RcptHeader.Get(RetRcpHdrNo);
        if RcptHeader."Create Replacement" then
            CreateReplacementOrder(RetRcpHdrNo, RcptLine);
    end;

    local procedure PostScrap(RcptLine: Record "Return Receipt Line")
    var
        ItemEntry: Record "Item Ledger Entry";
        Jnl: Record "Item Journal Line";
        Tracking: Record "Reservation Entry";
        CreateReserv: Codeunit "Create Reserv. Entry";
        ItemJnlPost: Codeunit "Item Jnl.-Post Line";
    begin
        ItemEntry.SetRange("Document Type", ItemEntry."Document Type"::"Sales Return Receipt");
        ItemEntry.SetRange("Document No.", RcptLine."Document No.");
        ItemEntry.SetRange("Document Line No.", RcptLine."Line No.");
        ItemEntry.SetRange(Open, true);
        if ItemEntry.FindSet() then
            repeat
                Jnl.Init();
                Jnl."Line No." := 10000;
                Jnl.Validate("Posting Date", RcptLine."Posting Date");
                Jnl."Document No." := RcptLine."Document No.";
                Jnl.Validate("Entry Type", Jnl."Entry Type"::"Negative Adjmt.");
                Jnl.Validate("Item No.", ItemEntry."Item No.");
                Jnl.Validate("Variant Code", ItemEntry."Variant Code");
                Jnl.Validate("Location Code", ItemEntry."Location Code");
                Jnl.Validate(Quantity, ItemEntry."Remaining Quantity");
                Jnl."Dimension Set ID" := RcptLine."Dimension Set ID";

                Clear(CreateReserv);
                Clear(Tracking);
                Tracking."Serial No." := ItemEntry."Serial No.";
                Tracking."Lot No." := ItemEntry."Lot No.";
                CreateReserv.SetApplyToEntryNo(ItemEntry."Entry No.");
                CreateReserv.CreateReservEntryFor(
                    Database::"Item Journal Line", Jnl."Entry Type".AsInteger(), '', '', 0,
                    Jnl."Line No.", 1, Jnl.Quantity, Jnl."Quantity (Base)", Tracking);
                CreateReserv.CreateEntry(
                    Jnl."Item No.", Jnl."Variant Code", Jnl."Location Code", Jnl.Description,
                    0D, Jnl."Posting Date", 0, Enum::"Reservation Status"::Prospect);

                ItemJnlPost.RunWithCheck(Jnl);
            until ItemEntry.Next() = 0;
    end;

    local procedure CreateReplacementOrder(RetRcpHdrNo: Code[20]; var RcptLine: Record "Return Receipt Line")
    var
        RcptHeader: Record "Return Receipt Header";
        ShptLine: Record "Sales Shipment Line";
        Header: Record "Sales Header";
        Line: Record "Sales Line";
        LineNo: Integer;
    begin
        RcptHeader.Get(RetRcpHdrNo);

        Header.Init();
        Header."Document Type" := Header."Document Type"::Order;
        Header."No." := '';
        Header.Insert(true);
        Header.Validate("Sell-to Customer No.", RcptHeader."Sell-to Customer No.");
        Header.Validate("Currency Code", RcptHeader."Currency Code");
        Header."External Document No." := RcptHeader."External Document No.";
        Header."Your Reference" := RetRcpHdrNo;
        Header.Modify(true);

        if RcptLine.FindSet() then
            repeat
                LineNo += 10000;
                Line.Init();
                Line."Document Type" := Header."Document Type";
                Line."Document No." := Header."No.";
                Line."Line No." := LineNo;
                Line.Validate(Type, Line.Type::Item);
                Line.Validate("No.", RcptLine."No.");
                Line.Validate("Variant Code", RcptLine."Variant Code");
                if ShptLine.Get(RcptLine."Damaged Shipment No.", RcptLine."Damaged Shipment Line No.") then
                    Line.Validate("Location Code", ShptLine."Location Code");
                Line.Validate("Unit of Measure Code", RcptLine."Unit of Measure Code");
                Line.Validate(Quantity, RcptLine.Quantity);
                Line.Validate("Unit Price", RcptLine."Unit Price");
                Line.Validate("Line Discount %", RcptLine."Line Discount %");
                Line.Insert(true);
            until RcptLine.Next() = 0;
    end;
}