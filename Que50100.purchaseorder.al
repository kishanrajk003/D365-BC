query 50100 purchaseorder
{
    Caption = 'purchaseorder';
    QueryType = Normal;
    
    elements
    {
        dataitem(PurchaseHeader; "Purchase Header")
        {
            column(ARcdNotInvExVATLCY; "A. Rcd. Not Inv. Ex. VAT (LCY)")
            {
            }
            column(Amount; Amount)
            {
            }
            column(AmountIncludingVAT; "Amount Including VAT")
            {
            }
            column(AmtRcdNotInvoicedLCY; "Amt. Rcd. Not Invoiced (LCY)")
            {
            }
            column(AppliestoDocNo; "Applies-to Doc. No.")
            {
            }
            column(AppliestoDocType; "Applies-to Doc. Type")
            {
            }
            column(AppliestoID; "Applies-to ID")
            {
            }
            column("Area"; "Area")
            {
            }
            column(AssignedUserID; "Assigned User ID")
            {
            }
            column(BalAccountNo; "Bal. Account No.")
            {
            }
            column(BalAccountType; "Bal. Account Type")
            {
            }
            column(BuyfromAddress; "Buy-from Address")
            {
            }
            column(BuyfromAddress2; "Buy-from Address 2")
            {
            }
            column(BuyfromCity; "Buy-from City")
            {
            }
            column(BuyfromContact; "Buy-from Contact")
            {
            }
            column(BuyfromContactNo; "Buy-from Contact No.")
            {
            }
            column(BuyfromCountryRegionCode; "Buy-from Country/Region Code")
            {
            }
            column(BuyfromCounty; "Buy-from County")
            {
            }
            column(BuyfromICPartnerCode; "Buy-from IC Partner Code")
            {
            }
            column(BuyfromPostCode; "Buy-from Post Code")
            {
            }
            column(BuyfromVendorName; "Buy-from Vendor Name")
            {
            }
            column(BuyfromVendorName2; "Buy-from Vendor Name 2")
            {
            }
            column(BuyfromVendorNo; "Buy-from Vendor No.")
            {
            }
            column(BuyfromVendorTemplCode; "Buy-from Vendor Templ. Code")
            {
            }
            column(CampaignNo; "Campaign No.")
            {
            }
            column(Comment; Comment)
            {
            }
            column(CompletelyReceived; "Completely Received")
            {
            }
            column(CompressPrepayment; "Compress Prepayment")
            {
            }
            column(Correction; Correction)
            {
            }
            column(CreditorNo; "Creditor No.")
            {
            }
            column(CurrencyCode; "Currency Code")
            {
            }
            column(CurrencyFactor; "Currency Factor")
            {
            }
            column(DimensionSetID; "Dimension Set ID")
            {
            }
            column(DocAmountInclVAT; "Doc. Amount Incl. VAT")
            {
            }
            column(DocAmountVAT; "Doc. Amount VAT")
            {
            }
            column(DocNoOccurrence; "Doc. No. Occurrence")
            {
            }
            column(DocumentDate; "Document Date")
            {
            }
            column(DocumentType; "Document Type")
            {
            }
            column(DueDate; "Due Date")
            {
            }
            column(EntryPoint; "Entry Point")
            {
            }
            column(ExpectedReceiptDate; "Expected Receipt Date")
            {
            }
            column(FormatRegion; "Format Region")
            {
            }
            column(GenBusPostingGroup; "Gen. Bus. Posting Group")
            {
            }
            column(ICDirection; "IC Direction")
            {
            }
            column(ICReferenceDocumentNo; "IC Reference Document No.")
            {
            }
            column(ICStatus; "IC Status")
            {
            }
            column(InboundWhseHandlingTime; "Inbound Whse. Handling Time")
            {
            }
            column(IncomingDocumentEntryNo; "Incoming Document Entry No.")
            {
            }
            column(Invoice; Invoice)
            {
            }
            column(InvoiceDiscCode; "Invoice Disc. Code")
            {
            }
            column(InvoiceDiscountAmount; "Invoice Discount Amount")
            {
            }
            column(InvoiceDiscountCalculation; "Invoice Discount Calculation")
            {
            }
            column(InvoiceDiscountValue; "Invoice Discount Value")
            {
            }
            column(InvoiceReceivedDate; "Invoice Received Date")
            {
            }
            column(JobQueueEntryID; "Job Queue Entry ID")
            {
            }
            column(JobQueueStatus; "Job Queue Status")
            {
            }
            column(JournalTemplName; "Journal Templ. Name")
            {
            }
            column(LanguageCode; "Language Code")
            {
            }
            column(LastPostingNo; "Last Posting No.")
            {
            }
            column(LastPrepaymentNo; "Last Prepayment No.")
            {
            }
            column(LastPrepmtCrMemoNo; "Last Prepmt. Cr. Memo No.")
            {
            }
            column(LastReceivingNo; "Last Receiving No.")
            {
            }
            column(LastReturnShipmentNo; "Last Return Shipment No.")
            {
            }
            column(LeadTimeCalculation; "Lead Time Calculation")
            {
            }
            column(LocationCode; "Location Code")
            {
            }
            column(No; "No.")
            {
            }
            column(NoPrinted; "No. Printed")
            {
            }
            column(NoSeries; "No. Series")
            {
            }
            column(NoofArchivedVersions; "No. of Archived Versions")
            {
            }
            column(OnHold; "On Hold")
            {
            }
            column(OrderAddressCode; "Order Address Code")
            {
            }
            column(OrderClass; "Order Class")
            {
            }
            column(OrderDate; "Order Date")
            {
            }
            column(PartiallyInvoiced; "Partially Invoiced")
            {
            }
            column(PaytoAddress; "Pay-to Address")
            {
            }
            column(PaytoAddress2; "Pay-to Address 2")
            {
            }
            column(PaytoCity; "Pay-to City")
            {
            }
            column(PaytoContact; "Pay-to Contact")
            {
            }
            column(PaytoContactNo; "Pay-to Contact No.")
            {
            }
            column(PaytoCountryRegionCode; "Pay-to Country/Region Code")
            {
            }
            column(PaytoCounty; "Pay-to County")
            {
            }
            column(PaytoICPartnerCode; "Pay-to IC Partner Code")
            {
            }
            column(PaytoName; "Pay-to Name")
            {
            }
            column(PaytoName2; "Pay-to Name 2")
            {
            }
            column(PaytoPostCode; "Pay-to Post Code")
            {
            }
            column(PaytoVendorNo; "Pay-to Vendor No.")
            {
            }
            column(PaytoVendorTemplCode; "Pay-to Vendor Templ. Code")
            {
            }
            column(PaymentDiscount; "Payment Discount %")
            {
            }
            column(PaymentMethodCode; "Payment Method Code")
            {
            }
            column(PaymentReference; "Payment Reference")
            {
            }
            column(PaymentTermsCode; "Payment Terms Code")
            {
            }
            column(PendingApprovals; "Pending Approvals")
            {
            }
            column(PmtDiscountDate; "Pmt. Discount Date")
            {
            }
            column(PostingDate; "Posting Date")
            {
            }
            column(PostingDescription; "Posting Description")
            {
            }
            column(PostingNo; "Posting No.")
            {
            }
            column(PostingNoSeries; "Posting No. Series")
            {
            }
            column(PostingfromWhseRef; "Posting from Whse. Ref.")
            {
            }
            column(Prepayment; "Prepayment %")
            {
            }
            column(PrepaymentDueDate; "Prepayment Due Date")
            {
            }
            column(PrepaymentNo; "Prepayment No.")
            {
            }
            column(PrepaymentNoSeries; "Prepayment No. Series")
            {
            }
            column(PrepmtCrMemoNo; "Prepmt. Cr. Memo No.")
            {
            }
            column(PrepmtCrMemoNoSeries; "Prepmt. Cr. Memo No. Series")
            {
            }
            column(PrepmtPaymentDiscount; "Prepmt. Payment Discount %")
            {
            }
            column(PrepmtPaymentTermsCode; "Prepmt. Payment Terms Code")
            {
            }
            column(PrepmtPmtDiscountDate; "Prepmt. Pmt. Discount Date")
            {
            }
            column(PrepmtPostingDescription; "Prepmt. Posting Description")
            {
            }
            column(PriceCalculationMethod; "Price Calculation Method")
            {
            }
            column(PricesIncludingVAT; "Prices Including VAT")
            {
            }
            column(PrintPostedDocuments; "Print Posted Documents")
            {
            }
            column(PromisedReceiptDate; "Promised Receipt Date")
            {
            }
            column(PurchaserCode; "Purchaser Code")
            {
            }
            column(QuoteNo; "Quote No.")
            {
            }
            column(ReasonCode; "Reason Code")
            {
            }
            column(RecalculateInvoiceDisc; "Recalculate Invoice Disc.")
            {
            }
            column(ReceiptonInvoice; "Receipt on Invoice")
            {
            }
            column(Receive; Receive)
            {
            }
            column(ReceivedNotInvoiced; "Received Not Invoiced")
            {
            }
            column(ReceivingNo; "Receiving No.")
            {
            }
            column(ReceivingNoSeries; "Receiving No. Series")
            {
            }
            column(RemittoCode; "Remit-to Code")
            {
            }
            column(RequestedReceiptDate; "Requested Receipt Date")
            {
            }
            column(ResponsibilityCenter; "Responsibility Center")
            {
            }
            column(ReturnShipmentNo; "Return Shipment No.")
            {
            }
            column(ReturnShipmentNoSeries; "Return Shipment No. Series")
            {
            }
            column(SelfBillingInvoice; "Self-Billing Invoice")
            {
            }
            column(SelltoCustomerNo; "Sell-to Customer No.")
            {
            }
            column(SendICDocument; "Send IC Document")
            {
            }
            column(Ship; Ship)
            {
            }
            column(ShiptoAddress; "Ship-to Address")
            {
            }
            column(ShiptoAddress2; "Ship-to Address 2")
            {
            }
            column(ShiptoCity; "Ship-to City")
            {
            }
            column(ShiptoCode; "Ship-to Code")
            {
            }
            column(ShiptoContact; "Ship-to Contact")
            {
            }
            column(ShiptoCountryRegionCode; "Ship-to Country/Region Code")
            {
            }
            column(ShiptoCounty; "Ship-to County")
            {
            }
            column(ShiptoName; "Ship-to Name")
            {
            }
            column(ShiptoName2; "Ship-to Name 2")
            {
            }
            column(ShiptoPhoneNo; "Ship-to Phone No.")
            {
            }
            column(ShiptoPostCode; "Ship-to Post Code")
            {
            }
            column(ShipmentMethodCode; "Shipment Method Code")
            {
            }
            column(ShortcutDimension1Code; "Shortcut Dimension 1 Code")
            {
            }
            column(ShortcutDimension2Code; "Shortcut Dimension 2 Code")
            {
            }
            column(SpendRequestClose; "Spend Request Close")
            {
            }
            column(SpendRequestNo; "Spend Request No.")
            {
            }
            column(Status; Status)
            {
            }
            column(SystemCreatedAt; SystemCreatedAt)
            {
            }
            column(SystemCreatedBy; SystemCreatedBy)
            {
            }
            column(SystemId; SystemId)
            {
            }
            column(SystemModifiedAt; SystemModifiedAt)
            {
            }
            column(SystemModifiedBy; SystemModifiedBy)
            {
            }
            column(TaxAreaCode; "Tax Area Code")
            {
            }
            column(TaxLiable; "Tax Liable")
            {
            }
            column(TransactionSpecification; "Transaction Specification")
            {
            }
            column("TransactionType"; "Transaction Type")
            {
            }
            column(TransportMethod; "Transport Method")
            {
            }
            column(VATBaseDiscount; "VAT Base Discount %")
            {
            }
            column(VATBusPostingGroup; "VAT Bus. Posting Group")
            {
            }
            column(VATCountryRegionCode; "VAT Country/Region Code")
            {
            }
            column(VATRegistrationNo; "VAT Registration No.")
            {
            }
            column(VATReportingDate; "VAT Reporting Date")
            {
            }
            column(VendorAuthorizationNo; "Vendor Authorization No.")
            {
            }
            column(VendorCrMemoNo; "Vendor Cr. Memo No.")
            {
            }
            column(VendorInvoiceNo; "Vendor Invoice No.")
            {
            }
            column(VendorOrderNo; "Vendor Order No.")
            {
            }
            column(VendorPostingGroup; "Vendor Posting Group")
            {
            }
            column(VendorShipmentNo; "Vendor Shipment No.")
            {
            }
            column(YourReference; "Your Reference")
            {
            }
        }
    }
    
    trigger OnBeforeOpen()
    begin
    
    end;
}
