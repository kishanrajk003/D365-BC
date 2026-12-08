tableextension 50149 "Whse. Shipment Header Ext" extends "Warehouse Shipment Header"
{
    fields
    {
        field(50240; "Batch ID"; Code[20])
        {
            Caption = 'Batch ID';
            DataClassification = CustomerContent;
        }
        field(50241; "Trip ID"; Code[20])
        {
            Caption = 'Trip ID';
            DataClassification = CustomerContent;
        }
        field(50242; "Driver"; Text[100])
        {
            Caption = 'Driver';
            DataClassification = CustomerContent;
        }
        field(50243; "Vehicle"; Text[50])
        {
            Caption = 'Vehicle';
            DataClassification = CustomerContent;
        }
    }
}