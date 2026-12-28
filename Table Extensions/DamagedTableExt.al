tableextension 50160 "Damaged Sales Line" extends "Sales Line"
{
    fields
    {
        field(50120; "Damaged Shipment No."; Code[20]) { DataClassification = CustomerContent; }
        field(50121; "Damaged Shipment Line No."; Integer) { DataClassification = CustomerContent; }
    }
}