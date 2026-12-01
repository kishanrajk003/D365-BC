query 50102 vendor
{
    Caption = 'vendor';
    QueryType = Normal;

    elements
    {
        dataitem(Vendor; Vendor)
        {
            column(No; "No.")
            {
            }
            column(Name; Name)
            {
            }
            column(Name2; "Name 2")
            {
            }
            column(SearchName; "Search Name")
            {
            }
            column(Address; Address)
            {
            }
            column(Address2; "Address 2")
            {
            }
            column(City; City)
            {
            }
            column(County; County)
            {
            }
            column(PostCode; "Post Code")
            {
            }
            column(CountryRegionCode; "Country/Region Code")
            {
            }
            column(Contact; Contact)
            {
            }
            column(PhoneNo; "Phone No.")
            {
            }
            column(MobilePhoneNo; "Mobile Phone No.")
            {
            }
            column(FaxNo; "Fax No.")
            {
            }
            column(EMail; "E-Mail")
            {
            }
            column(HomePage; "Home Page")
            {
            }
            column(LanguageCode; "Language Code")
            {
            }
            column(FormatRegion; "Format Region")
            {
            }
            column(CurrencyCode; "Currency Code")
            {
            }
            column(VendorPostingGroup; "Vendor Posting Group")
            {
            }
            column(GenBusPostingGroup; "Gen. Bus. Posting Group")
            {
            }
            column(VATBusPostingGroup; "VAT Bus. Posting Group")
            {
            }
            column(VATRegistrationNo; "VAT Registration No.")
            {
            }
            column(RegistrationNumber; "Registration Number")
            {
            }
            column(ValidateEUVatRegNo; "Validate EU Vat Reg. No.")
            {
            }
            column(GLN; GLN)
            {
            }
            column(PaymentTermsCode; "Payment Terms Code")
            {
            }
            column(PaymentMethodCode; "Payment Method Code")
            {
            }
            column(ApplicationMethod; "Application Method")
            {
            }
            column(PreferredBankAccountCode; "Preferred Bank Account Code")
            {
            }
            column(PayToVendorNo; "Pay-to Vendor No.")
            {
            }
            column(PurchaserCode; "Purchaser Code")
            {
            }
            column(ShipmentMethodCode; "Shipment Method Code")
            {
            }
            column(ShippingAgentCode; "Shipping Agent Code")
            {
            }
            column(LocationCode; "Location Code")
            {
            }
            column(LeadTimeCalculation; "Lead Time Calculation")
            {
            }
            column(ResponsibilityCenter; "Responsibility Center")
            {
            }
            column(GlobalDimension1Code; "Global Dimension 1 Code")
            {
            }
            column(GlobalDimension2Code; "Global Dimension 2 Code")
            {
            }
            column(Blocked; Blocked)
            {
            }
            column(PrivacyBlocked; "Privacy Blocked")
            {
            }
            column(BlockPaymentTolerance; "Block Payment Tolerance")
            {
            }
            column(PricesIncludingVAT; "Prices Including VAT")
            {
            }
            column(PrepaymentPct; "Prepayment %")
            {
            }
            column(Priority; Priority)
            {
            }
            column(OurAccountNo; "Our Account No.")
            {
            }
            column(CreditorNo; "Creditor No.")
            {
            }
            column(PrimaryContactNo; "Primary Contact No.")
            {
            }
            column(ICPartnerCode; "IC Partner Code")
            {
            }
            column(PartnerType; "Partner Type")
            {
            }
            column(TaxAreaCode; "Tax Area Code")
            {
            }
            column(TaxLiable; "Tax Liable")
            {
            }
            column(Comment; Comment)
            {
            }
            column(NoSeries; "No. Series")
            {
            }
            column(CoupledtoDataverse; "Coupled to Dataverse")
            {
            }
            column(LastDateModified; "Last Date Modified")
            {
            }
            column(LastModifiedDateTime; "Last Modified Date Time")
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
            column(Balance; Balance)
            {
            }
            column(BalanceLCY; "Balance (LCY)")
            {
            }
            column(BalanceDue; "Balance Due")
            {
            }
            column(BalanceDueLCY; "Balance Due (LCY)")
            {
            }
            column(NetChange; "Net Change")
            {
            }
            column(NetChangeLCY; "Net Change (LCY)")
            {
            }
            column(PurchasesLCY; "Purchases (LCY)")
            {
            }
            column(OutstandingOrders; "Outstanding Orders")
            {
            }
            column(OutstandingInvoices; "Outstanding Invoices")
            {
            }
        }
    }

    trigger OnBeforeOpen()
    begin

    end;
}