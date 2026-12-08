pageextension 50148 "Whse. Shipment Ext" extends "Warehouse Shipment"
{
    layout
    {
        addlast(General)
        {
            field("Batch ID"; Rec."Batch ID")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the batch ID for this shipment.';
            }
            field("Trip ID"; Rec."Trip ID")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the trip ID for this shipment.';
            }
            field("Driver"; Rec."Driver")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the driver for this shipment.';
            }
            field("Vehicle"; Rec."Vehicle")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the vehicle used for this shipment.';
            }
        }
    }
}