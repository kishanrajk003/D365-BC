codeunit 50141 "Return Order Reverse API"
{
    // lines = JSON array sent as text, e.g.
    // [{"itemNo":"1900-S","quantity":2,"returnReasonCode":"DAMAGED"},{"itemNo":"1906-S","lineNo":20000,"quantity":1,"locationCode":"EAST"}]
    // For serial tracked items send serialNumbers instead of quantity:
    // [{"itemNo":"1996-S","serialNumbers":["SN00037","SN00038"],"returnReasonCode":"DAMAGED"}]
    [ServiceEnabled]
    procedure CreateReturnOrderFromPosted(customerNo: Code[20]; externalDocumentNo: Text; postedDocumentType: Text; postedDocumentNo: Code[20]; locationCode: Code[10]; lines: Text): Text
    var
        SalesHeader: Record "Sales Header";
        Location: Record Location;
    begin
        if (locationCode <> '') and not Location.Get(locationCode) then
            Error('Location Code %1 does not exist.', locationCode);

        SalesHeader.Init();
        SalesHeader."Document Type" := SalesHeader."Document Type"::"Return Order";
        SalesHeader.Insert(true);

        SalesHeader.Validate("Sell-to Customer No.", customerNo);
        if externalDocumentNo <> '' then
            SalesHeader.Validate("External Document No.",
              CopyStr(externalDocumentNo, 1, MaxStrLen(SalesHeader."External Document No.")));
        if locationCode <> '' then
            SalesHeader.Validate("Location Code", locationCode);
        SalesHeader.Modify(true);

        exit(GetPostedDocumentLines(SalesHeader."No.", postedDocumentType, postedDocumentNo, locationCode, lines));
    end;

    // Same as "Get Posted Document Lines to Reverse" on an existing return order, for several items at once
    [ServiceEnabled]
    procedure GetPostedDocumentLines(returnOrderNo: Code[20]; postedDocumentType: Text; postedDocumentNo: Code[20]; locationCode: Code[10]; lines: Text): Text
    var
        SalesHeader: Record "Sales Header";
        ReleaseSalesDocument: Codeunit "Release Sales Document";
        LinesArray: JsonArray;
        LineToken: JsonToken;
        Result: JsonObject;
        ResultLines: JsonArray;
        ResultText: Text;
        LinesNotCopied: Integer;
        MissingExCostRevLink: Boolean;
        IsFirst: Boolean;
    begin
        if not SalesHeader.Get(SalesHeader."Document Type"::"Return Order", returnOrderNo) then
            Error('Sales return order %1 was not found.', returnOrderNo);

        if lines = '' then
            Error('lines is required, e.g. [{"itemNo":"1900-S","quantity":2}]');
        if not LinesArray.ReadFrom(lines) then
            Error('lines must be a JSON array, e.g. [{"itemNo":"1900-S","quantity":2}]');
        if LinesArray.Count() = 0 then
            Error('lines must contain at least one line.');

        if SalesHeader.Status = SalesHeader.Status::Released then
            ReleaseSalesDocument.PerformManualReopen(SalesHeader);

        IsFirst := true;
        foreach LineToken in LinesArray do begin
            if not LineToken.IsObject() then
                Error('Each entry in lines must be a JSON object.');
            ResultLines.Add(ProcessLine(SalesHeader, postedDocumentType, postedDocumentNo, locationCode,
              LineToken.AsObject(), IsFirst, LinesNotCopied, MissingExCostRevLink));
            IsFirst := false;
        end;

        Result.Add('returnOrderNo', returnOrderNo);
        Result.Add('postedDocumentType', postedDocumentType);
        Result.Add('postedDocumentNo', postedDocumentNo);
        Result.Add('linesNotCopied', LinesNotCopied);
        Result.Add('missingCostReversalLink', MissingExCostRevLink);
        Result.Add('lines', ResultLines);
        Result.WriteTo(ResultText);
        exit(ResultText);
    end;

    // Same as Post on the return order page. postingOption: Receive | Invoice | Receive and Invoice
    [ServiceEnabled]
    procedure PostReturnOrder(returnOrderNo: Code[20]; postingOption: Text): Text
    var
        SalesHeader: Record "Sales Header";
        ReturnRcptHeader: Record "Return Receipt Header";
        SalesCrMemoHeader: Record "Sales Cr.Memo Header";
        Result: JsonObject;
        ResultText: Text;
    begin
        if not SalesHeader.Get(SalesHeader."Document Type"::"Return Order", returnOrderNo) then
            Error('Sales return order %1 was not found.', returnOrderNo);

        case LowerCase(postingOption) of
            'receive':
                begin
                    SalesHeader.Receive := true;
                    SalesHeader.Invoice := false;
                end;
            'invoice':
                begin
                    SalesHeader.Receive := false;
                    SalesHeader.Invoice := true;
                end;
            'receive and invoice', '':
                begin
                    SalesHeader.Receive := true;
                    SalesHeader.Invoice := true;
                end;
            else
                Error('postingOption must be: Receive, Invoice or Receive and Invoice.');
        end;

        if not Codeunit.Run(Codeunit::"Sales-Post", SalesHeader) then
            Error(GetLastErrorText());

        Result.Add('returnOrderNo', returnOrderNo);
        Result.Add('postingOption', postingOption);

        ReturnRcptHeader.SetRange("Return Order No.", returnOrderNo);
        if ReturnRcptHeader.FindLast() then
            Result.Add('postedReturnReceiptNo', ReturnRcptHeader."No.");

        SalesCrMemoHeader.SetRange("Return Order No.", returnOrderNo);
        if SalesCrMemoHeader.FindLast() then
            Result.Add('postedCreditMemoNo', SalesCrMemoHeader."No.");

        Result.WriteTo(ResultText);
        exit(ResultText);
    end;

    // CHANGED: serialNumbers support
    local procedure ProcessLine(var SalesHeader: Record "Sales Header"; postedDocumentType: Text; postedDocumentNo: Code[20]; headerLocationCode: Code[10]; LineObj: JsonObject; IsFirst: Boolean; var LinesNotCopied: Integer; var MissingExCostRevLink: Boolean): JsonObject
    var
        SalesLine: Record "Sales Line";
        ReturnReason: Record "Return Reason";
        Location: Record Location;
        TempKeptTracking: Record "Reservation Entry" temporary;
        SerialList: List of [Text];
        LineResult: JsonObject;
        ItemNo: Code[20];
        ReturnReasonCode: Code[10];
        LineLocationCode: Code[10];
        Quantity: Decimal;
        PostedLineNo: Integer;
        LastLineNo: Integer;
        LinesFound: Integer;
        ItemLineCount: Integer;
        NotCopied: Integer;
        MissingLink: Boolean;
    begin
        ItemNo := CopyStr(GetText(LineObj, 'itemNo'), 1, MaxStrLen(ItemNo));
        PostedLineNo := GetInteger(LineObj, 'lineNo');
        Quantity := GetDecimal(LineObj, 'quantity');
        ReturnReasonCode := CopyStr(GetText(LineObj, 'returnReasonCode'), 1, MaxStrLen(ReturnReasonCode));
        LineLocationCode := CopyStr(GetText(LineObj, 'locationCode'), 1, MaxStrLen(LineLocationCode));
        if LineLocationCode = '' then
            LineLocationCode := headerLocationCode;
        GetTextList(LineObj, 'serialNumbers', SerialList);

        if (ItemNo = '') and (PostedLineNo = 0) then
            Error('Each line needs itemNo or lineNo.');
        if Quantity < 0 then
            Error('quantity cannot be negative (item %1).', ItemNo);
        if (SerialList.Count() > 0) and (Quantity <> 0) and (Quantity <> SerialList.Count()) then
            Error('quantity %1 does not match the %2 serial numbers sent (item %3). Send only serialNumbers.', Quantity, SerialList.Count(), ItemNo);
        CheckNoDuplicateSerials(SerialList);
        if (ReturnReasonCode <> '') and not ReturnReason.Get(ReturnReasonCode) then
            Error('Return Reason Code %1 does not exist.', ReturnReasonCode);
        if (LineLocationCode <> '') and not Location.Get(LineLocationCode) then
            Error('Location Code %1 does not exist.', LineLocationCode);

        // Remember the last existing line so we can find the lines copied for this entry
        SalesLine.SetRange("Document Type", SalesHeader."Document Type");
        SalesLine.SetRange("Document No.", SalesHeader."No.");
        if SalesLine.FindLast() then
            LastLineNo := SalesLine."Line No.";

        LinesFound := CopyPostedLines(SalesHeader, postedDocumentType, postedDocumentNo, ItemNo, PostedLineNo, NotCopied, MissingLink);
        if LinesFound = 0 then
            Error('No lines found for item %1 (line %2) in %3 %4 for customer %5.',
              ItemNo, PostedLineNo, postedDocumentType, postedDocumentNo, SalesHeader."Sell-to Customer No.");
        LinesNotCopied += NotCopied;
        if MissingLink then
            MissingExCostRevLink := true;

        SalesLine.SetFilter("Line No.", '>%1', LastLineNo);

        // Each copy adds its own "Invoice No. ...:" text line; keep only the first one
        if not IsFirst then begin
            SalesLine.SetRange(Type, SalesLine.Type::" ");
            SalesLine.DeleteAll(true);
        end;

        SalesLine.SetRange(Type, SalesLine.Type::Item);
        if ItemNo <> '' then
            SalesLine.SetRange("No.", ItemNo);
        ItemLineCount := SalesLine.Count();
        if ItemLineCount = 0 then
            Error('Item %1 could not be copied. It may already be fully returned.', ItemNo);
        if ((Quantity <> 0) or (SerialList.Count() > 0)) and (ItemLineCount > 1) then
            Error('Item %1 appears on %2 lines of %3. Add lineNo to pick one.', ItemNo, ItemLineCount, postedDocumentNo);

        SalesLine.FindSet(true);
        repeat
            // Return reason first: its default location (if any) must not override the one sent
            if ReturnReasonCode <> '' then
                SalesLine.Validate("Return Reason Code", ReturnReasonCode);
            if LineLocationCode <> '' then
                SalesLine.Validate("Location Code", LineLocationCode);

            if SerialList.Count() > 0 then begin
                // CHANGED: keep only the returned serials, then set Quantity and Return Qty. to Receive
                if SerialList.Count() > SalesLine.Quantity then
                    Error('%1 serial numbers sent but only %2 can be returned for item %3.', SerialList.Count(), SalesLine.Quantity, SalesLine."No.");
                KeepOnlyReturnedSerials(SalesLine, SerialList, TempKeptTracking);
                SalesLine.Validate(Quantity, SerialList.Count());
                SalesLine.Validate("Return Qty. to Receive", SerialList.Count());
                RestoreApplFromItemEntry(SalesLine, TempKeptTracking);
            end else
                if Quantity <> 0 then begin
                    if Quantity > SalesLine.Quantity then
                        Error('Return quantity %1 exceeds the returnable quantity %2 for item %3.', Quantity, SalesLine.Quantity, SalesLine."No.");
                    SalesLine.Validate("Return Qty. to Receive", Quantity);
                end;
            SalesLine.Modify(true);
        until SalesLine.Next() = 0;

        LineResult.Add('itemNo', SalesLine."No.");
        LineResult.Add('returnOrderLineNo', SalesLine."Line No.");
        LineResult.Add('quantity', SalesLine.Quantity);
        LineResult.Add('returnQtyToReceive', SalesLine."Return Qty. to Receive");
        LineResult.Add('returnReasonCode', SalesLine."Return Reason Code");
        LineResult.Add('locationCode', SalesLine."Location Code");
        if SerialList.Count() > 0 then
            LineResult.Add('serialNumbers', BuildSerialResult(SalesLine));
        exit(LineResult);
    end;

    // NEW: delete tracking for serials not sent, keep Appl.-from Item Entry on the others
    local procedure KeepOnlyReturnedSerials(SalesLine: Record "Sales Line"; SerialList: List of [Text]; var TempKeptTracking: Record "Reservation Entry" temporary)
    var
        ReservEntry: Record "Reservation Entry";
        Serial: Text;
    begin
        TempKeptTracking.Reset();
        TempKeptTracking.DeleteAll();

        // 1. Every serial sent must exist on the copied line
        foreach Serial in SerialList do begin
            SetTrackingFilters(ReservEntry, SalesLine);
            ReservEntry.SetRange("Serial No.", CopyStr(Serial, 1, MaxStrLen(ReservEntry."Serial No.")));
            if not ReservEntry.FindFirst() then
                Error('Serial No. %1 is not available to return for item %2 on the posted document.', Serial, SalesLine."No.");
        end;

        // 2. Delete the other serials, keep the sent ones
        SetTrackingFilters(ReservEntry, SalesLine);
        ReservEntry.SetFilter("Serial No.", '<>%1', '');
        if ReservEntry.FindSet(true) then
            repeat
                if IsSerialInList(SerialList, ReservEntry."Serial No.") then begin
                    if ReservEntry."Appl.-from Item Entry" = 0 then begin
                        ReservEntry."Appl.-from Item Entry" := FindOriginalSaleEntryNo(SalesLine, ReservEntry."Serial No.");
                        ReservEntry.Modify();
                    end;
                    TempKeptTracking := ReservEntry;
                    TempKeptTracking.Insert();
                end else
                    ReservEntry.Delete(true);
            until ReservEntry.Next() = 0;
    end;

    // NEW: after Quantity is changed, make sure Appl.-from Item Entry is still on the kept serials
    local procedure RestoreApplFromItemEntry(SalesLine: Record "Sales Line"; var TempKeptTracking: Record "Reservation Entry" temporary)
    var
        ReservEntry: Record "Reservation Entry";
    begin
        if TempKeptTracking.FindSet() then
            repeat
                if TempKeptTracking."Appl.-from Item Entry" <> 0 then begin
                    SetTrackingFilters(ReservEntry, SalesLine);
                    ReservEntry.SetRange("Serial No.", TempKeptTracking."Serial No.");
                    if ReservEntry.FindFirst() then
                        if ReservEntry."Appl.-from Item Entry" <> TempKeptTracking."Appl.-from Item Entry" then begin
                            ReservEntry."Appl.-from Item Entry" := TempKeptTracking."Appl.-from Item Entry";
                            ReservEntry.Modify();
                        end;
                end;
            until TempKeptTracking.Next() = 0;
    end;

    // NEW: fallback when the copy left Appl.-from Item Entry at 0. Finds the original sale entry of this serial
    local procedure FindOriginalSaleEntryNo(SalesLine: Record "Sales Line"; SerialNo: Code[50]): Integer
    var
        ItemLedgEntry: Record "Item Ledger Entry";
    begin
        ItemLedgEntry.SetRange("Item No.", SalesLine."No.");
        ItemLedgEntry.SetRange("Serial No.", SerialNo);
        ItemLedgEntry.SetRange("Entry Type", ItemLedgEntry."Entry Type"::Sale);
        ItemLedgEntry.SetRange(Positive, false);
        ItemLedgEntry.SetRange("Source Type", ItemLedgEntry."Source Type"::Customer);
        ItemLedgEntry.SetRange("Source No.", SalesLine."Sell-to Customer No.");
        ItemLedgEntry.SetFilter("Shipped Qty. Not Returned", '<0');
        if ItemLedgEntry.FindLast() then
            exit(ItemLedgEntry."Entry No.");
        exit(0);
    end;

    // NEW: shows the serials and their Appl.-from Item Entry in the response
    local procedure BuildSerialResult(SalesLine: Record "Sales Line"): JsonArray
    var
        ReservEntry: Record "Reservation Entry";
        SerialResult: JsonObject;
        SerialArray: JsonArray;
    begin
        SetTrackingFilters(ReservEntry, SalesLine);
        ReservEntry.SetFilter("Serial No.", '<>%1', '');
        if ReservEntry.FindSet() then
            repeat
                Clear(SerialResult);
                SerialResult.Add('serialNo', ReservEntry."Serial No.");
                SerialResult.Add('applFromItemEntry', ReservEntry."Appl.-from Item Entry");
                SerialArray.Add(SerialResult);
            until ReservEntry.Next() = 0;
        exit(SerialArray);
    end;

    local procedure SetTrackingFilters(var ReservEntry: Record "Reservation Entry"; SalesLine: Record "Sales Line")
    begin
        ReservEntry.Reset();
        ReservEntry.SetRange("Source Type", Database::"Sales Line");
        ReservEntry.SetRange("Source Subtype", SalesLine."Document Type".AsInteger());
        ReservEntry.SetRange("Source ID", SalesLine."Document No.");
        ReservEntry.SetRange("Source Ref. No.", SalesLine."Line No.");
    end;

    local procedure IsSerialInList(SerialList: List of [Text]; SerialNo: Text): Boolean
    var
        Serial: Text;
    begin
        foreach Serial in SerialList do
            if UpperCase(Serial) = UpperCase(SerialNo) then
                exit(true);
        exit(false);
    end;

    local procedure CheckNoDuplicateSerials(SerialList: List of [Text])
    var
        Seen: List of [Text];
        Serial: Text;
    begin
        foreach Serial in SerialList do begin
            if IsSerialInList(Seen, Serial) then
                Error('Serial No. %1 is sent more than once.', Serial);
            Seen.Add(Serial);
        end;
    end;

    local procedure GetTextList(JObj: JsonObject; KeyName: Text; var Result: List of [Text])
    var
        JTok: JsonToken;
        JItem: JsonToken;
        JArr: JsonArray;
    begin
        if JObj.Get(KeyName, JTok) then
            if JTok.IsArray() then begin
                JArr := JTok.AsArray();
                foreach JItem in JArr do
                    if JItem.IsValue() then
                        if not JItem.AsValue().IsNull() then
                            Result.Add(JItem.AsValue().AsText());
            end;
    end;

    local procedure CopyPostedLines(var SalesHeader: Record "Sales Header"; postedDocumentType: Text; postedDocumentNo: Code[20]; ItemNo: Code[20]; PostedLineNo: Integer; var NotCopied: Integer; var MissingLink: Boolean): Integer
    var
        SalesShptLine: Record "Sales Shipment Line";
        SalesInvLine: Record "Sales Invoice Line";
        SalesCrMemoLine: Record "Sales Cr.Memo Line";
        ReturnRcptLine: Record "Return Receipt Line";
        CopyDocMgt: Codeunit "Copy Document Mgt.";
        LinesFound: Integer;
    begin
        case LowerCase(postedDocumentType) of
            'posted shipment':
                begin
                    SalesShptLine.SetRange("Document No.", postedDocumentNo);
                    SalesShptLine.SetRange("Sell-to Customer No.", SalesHeader."Sell-to Customer No.");
                    if ItemNo <> '' then
                        SalesShptLine.SetRange("No.", ItemNo);
                    if PostedLineNo <> 0 then
                        SalesShptLine.SetRange("Line No.", PostedLineNo);
                    LinesFound := SalesShptLine.Count();
                    if LinesFound > 0 then
                        CopyDocMgt.CopySalesShptLinesToDoc(SalesHeader, SalesShptLine, NotCopied, MissingLink);
                end;
            'posted invoice':
                begin
                    SalesInvLine.SetRange("Document No.", postedDocumentNo);
                    SalesInvLine.SetRange("Sell-to Customer No.", SalesHeader."Sell-to Customer No.");
                    if ItemNo <> '' then
                        SalesInvLine.SetRange("No.", ItemNo);
                    if PostedLineNo <> 0 then
                        SalesInvLine.SetRange("Line No.", PostedLineNo);
                    LinesFound := SalesInvLine.Count();
                    if LinesFound > 0 then
                        CopyDocMgt.CopySalesInvLinesToDoc(SalesHeader, SalesInvLine, NotCopied, MissingLink);
                end;
            'posted credit memo':
                begin
                    SalesCrMemoLine.SetRange("Document No.", postedDocumentNo);
                    SalesCrMemoLine.SetRange("Sell-to Customer No.", SalesHeader."Sell-to Customer No.");
                    if ItemNo <> '' then
                        SalesCrMemoLine.SetRange("No.", ItemNo);
                    if PostedLineNo <> 0 then
                        SalesCrMemoLine.SetRange("Line No.", PostedLineNo);
                    LinesFound := SalesCrMemoLine.Count();
                    if LinesFound > 0 then
                        CopyDocMgt.CopySalesCrMemoLinesToDoc(SalesHeader, SalesCrMemoLine, NotCopied, MissingLink);
                end;
            'posted return receipt':
                begin
                    ReturnRcptLine.SetRange("Document No.", postedDocumentNo);
                    ReturnRcptLine.SetRange("Sell-to Customer No.", SalesHeader."Sell-to Customer No.");
                    if ItemNo <> '' then
                        ReturnRcptLine.SetRange("No.", ItemNo);
                    if PostedLineNo <> 0 then
                        ReturnRcptLine.SetRange("Line No.", PostedLineNo);
                    LinesFound := ReturnRcptLine.Count();
                    if LinesFound > 0 then
                        CopyDocMgt.CopySalesReturnRcptLinesToDoc(SalesHeader, ReturnRcptLine, NotCopied, MissingLink);
                end;
            else
                Error('postedDocumentType must be: Posted Shipment, Posted Invoice, Posted Credit Memo or Posted Return Receipt.');
        end;
        exit(LinesFound);
    end;

    local procedure GetText(JObj: JsonObject; KeyName: Text): Text
    var
        JTok: JsonToken;
    begin
        if JObj.Get(KeyName, JTok) then
            if JTok.IsValue() then
                if not JTok.AsValue().IsNull() then
                    exit(JTok.AsValue().AsText());
        exit('');
    end;

    local procedure GetDecimal(JObj: JsonObject; KeyName: Text): Decimal
    var
        JTok: JsonToken;
    begin
        if JObj.Get(KeyName, JTok) then
            if JTok.IsValue() then
                if not JTok.AsValue().IsNull() then
                    exit(JTok.AsValue().AsDecimal());
        exit(0);
    end;

    local procedure GetInteger(JObj: JsonObject; KeyName: Text): Integer
    var
        JTok: JsonToken;
    begin
        if JObj.Get(KeyName, JTok) then
            if JTok.IsValue() then
                if not JTok.AsValue().IsNull() then
                    exit(JTok.AsValue().AsInteger());
        exit(0);
    end;
}