codeunit 50105 "TMS Sales Order Webhook"
{
    TableNo = "Sales Header";

    // Manual sync: runs only when the "Sync to Odoo" button on the Sales Order page
    // calls this codeunit with the order. No automatic triggers.

    trigger OnRun()
    begin
        // Safety check: the order must still exist
        if not Rec.Get(Rec."Document Type", Rec."No.") then
            exit;

        SendWebhook(Rec);
    end;

    local procedure SendWebhook(SalesHeader: Record "Sales Header")
    var
        SalesLine: Record "Sales Line";
        Client: HttpClient;
        Content: HttpContent;
        Headers: HttpHeaders;
        Response: HttpResponseMessage;
        JsonObject: JsonObject;
        LinesArray: JsonArray;
        JsonText: Text;
    begin
        SalesHeader.CalcFields(Amount, "Amount Including VAT", "Invoice Discount Amount", "Completely Shipped");

        // ---- Header payload ----
        JsonObject.Add('systemId', GuidText(SalesHeader.SystemId));
        JsonObject.Add('documentType', Format(SalesHeader."Document Type", 0, 9));
        JsonObject.Add('number', SalesHeader."No.");
        JsonObject.Add('externalDocumentNumber', SalesHeader."External Document No.");
        JsonObject.Add('yourReference', SalesHeader."Your Reference");
        JsonObject.Add('status', Format(SalesHeader.Status, 0, 9));
        JsonObject.Add('workDescription', SalesHeader.GetWorkDescription());
        JsonObject.Add('quoteNumber', SalesHeader."Quote No.");

        // Dates
        JsonObject.Add('orderDate', DateText(SalesHeader."Order Date"));
        JsonObject.Add('postingDate', DateText(SalesHeader."Posting Date"));
        JsonObject.Add('documentDate', DateText(SalesHeader."Document Date"));
        JsonObject.Add('dueDate', DateText(SalesHeader."Due Date"));
        JsonObject.Add('requestedDeliveryDate', DateText(SalesHeader."Requested Delivery Date"));
        JsonObject.Add('promisedDeliveryDate', DateText(SalesHeader."Promised Delivery Date"));
        JsonObject.Add('shipmentDate', DateText(SalesHeader."Shipment Date"));
        JsonObject.Add('paymentDiscountDate', DateText(SalesHeader."Pmt. Discount Date"));

        // Sell-to
        JsonObject.Add('customerNumber', SalesHeader."Sell-to Customer No.");
        JsonObject.Add('customerName', SalesHeader."Sell-to Customer Name");
        JsonObject.Add('customerName2', SalesHeader."Sell-to Customer Name 2");
        JsonObject.Add('sellToAddressLine1', SalesHeader."Sell-to Address");
        JsonObject.Add('sellToAddressLine2', SalesHeader."Sell-to Address 2");
        JsonObject.Add('sellToCity', SalesHeader."Sell-to City");
        JsonObject.Add('sellToState', SalesHeader."Sell-to County");
        JsonObject.Add('sellToPostCode', SalesHeader."Sell-to Post Code");
        JsonObject.Add('sellToCountryLetterCode', GetCountryLetterCode(SalesHeader."Sell-to Country/Region Code"));
        JsonObject.Add('sellToContactNumber', SalesHeader."Sell-to Contact No.");
        JsonObject.Add('sellToContact', SalesHeader."Sell-to Contact");
        JsonObject.Add('sellToPhoneNumber', SalesHeader."Sell-to Phone No.");
        JsonObject.Add('sellToEmail', SalesHeader."Sell-to E-Mail");

        // Bill-to
        JsonObject.Add('billToCustomerNumber', SalesHeader."Bill-to Customer No.");
        JsonObject.Add('billToName', SalesHeader."Bill-to Name");
        JsonObject.Add('billToName2', SalesHeader."Bill-to Name 2");
        JsonObject.Add('billToAddressLine1', SalesHeader."Bill-to Address");
        JsonObject.Add('billToAddressLine2', SalesHeader."Bill-to Address 2");
        JsonObject.Add('billToCity', SalesHeader."Bill-to City");
        JsonObject.Add('billToState', SalesHeader."Bill-to County");
        JsonObject.Add('billToPostCode', SalesHeader."Bill-to Post Code");
        JsonObject.Add('billToCountryLetterCode', GetCountryLetterCode(SalesHeader."Bill-to Country/Region Code"));
        JsonObject.Add('billToContact', SalesHeader."Bill-to Contact");

        // Ship-to
        JsonObject.Add('shipToCode', SalesHeader."Ship-to Code");
        JsonObject.Add('shipToName', SalesHeader."Ship-to Name");
        JsonObject.Add('shipToName2', SalesHeader."Ship-to Name 2");
        JsonObject.Add('shipToAddressLine1', SalesHeader."Ship-to Address");
        JsonObject.Add('shipToAddressLine2', SalesHeader."Ship-to Address 2");
        JsonObject.Add('shipToCity', SalesHeader."Ship-to City");
        JsonObject.Add('shipToState', SalesHeader."Ship-to County");
        JsonObject.Add('shipToPostCode', SalesHeader."Ship-to Post Code");
        JsonObject.Add('shipToCountryLetterCode', GetCountryLetterCode(SalesHeader."Ship-to Country/Region Code"));
        JsonObject.Add('shipToContact', SalesHeader."Ship-to Contact");

        // Terms, currency, posting groups
        JsonObject.Add('currencyCode', SalesHeader."Currency Code");
        JsonObject.Add('currencyFactor', SalesHeader."Currency Factor");
        JsonObject.Add('pricesIncludingVAT', SalesHeader."Prices Including VAT");
        JsonObject.Add('paymentTermsCode', SalesHeader."Payment Terms Code");
        JsonObject.Add('paymentMethodCode', SalesHeader."Payment Method Code");
        JsonObject.Add('paymentDiscountPercent', SalesHeader."Payment Discount %");
        JsonObject.Add('shipmentMethodCode', SalesHeader."Shipment Method Code");
        JsonObject.Add('shippingAdvice', Format(SalesHeader."Shipping Advice", 0, 9));
        JsonObject.Add('locationCode', SalesHeader."Location Code");
        JsonObject.Add('salespersonCode', SalesHeader."Salesperson Code");
        JsonObject.Add('responsibilityCenter', SalesHeader."Responsibility Center");
        JsonObject.Add('languageCode', SalesHeader."Language Code");
        JsonObject.Add('campaignNumber', SalesHeader."Campaign No.");
        JsonObject.Add('assignedUserId', SalesHeader."Assigned User ID");
        JsonObject.Add('customerPostingGroup', SalesHeader."Customer Posting Group");
        JsonObject.Add('genBusPostingGroup', SalesHeader."Gen. Bus. Posting Group");
        JsonObject.Add('vatBusPostingGroup', SalesHeader."VAT Bus. Posting Group");
        JsonObject.Add('taxAreaCode', SalesHeader."Tax Area Code");
        JsonObject.Add('customerPriceGroup', SalesHeader."Customer Price Group");
        JsonObject.Add('customerDiscountGroup', SalesHeader."Customer Disc. Group");
        JsonObject.Add('shortcutDimension1Code', SalesHeader."Shortcut Dimension 1 Code");
        JsonObject.Add('shortcutDimension2Code', SalesHeader."Shortcut Dimension 2 Code");
        JsonObject.Add('dimensionSetId', SalesHeader."Dimension Set ID");

        // Totals
        JsonObject.Add('invoiceDiscountAmount', SalesHeader."Invoice Discount Amount");
        JsonObject.Add('totalAmountExcludingTax', SalesHeader.Amount);
        JsonObject.Add('totalAmountIncludingTax', SalesHeader."Amount Including VAT");
        JsonObject.Add('totalTaxAmount', SalesHeader."Amount Including VAT" - SalesHeader.Amount);

        // Shipping status (per-line shipped / invoiced quantities are in the lines)
        JsonObject.Add('completelyShipped', SalesHeader."Completely Shipped");

        // Audit
        JsonObject.Add('createdAt', Format(SalesHeader.SystemCreatedAt, 0, 9));
        JsonObject.Add('lastModifiedAt', Format(SalesHeader.SystemModifiedAt, 0, 9));

        // ---- Lines ----
        SalesLine.SetRange("Document Type", SalesHeader."Document Type");
        SalesLine.SetRange("Document No.", SalesHeader."No.");
        if SalesLine.FindSet() then
            repeat
                LinesArray.Add(BuildLine(SalesLine));
            until SalesLine.Next() = 0;
        JsonObject.Add('salesOrderLines', LinesArray);

        JsonObject.WriteTo(JsonText);

        // Write JSON to content
        Content.WriteFrom(JsonText);

        Content.GetHeaders(Headers);
        Headers.Clear();
        Headers.Add('Content-Type', 'application/json');

        // Authentication: shared secret configured in Odoo (TMS / BC Sync -> Configuration)
        Client.DefaultRequestHeaders.Add('X-BC-Webhook-Secret', 'test');

        // Odoo uses this to ignore duplicates
        Client.DefaultRequestHeaders.Add('X-Idempotency-Key',
            GuidText(SalesHeader.SystemId) + '-' + Format(CurrentDateTime(), 0, '<Year4><Month,2><Day,2><Hours24,2><Minutes,2><Seconds,2>'));

        // Change this line to the public HTTPS URL when it is ready
        if not Client.Post('http://103.79.222.11:8084/api/v1/bc/webhook/sales-orders', Content, Response) then
            Error(GetLastErrorText());

        // Shows an error message if Odoo rejects it.
        if not Response.IsSuccessStatusCode() then
            Error('Odoo returned HTTP %1', Response.HttpStatusCode());
    end;

    local procedure BuildLine(SalesLine: Record "Sales Line") Obj: JsonObject
    begin
        Obj.Add('systemId', GuidText(SalesLine.SystemId));
        Obj.Add('documentNumber', SalesLine."Document No.");
        Obj.Add('sequence', SalesLine."Line No.");
        Obj.Add('lineType', Format(SalesLine.Type, 0, 9));
        Obj.Add('lineObjectNumber', SalesLine."No.");
        Obj.Add('itemReferenceNumber', SalesLine."Item Reference No.");
        Obj.Add('description', SalesLine.Description);
        Obj.Add('description2', SalesLine."Description 2");
        Obj.Add('variantCode', SalesLine."Variant Code");
        Obj.Add('locationCode', SalesLine."Location Code");
        Obj.Add('binCode', SalesLine."Bin Code");

        // Quantities
        Obj.Add('unitOfMeasureCode', SalesLine."Unit of Measure Code");
        Obj.Add('quantity', SalesLine.Quantity);
        Obj.Add('outstandingQuantity', SalesLine."Outstanding Quantity");
        Obj.Add('quantityToShip', SalesLine."Qty. to Ship");
        Obj.Add('quantityShipped', SalesLine."Quantity Shipped");
        Obj.Add('quantityToInvoice', SalesLine."Qty. to Invoice");
        Obj.Add('quantityInvoiced', SalesLine."Quantity Invoiced");

        // Prices and amounts
        Obj.Add('unitPrice', SalesLine."Unit Price");
        Obj.Add('unitCostLCY', SalesLine."Unit Cost (LCY)");
        Obj.Add('discountPercent', SalesLine."Line Discount %");
        Obj.Add('discountAmount', SalesLine."Line Discount Amount");
        Obj.Add('invoiceDiscountAmount', SalesLine."Inv. Discount Amount");
        Obj.Add('allowInvoiceDiscount', SalesLine."Allow Invoice Disc.");
        Obj.Add('netAmount', SalesLine.Amount);
        Obj.Add('netAmountIncludingTax', SalesLine."Amount Including VAT");
        Obj.Add('lineAmount', SalesLine."Line Amount");
        Obj.Add('taxPercent', SalesLine."VAT %");
        Obj.Add('vatBaseAmount', SalesLine."VAT Base Amount");
        Obj.Add('taxGroupCode', SalesLine."Tax Group Code");

        // Posting groups
        Obj.Add('genProdPostingGroup', SalesLine."Gen. Prod. Posting Group");
        Obj.Add('genBusPostingGroup', SalesLine."Gen. Bus. Posting Group");
        Obj.Add('vatProdPostingGroup', SalesLine."VAT Prod. Posting Group");
        Obj.Add('vatBusPostingGroup', SalesLine."VAT Bus. Posting Group");

        // Dates
        Obj.Add('shipmentDate', DateText(SalesLine."Shipment Date"));
        Obj.Add('requestedDeliveryDate', DateText(SalesLine."Requested Delivery Date"));
        Obj.Add('promisedDeliveryDate', DateText(SalesLine."Promised Delivery Date"));
        Obj.Add('plannedDeliveryDate', DateText(SalesLine."Planned Delivery Date"));

        // Other
        Obj.Add('dropShipment', SalesLine."Drop Shipment");
        Obj.Add('shortcutDimension1Code', SalesLine."Shortcut Dimension 1 Code");
        Obj.Add('shortcutDimension2Code', SalesLine."Shortcut Dimension 2 Code");
        Obj.Add('dimensionSetId', SalesLine."Dimension Set ID");
        Obj.Add('lastModifiedAt', Format(SalesLine.SystemModifiedAt, 0, 9));
    end;

    // ---------------------------------------------------------------
    // Helpers
    // ---------------------------------------------------------------

    local procedure GuidText(Id: Guid): Text
    begin
        exit(LowerCase(Format(Id, 0, 4)));
    end;

    // ISO date (YYYY-MM-DD), empty text when the date is blank
    local procedure DateText(Value: Date): Text
    begin
        if Value = 0D then
            exit('');
        exit(Format(Value, 0, 9));
    end;

    // Odoo wants the 2-letter code (AE). Uses the ISO Code of the country if it is filled in.
    local procedure GetCountryLetterCode(CountryCode: Code[10]): Text
    var
        CountryRegion: Record "Country/Region";
    begin
        if CountryCode = '' then
            exit('');
        if CountryRegion.Get(CountryCode) then
            if CountryRegion."ISO Code" <> '' then
                exit(CountryRegion."ISO Code");
        exit(CountryCode);
    end;
}
