codeunit 50129 "TMS Lost Adjustment"
{
    InherentPermissions = X;
    InherentEntitlements = X;


    Permissions = tabledata "TMS Lost Return Log" = M;

    // All ledger postings and the completion marker must commit together.
    [CommitBehavior(CommitBehavior::Error)]
    internal procedure Adjust(var Log: Record "TMS Lost Return Log"; AdjustmentReason: Code[10])
    var
        Receipt: Record "Return Receipt Header";
        Credit: Record "Sales Cr.Memo Header";
        Line: Record "Return Receipt Line";
        Reason: Record "Reason Code";
        SalesWorker: Codeunit "TMS Lost Sales Post";
    begin
        Log.LockTable();
        Log.Get(Log."TMS Reference No.");
        if Log.Adjusted then
            exit;
        Log.TestField("Receipt No.");
        Log.TestField("Credit Memo No.");
        Receipt.Get(Log."Receipt No.");
        Receipt.TestField("Lost In Transit");
        Receipt.TestField("TMS Reference No.", Log."TMS Reference No.");
        Receipt.TestField("Return Order No.", Log."Return Order No.");
        Credit.Get(Log."Credit Memo No.");
        Credit.TestField("Lost In Transit");
        Credit.TestField("TMS Reference No.", Log."TMS Reference No.");
        Credit.TestField("Return Order No.", Log."Return Order No.");
        Reason.Get(AdjustmentReason);
        Line.SetRange("Document No.", Receipt."No.");
        Line.SetRange(Type, Line.Type::Item);
        if not Line.FindSet() then
            Error('No item lines on return receipt %1.', Receipt."No.");
        repeat
            if Log."Return Reason Code" = '' then
                Line.TestField("Return Reason Code", 'LIT-SCRAP')
            else
                Line.TestField("Return Reason Code", Log."Return Reason Code");
            Line.TestField("Quantity Invoiced", Line.Quantity);
            SalesWorker.CheckLocation(Line."Location Code");
            AdjustLine(Line, Reason.Code, Receipt."Posting Date");
        until Line.Next() = 0;
        Log.Adjusted := true;
        Log."Adjusted At" := CurrentDateTime();
        Log."Adjustment Reason Code" := Reason.Code;
        Log."Last Error" := '';
        Log.Modify();
    end;

    local procedure AdjustLine(Line: Record "Return Receipt Line"; Reason: Code[10]; ReceiptPostingDate: Date)
    var
        Entry: Record "Item Ledger Entry";
        Total: Decimal;
    begin
        Entry.SetRange("Document Type", Entry."Document Type"::"Sales Return Receipt");
        Entry.SetRange("Document No.", Line."Document No.");
        Entry.SetRange("Document Line No.", Line."Line No.");
        if Entry.FindSet(true) then
            repeat
                Entry.TestField("Item No.", Line."No.");
                Entry.TestField("Location Code", Line."Location Code");
                Entry.TestField("Variant Code", Line."Variant Code");
                if (Entry.Quantity <= 0) or (Entry."Remaining Quantity" <> Entry.Quantity) then
                    Error('Receipt entry %1 is no longer fully available. Check existing applications before retrying.', Entry."Entry No.");
                Total += Entry.Quantity;
                PostEntry(Line, Entry, Reason, ReceiptPostingDate);
            until Entry.Next() = 0;
        if (Total <= 0) or (Total <> Line."Quantity (Base)") then
            Error('Receipt %1 line %2 does not match its inventory entries.', Line."Document No.", Line."Line No.");
    end;

    local procedure PostEntry(Line: Record "Return Receipt Line"; Entry: Record "Item Ledger Entry"; Reason: Code[10]; ReceiptPostingDate: Date)
    var
        Journal: Record "Item Journal Line";
        Item: Record Item;
        CheckEntry: Record "Item Ledger Entry";
        ExistingTracking: Record "Reservation Entry";
        PostLine: Codeunit "Item Jnl.-Post Line";
    begin
        Item.Get(Entry."Item No.");
        Journal.Init();
        Journal."Line No." := Entry."Entry No.";
        Journal.Validate("Posting Date", ReceiptPostingDate);
        Journal."Document No." := Line."Document No.";
        Journal.Validate("Entry Type", Journal."Entry Type"::"Negative Adjmt.");
        Journal.Validate("Item No.", Entry."Item No.");
        Journal.Validate("Variant Code", Entry."Variant Code");
        Journal.Validate("Location Code", Entry."Location Code");
        if Line."Bin Code" <> '' then
            Journal.Validate("Bin Code", Line."Bin Code");
        Journal.Validate("Unit of Measure Code", Item."Base Unit of Measure");
        Journal.Validate(Quantity, Entry.Quantity);
        Journal.TestField("Quantity (Base)", Entry.Quantity);
        Journal.Validate("Reason Code", Reason);
        Journal."Dimension Set ID" := Line."Dimension Set ID";
        Journal."Shortcut Dimension 1 Code" := Line."Shortcut Dimension 1 Code";
        Journal."Shortcut Dimension 2 Code" := Line."Shortcut Dimension 2 Code";
        Journal.SetReservEntrySourceFilters(ExistingTracking, true);
        if not ExistingTracking.IsEmpty() then
            Error('Conflicting journal tracking exists for receipt entry %1.', Entry."Entry No.");
        if (Entry."Serial No." = '') and (Entry."Lot No." = '') and (Entry."Package No." = '') then
            Journal.Validate("Applies-to Entry", Entry."Entry No.")
        else
            Track(Journal, Entry);
        PostLine.RunWithCheck(Journal);
        CheckEntry.Get(Entry."Entry No.");
        CheckEntry.TestField("Remaining Quantity", 0);
    end;

    local procedure Track(Journal: Record "Item Journal Line"; Entry: Record "Item Ledger Entry")
    var
        Tracking: Record "Reservation Entry";
        CreateReserv: Codeunit "Create Reserv. Entry";
    begin
        Tracking."Serial No." := Entry."Serial No.";
        Tracking."Lot No." := Entry."Lot No.";
        Tracking."Package No." := Entry."Package No.";
        CreateReserv.SetDates(Entry."Warranty Date", Entry."Expiration Date");
        CreateReserv.SetApplyToEntryNo(Entry."Entry No.");
        CreateReserv.CreateReservEntryFor(
            Database::"Item Journal Line", Journal."Entry Type".AsInteger(), '', '', 0,
            Journal."Line No.", 1, Journal.Quantity, Journal."Quantity (Base)", Tracking);
        CreateReserv.CreateEntry(
            Journal."Item No.", Journal."Variant Code", Journal."Location Code", Journal.Description,
            0D, Journal."Posting Date", 0, Enum::"Reservation Status"::Prospect);
    end;
}
