codeunit 50128 "TMS Lost Sales Post"
{
    InherentPermissions = X;
    InherentEntitlements = X;

    EventSubscriberInstance = Manual;
    Permissions = tabledata "TMS Lost Return Log" = M;

    [CommitBehavior(CommitBehavior::Error)]
    internal procedure PostSales(var Log: Record "TMS Lost Return Log")
    var
        Header: Record "Sales Header";
        Line: Record "Sales Line";
        Receipt: Record "Return Receipt Header";
        Credit: Record "Sales Cr.Memo Header";
        SalesPost: Codeunit "Sales-Post";
    begin
        Log.LockTable();
        Log.Get(Log."TMS Reference No.");
        Log.TestField("TMS Reference No.");
        if Log.Adjusted or (Log."Receipt No." <> '') then
            exit;

        Header.LockTable();
        Header.Get(Header."Document Type"::"Return Order", Log."Return Order No.");
        Header.TestField("Lost In Transit");
        Header.TestField("TMS Reference No.", Log."TMS Reference No.");
        Header.SetRange("Document Type", Header."Document Type"::"Return Order");
        Header.SetRange("TMS Reference No.", Log."TMS Reference No.");
        if Header.Count() <> 1 then
            Error('Multiple return orders use reference %1. Resolve the duplicate before posting.', Log."TMS Reference No.");
        Header.Reset();
        Receipt.SetRange("TMS Reference No.", Log."TMS Reference No.");
        Credit.SetRange("TMS Reference No.", Log."TMS Reference No.");
        if not Receipt.IsEmpty() or not Credit.IsEmpty() then
            Error('A posted document already exists for reference %1. Check for partial or manual posting.', Log."TMS Reference No.");

        Line.SetRange("Document Type", Header."Document Type");
        Line.SetRange("Document No.", Header."No.");
        Line.SetFilter(Type, '<>%1', Line.Type::" ");
        if not Line.FindSet(true) then
            Error('No item lines to return.');
        repeat
            Line.TestField(Type, Line.Type::Item);
            if Log."Return Reason Code" = '' then
                Line.TestField("Return Reason Code", 'LIT-SCRAP')
            else
                Line.TestField("Return Reason Code", Log."Return Reason Code");
            CheckLocation(Line."Location Code");
            if Line.Quantity <= 0 then
                Error('Return line %1 must have a positive quantity.', Line."Line No.");
            Line.TestField("Return Qty. Received", 0);
            Line.TestField("Quantity Invoiced", 0);
            CheckApplications(Line);
            if (Line."Return Qty. to Receive" <> Line.Quantity) or (Line."Qty. to Invoice" <> Line.Quantity) then begin
                Line.Validate("Return Qty. to Receive", Line.Quantity);
                Line.Validate("Qty. to Invoice", Line.Quantity);
                Line.Modify(true);
            end;
        until Line.Next() = 0;

        Header.Receive := true;
        Header.Invoice := true;
        SalesPost.SetSuppressCommit(true);
        SalesPost.Run(Header);
        Line.Reset();
        Line.SetRange("Document Type", Line."Document Type"::"Return Order");
        Line.SetRange("Document No.", Log."Return Order No.");
        Line.SetRange(Type, Line.Type::Item);
        if Line.FindSet() then
            repeat
                Line.TestField("Return Qty. Received", Line.Quantity);
                Line.TestField("Quantity Invoiced", Line.Quantity);
            until Line.Next() = 0;
        Receipt.SetRange("Return Order No.", Log."Return Order No.");
        Credit.SetRange("Return Order No.", Log."Return Order No.");
        if (Receipt.Count() <> 1) or (Credit.Count() <> 1) then
            Error('Expected exactly one receipt and credit memo for order %1.', Log."Return Order No.");
        Receipt.FindFirst();
        Credit.FindFirst();
        Receipt.TestField("Lost In Transit");
        Credit.TestField("Lost In Transit");
        Log."Receipt No." := Receipt."No.";
        Log."Credit Memo No." := Credit."No.";
        Log."Last Error" := '';
        Log.Modify();
    end;

    // Bound only while CreateLostReturn posts an unapplied credit memo.
    [EventSubscriber(ObjectType::Table, Database::"Gen. Journal Line", 'OnAfterCopyGenJnlLineFromSalesHeaderApplyTo', '', false, false)]
    local procedure PreventApplyToOldest(SalesHeader: Record "Sales Header"; var GenJournalLine: Record "Gen. Journal Line")
    begin
        if (SalesHeader."Document Type" = SalesHeader."Document Type"::"Return Order") and
           SalesHeader."Lost In Transit" and (SalesHeader."Applies-to Doc. No." = '')
        then
            GenJournalLine."Allow Application" := false;
    end;

    procedure CheckLocation(LocationCode: Code[10])
    var
        Location: Record Location;
    begin
        if (LocationCode = '') or not Location.Get(LocationCode) then
            Error('Set a valid return location and check the return lines.');
        if Location."Require Receive" or Location."Require Put-away" then
            Error('Location %1 requires a warehouse receipt or put-away. Use a return location with both options disabled.', LocationCode);
    end;

    local procedure CheckApplications(Line: Record "Sales Line")
    var
        Tracking: Record "Reservation Entry";
        Total: Decimal;
    begin
        if Line."Appl.-from Item Entry" <> 0 then begin
            CheckShipment(Line, Line."Appl.-from Item Entry", '', '');
            exit;
        end;
        Tracking.SetRange("Source Type", Database::"Sales Line");
        Tracking.SetRange("Source Subtype", Line."Document Type".AsInteger());
        Tracking.SetRange("Source ID", Line."Document No.");
        Tracking.SetRange("Source Ref. No.", Line."Line No.");
        Tracking.SetRange(Positive, true);
        if Tracking.FindSet(true) then
            repeat
                CheckShipment(Line, Tracking."Appl.-from Item Entry", Tracking."Serial No.", Tracking."Lot No.");
                Total += Tracking."Quantity (Base)";
            until Tracking.Next() = 0;
        if Total <> Line."Quantity (Base)" then
            Error('Return line %1 must be fully applied to its original shipment entries.', Line."Line No.");
    end;

    local procedure CheckShipment(Line: Record "Sales Line"; EntryNo: Integer; SerialNo: Code[50]; LotNo: Code[50])
    var
        Entry: Record "Item Ledger Entry";
        Shipment: Record "Sales Shipment Line";
    begin
        if not Entry.Get(EntryNo) then
            Error('Missing original shipment application on line %1.', Line."Line No.");
        Entry.TestField("Document Type", Entry."Document Type"::"Sales Shipment");
        Entry.TestField("Entry Type", Entry."Entry Type"::Sale);
        Entry.TestField("Item No.", Line."No.");
        Entry.TestField("Variant Code", Line."Variant Code");
        Entry.TestField("Serial No.", SerialNo);
        Entry.TestField("Lot No.", LotNo);
        Shipment.Get(Entry."Document No.", Entry."Document Line No.");
    end;
}
