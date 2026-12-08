codeunit 50110 "TMS Negative Adjustment"
{
    // Posts a NEGATIVE ADJUSTMENT in the item journal, with lot or serial tracking.
    // Used for Flow 4 (scrap) and Flow 2 (lost in transit): only the reason code differs.
    //
    //   POST https://api.businesscentral.dynamics.com/v2.0/{tenantId}/{environment}/ODataV4/TMSAdjustment_PostNegativeAdjustment?company=CRONUS%20IN
    //   Body: {
    //     "exceptionId": "SCRAP-1042",      Odoo's case id, max 20 characters. Stops duplicates.
    //     "itemNo": "1000",
    //     "locationCode": "WH-A",           can be empty if the item has no location
    //     "binCode": "A-01-01",             required only when the location uses bins
    //     "lotNo": "LOT-A2",                required for lot-tracked items
    //     "serialNo": "",                   required for serial-tracked items (quantity must then be 1)
    //     "quantity": 2,
    //     "reasonCode": "DAMAGED"           must exist on the "Reason Codes" page
    //   }
    //
    // Register once: search "Web Services" > New > Object Type Codeunit, Object ID 50110,
    // Service Name TMSAdjustment, tick Published.
    //
    // Set up once: Item Journals > template ITEM > new batch "TMS" with NO number series
    // (the exceptionId is used as the document no.). Keep this batch for the API only.

    var
        MissingErr: Label '%1 is required.';
        ExceptionIdLengthErr: Label 'exceptionId can be at most 20 characters.';
        ItemNotFoundErr: Label 'Item %1 does not exist.';
        QtyErr: Label 'quantity must be greater than zero.';
        ReasonNotFoundErr: Label 'Reason code %1 does not exist. Create it on the Reason Codes page.';
        TrackingRequiredErr: Label 'Item %1 is lot or serial tracked. Send lotNo or serialNo.';
        SerialQtyErr: Label 'When serialNo is sent, quantity must be 1.';

    [ServiceEnabled]
    procedure PostNegativeAdjustment(exceptionId: Text; itemNo: Text; locationCode: Text; binCode: Text; lotNo: Text; serialNo: Text; quantity: Decimal; reasonCode: Text): Text
    var
        Item: Record Item;
        ReasonCodeRec: Record "Reason Code";
        ItemJnlLine: Record "Item Journal Line";
        ItemLedgerEntry: Record "Item Ledger Entry";
        DocNo: Code[20];
        LineNo: Integer;
    begin
        // ---- 1. Validate the request
        if exceptionId = '' then
            Error(MissingErr, 'exceptionId');
        if StrLen(exceptionId) > 20 then
            Error(ExceptionIdLengthErr);
        if itemNo = '' then
            Error(MissingErr, 'itemNo');
        if reasonCode = '' then
            Error(MissingErr, 'reasonCode');
        if quantity <= 0 then
            Error(QtyErr);
        DocNo := CopyStr(exceptionId, 1, MaxStrLen(DocNo));

        // ---- 2. Duplicate call? Return the earlier result and post nothing
        ItemLedgerEntry.SetRange("Entry Type", ItemLedgerEntry."Entry Type"::"Negative Adjmt.");
        ItemLedgerEntry.SetRange("External Document No.", DocNo);
        if ItemLedgerEntry.FindFirst() then
            exit(BuildResult('AlreadyProcessed', ItemLedgerEntry."Document No.", ItemLedgerEntry."Entry No."));

        if not Item.Get(CopyStr(itemNo, 1, MaxStrLen(Item."No."))) then
            Error(ItemNotFoundErr, itemNo);
        if not ReasonCodeRec.Get(CopyStr(reasonCode, 1, MaxStrLen(ReasonCodeRec.Code))) then
            Error(ReasonNotFoundErr, reasonCode);

        if Item."Item Tracking Code" <> '' then begin
            if (lotNo = '') and (serialNo = '') then
                Error(TrackingRequiredErr, itemNo);
            if (serialNo <> '') and (quantity <> 1) then
                Error(SerialQtyErr);
        end;

        // ---- 3. Create the item journal line
        ItemJnlLine.SetRange("Journal Template Name", TemplateName());
        ItemJnlLine.SetRange("Journal Batch Name", BatchName());
        if ItemJnlLine.FindLast() then
            LineNo := ItemJnlLine."Line No." + 10000
        else
            LineNo := 10000;
        ItemJnlLine.Reset();

        ItemJnlLine.Init();
        ItemJnlLine."Journal Template Name" := TemplateName();
        ItemJnlLine."Journal Batch Name" := BatchName();
        ItemJnlLine."Line No." := LineNo;
        ItemJnlLine.Insert(true);

        ItemJnlLine.Validate("Posting Date", WorkDate());
        ItemJnlLine.Validate("Entry Type", ItemJnlLine."Entry Type"::"Negative Adjmt.");
        ItemJnlLine.Validate("Document No.", DocNo);
        ItemJnlLine.Validate("External Document No.", DocNo); // the duplicate-check key
        ItemJnlLine.Validate("Item No.", Item."No.");
        if locationCode <> '' then
            ItemJnlLine.Validate("Location Code", CopyStr(locationCode, 1, MaxStrLen(ItemJnlLine."Location Code")));
        if binCode <> '' then
            ItemJnlLine.Validate("Bin Code", CopyStr(binCode, 1, MaxStrLen(ItemJnlLine."Bin Code")));
        ItemJnlLine.Validate(Quantity, quantity);
        ItemJnlLine.Validate("Reason Code", ReasonCodeRec.Code);
        ItemJnlLine.Modify(true);

        // ---- 4. Lot / serial tracking
        if Item."Item Tracking Code" <> '' then
            AddTracking(ItemJnlLine, CopyStr(lotNo, 1, 50), CopyStr(serialNo, 1, 50));

        // ---- 5. Post. Any BC error (not enough stock, missing bin, ...) rolls everything back
        //         and Odoo receives the error text.
        ItemJnlLine.SetRange("Journal Template Name", ItemJnlLine."Journal Template Name");
        ItemJnlLine.SetRange("Journal Batch Name", ItemJnlLine."Journal Batch Name");
        ItemJnlLine.SetRange("Line No.", ItemJnlLine."Line No.");
        Codeunit.Run(Codeunit::"Item Jnl.-Post Batch", ItemJnlLine);

        // ---- 6. Return the document and ledger entry numbers
        ItemLedgerEntry.Reset();
        ItemLedgerEntry.SetRange("Entry Type", ItemLedgerEntry."Entry Type"::"Negative Adjmt.");
        ItemLedgerEntry.SetRange("External Document No.", DocNo);
        if ItemLedgerEntry.FindLast() then
            exit(BuildResult('Processed', ItemLedgerEntry."Document No.", ItemLedgerEntry."Entry No."));

        exit(BuildResult('Processed', DocNo, 0));
    end;

    // ---------------------------------------------------------------
    // Item tracking: one reservation entry on the journal line.
    // Written directly, with every quantity field set on purpose, so the tracking line
    // always agrees with the journal line when BC checks it at posting.
    // For a negative adjustment all quantities on the tracking line are NEGATIVE.
    // NOTE: if a field below does not exist in your BC version, send the compile error.
    // ---------------------------------------------------------------
    local procedure AddTracking(ItemJnlLine: Record "Item Journal Line"; LotNo: Code[50]; SerialNo: Code[50])
    var
        ReservEntry: Record "Reservation Entry";
        Qty: Decimal;
        QtyBase: Decimal;
    begin
        Qty := -Abs(ItemJnlLine.Quantity);
        QtyBase := -Abs(ItemJnlLine."Quantity (Base)");

        ReservEntry.Init();
        ReservEntry."Item No." := ItemJnlLine."Item No.";
        ReservEntry."Variant Code" := ItemJnlLine."Variant Code";
        ReservEntry."Location Code" := ItemJnlLine."Location Code";
        ReservEntry."Reservation Status" := ReservEntry."Reservation Status"::Prospect;
        ReservEntry."Source Type" := Database::"Item Journal Line";
        ReservEntry."Source Subtype" := ItemJnlLine."Entry Type".AsInteger();
        ReservEntry."Source ID" := ItemJnlLine."Journal Template Name";
        ReservEntry."Source Batch Name" := ItemJnlLine."Journal Batch Name";
        ReservEntry."Source Ref. No." := ItemJnlLine."Line No.";
        ReservEntry."Qty. per Unit of Measure" := ItemJnlLine."Qty. per Unit of Measure";
        ReservEntry.Quantity := Qty;
        ReservEntry."Quantity (Base)" := QtyBase;
        ReservEntry."Qty. to Handle (Base)" := QtyBase;
        ReservEntry."Qty. to Invoice (Base)" := QtyBase;
        ReservEntry.Positive := false;
        ReservEntry."Lot No." := LotNo;
        ReservEntry."Serial No." := SerialNo;
        ReservEntry."Shipment Date" := ItemJnlLine."Posting Date";
        ReservEntry."Creation Date" := WorkDate();
        ReservEntry."Created By" := CopyStr(UserId(), 1, MaxStrLen(ReservEntry."Created By"));
        ReservEntry."Item Tracking" := ReservEntry.GetItemTrackingEntryType();
        ReservEntry.Insert(true);
    end;

    // ---------------------------------------------------------------
    // Settings and result
    // ---------------------------------------------------------------
    local procedure TemplateName(): Code[10]
    begin
        exit('ITEM'); // the item journal template. Change if yours has another name.
    end;

    local procedure BatchName(): Code[10]
    begin
        exit('TMS'); // the dedicated batch for these adjustments, with no number series
    end;

    local procedure BuildResult(Status: Text; DocumentNo: Text; EntryNo: Integer): Text
    var
        Obj: JsonObject;
        ResultText: Text;
    begin
        Obj.Add('status', Status);
        Obj.Add('documentNo', DocumentNo);
        Obj.Add('itemLedgerEntryNo', EntryNo);
        Obj.WriteTo(ResultText);
        exit(ResultText);
    end;
}
