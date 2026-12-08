codeunit 50141 "Return Order Reverse API"
{
    // Creates a sales return order and copies lines from a posted document in one call
    [ServiceEnabled]
    procedure CreateReturnOrderFromPosted(customerNo: Code[20]; externalDocumentNo: Text; postedDocumentType: Text; postedDocumentNo: Code[20]; itemNo: Code[20]; lineNos: Text; quantity: Decimal; returnReasonCode: Code[10]; locationCode: Code[10]): Text
    var
        SalesHeader: Record "Sales Header";
    begin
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

        exit(GetPostedDocumentLines(SalesHeader."No.", postedDocumentType, postedDocumentNo, itemNo, lineNos, quantity, returnReasonCode, locationCode));
    end;

    // Same as the "Get Posted Document Lines to Reverse" action on an existing return order
    // quantity: 0 = keep full returnable quantity; > 0 = set this quantity on the copied item line
    // returnReasonCode / locationCode: '' = keep what was copied; otherwise set on all copied item lines
    [ServiceEnabled]
    procedure GetPostedDocumentLines(returnOrderNo: Code[20]; postedDocumentType: Text; postedDocumentNo: Code[20]; itemNo: Code[20]; lineNos: Text; quantity: Decimal; returnReasonCode: Code[10]; locationCode: Code[10]): Text
    var
        SalesHeader: Record "Sales Header";
        SalesLine: Record "Sales Line";
        SalesShptLine: Record "Sales Shipment Line";
        SalesInvLine: Record "Sales Invoice Line";
        SalesCrMemoLine: Record "Sales Cr.Memo Line";
        ReturnRcptLine: Record "Return Receipt Line";
        ReturnReason: Record "Return Reason";
        Location: Record Location;
        ReleaseSalesDocument: Codeunit "Release Sales Document";
        CopyDocMgt: Codeunit "Copy Document Mgt.";
        Result: JsonObject;
        ResultText: Text;
        LineFilter: Text;
        LinesFound: Integer;
        LinesNotCopied: Integer;
        LastLineNo: Integer;
        MissingExCostRevLink: Boolean;
    begin
        if not SalesHeader.Get(SalesHeader."Document Type"::"Return Order", returnOrderNo) then
            Error('Sales return order %1 was not found.', returnOrderNo);

        // Check codes up front so we fail before copying anything
        if quantity < 0 then
            Error('quantity cannot be negative.');
        if (returnReasonCode <> '') and not ReturnReason.Get(returnReasonCode) then
            Error('Return Reason Code %1 does not exist.', returnReasonCode);
        if (locationCode <> '') and not Location.Get(locationCode) then
            Error('Location Code %1 does not exist.', locationCode);

        if SalesHeader.Status = SalesHeader.Status::Released then
            ReleaseSalesDocument.PerformManualReopen(SalesHeader);

        // Optional filters: itemNo = only that item, lineNos = "10000,20000" only those lines
        LineFilter := ConvertStr(lineNos, ',', '|');

        // Remember the last existing line so we can find the newly copied lines afterwards
        SalesLine.SetRange("Document Type", SalesHeader."Document Type");
        SalesLine.SetRange("Document No.", SalesHeader."No.");
        if SalesLine.FindLast() then
            LastLineNo := SalesLine."Line No.";

        case LowerCase(postedDocumentType) of
            'posted shipment':
                begin
                    SalesShptLine.SetRange("Document No.", postedDocumentNo);
                    SalesShptLine.SetRange("Sell-to Customer No.", SalesHeader."Sell-to Customer No.");
                    if itemNo <> '' then
                        SalesShptLine.SetRange("No.", itemNo);
                    if LineFilter <> '' then
                        SalesShptLine.SetFilter("Line No.", LineFilter);
                    LinesFound := SalesShptLine.Count();
                    if LinesFound > 0 then
                        CopyDocMgt.CopySalesShptLinesToDoc(SalesHeader, SalesShptLine, LinesNotCopied, MissingExCostRevLink);
                end;
            'posted invoice':
                begin
                    SalesInvLine.SetRange("Document No.", postedDocumentNo);
                    SalesInvLine.SetRange("Sell-to Customer No.", SalesHeader."Sell-to Customer No.");
                    if itemNo <> '' then
                        SalesInvLine.SetRange("No.", itemNo);
                    if LineFilter <> '' then
                        SalesInvLine.SetFilter("Line No.", LineFilter);
                    LinesFound := SalesInvLine.Count();
                    if LinesFound > 0 then
                        CopyDocMgt.CopySalesInvLinesToDoc(SalesHeader, SalesInvLine, LinesNotCopied, MissingExCostRevLink);
                end;
            'posted credit memo':
                begin
                    SalesCrMemoLine.SetRange("Document No.", postedDocumentNo);
                    SalesCrMemoLine.SetRange("Sell-to Customer No.", SalesHeader."Sell-to Customer No.");
                    if itemNo <> '' then
                        SalesCrMemoLine.SetRange("No.", itemNo);
                    if LineFilter <> '' then
                        SalesCrMemoLine.SetFilter("Line No.", LineFilter);
                    LinesFound := SalesCrMemoLine.Count();
                    if LinesFound > 0 then
                        CopyDocMgt.CopySalesCrMemoLinesToDoc(SalesHeader, SalesCrMemoLine, LinesNotCopied, MissingExCostRevLink);
                end;
            'posted return receipt':
                begin
                    ReturnRcptLine.SetRange("Document No.", postedDocumentNo);
                    ReturnRcptLine.SetRange("Sell-to Customer No.", SalesHeader."Sell-to Customer No.");
                    if itemNo <> '' then
                        ReturnRcptLine.SetRange("No.", itemNo);
                    if LineFilter <> '' then
                        ReturnRcptLine.SetFilter("Line No.", LineFilter);
                    LinesFound := ReturnRcptLine.Count();
                    if LinesFound > 0 then
                        CopyDocMgt.CopySalesReturnRcptLinesToDoc(SalesHeader, ReturnRcptLine, LinesNotCopied, MissingExCostRevLink);
                end;
            else
                Error('postedDocumentType must be: Posted Shipment, Posted Invoice, Posted Credit Memo or Posted Return Receipt.');
        end;

        if LinesFound = 0 then
            Error('No lines found in %1 %2 for customer %3.', postedDocumentType, postedDocumentNo, SalesHeader."Sell-to Customer No.");

        ApplyLineValues(SalesHeader, LastLineNo, itemNo, quantity, returnReasonCode, locationCode);

        Result.Add('returnOrderNo', returnOrderNo);
        Result.Add('postedDocumentType', postedDocumentType);
        Result.Add('postedDocumentNo', postedDocumentNo);
        Result.Add('linesFound', LinesFound);
        Result.Add('linesNotCopied', LinesNotCopied);
        Result.Add('missingCostReversalLink', MissingExCostRevLink);
        Result.Add('quantity', quantity);
        Result.Add('returnReasonCode', returnReasonCode);
        Result.Add('locationCode', locationCode);
        Result.WriteTo(ResultText);
        exit(ResultText);
    end;

    local procedure ApplyLineValues(SalesHeader: Record "Sales Header"; FromLineNo: Integer; itemNo: Code[20]; quantity: Decimal; returnReasonCode: Code[10]; locationCode: Code[10])
    var
        SalesLine: Record "Sales Line";
        ItemLineCount: Integer;
    begin
        if (quantity = 0) and (returnReasonCode = '') and (locationCode = '') then
            exit;

        // Only the item lines copied in this call (skips the "Invoice No. ...:" text lines)
        SalesLine.SetRange("Document Type", SalesHeader."Document Type");
        SalesLine.SetRange("Document No.", SalesHeader."No.");
        SalesLine.SetFilter("Line No.", '>%1', FromLineNo);
        SalesLine.SetRange(Type, SalesLine.Type::Item);
        if itemNo <> '' then
            SalesLine.SetRange("No.", itemNo);

        ItemLineCount := SalesLine.Count();
        if ItemLineCount = 0 then
            Error('No item lines were copied, so quantity, return reason or location cannot be applied.');
        if (quantity <> 0) and (ItemLineCount > 1) then
            Error('quantity applies to one line, but %1 item lines were copied. Use itemNo or lineNos to pick one.', ItemLineCount);

        SalesLine.FindSet(true);
        repeat
            // Return reason first: its default location (if any) must not override the one sent
            if returnReasonCode <> '' then
                SalesLine.Validate("Return Reason Code", returnReasonCode);
            if locationCode <> '' then
                SalesLine.Validate("Location Code", locationCode);
            if quantity <> 0 then begin
                if quantity > SalesLine.Quantity then
                    Error('Return quantity %1 exceeds the returnable quantity %2 for item %3.', quantity, SalesLine.Quantity, SalesLine."No.");
                SalesLine.Validate(Quantity, quantity);
            end;
            SalesLine.Modify(true);
        until SalesLine.Next() = 0;
    end;
}