// query 50109 "Warehouse Shipment All Data"
// {
//     Caption = 'Warehouse Shipment All Data';
//     QueryType = Normal;

//     elements
//     {
//         dataitem(WhseShipmentHeader; "Warehouse Shipment Header")
//         {
//             column(ShipmentId; SystemId)
//             {
//             }
//             column(ShipmentNo; "No.")
//             {
//             }
//             column(HeaderLocationCode; "Location Code")
//             {
//             }
//             column(AssignedUserID; "Assigned User ID")
//             {
//             }
//             column(AssignmentDate; "Assignment Date")
//             {
//             }
//             column(HeaderZoneCode; "Zone Code")
//             {
//             }
//             column(HeaderBinCode; "Bin Code")
//             {
//             }
//             column(Status; Status)
//             {
//             }
//             column(PostingDate; "Posting Date")
//             {
//             }
//             column(ShipmentDate; "Shipment Date")
//             {
//             }
//             column(ShippingAgentCode; "Shipping Agent Code")
//             {
//             }
//             column(ShipmentMethodCode; "Shipment Method Code")
//             {
//             }

//             dataitem(WhseShipmentLine; "Warehouse Shipment Line")
//             {
//                 DataItemLink = "No." = WhseShipmentHeader."No.";
//                 SqlJoinType = LeftOuterJoin;

//                 column(LineId; SystemId)
//                 {
//                 }
//                 column(LineNo; "Line No.")
//                 {
//                 }
//                 column(SourceDocument; "Source Document")
//                 {
//                 }
//                 column(SourceNo; "Source No.")
//                 {
//                 }
//                 column(SourceLineNo; "Source Line No.")
//                 {
//                 }
//                 column(ItemNo; "Item No.")
//                 {
//                 }
//                 column(Description; Description)
//                 {
//                 }
//                 column(VariantCode; "Variant Code")
//                 {
//                 }
//                 column(LineLocationCode; "Location Code")
//                 {
//                 }
//                 column(LineZoneCode; "Zone Code")
//                 {
//                 }
//                 column(LineBinCode; "Bin Code")
//                 {
//                 }
//                 column(UnitOfMeasureCode; "Unit of Measure Code")
//                 {
//                 }
//                 column(Quantity; Quantity)
//                 {
//                 }
//                 column(QtyToShip; "Qty. to Ship")
//                 {
//                 }
//                 column(QtyPicked; "Qty. Picked")
//                 {
//                 }
//                 column(QtyShipped; "Qty. Shipped")
//                 {
//                 }
//                 column(QtyOutstanding; "Qty. Outstanding")
//                 {
//                 }
//                 column(CompletelyPicked; "Completely Picked")
//                 {
//                 }
//                 column(DueDate; "Due Date")
//                 {
//                 }
//                 column(DestinationType; "Destination Type")
//                 {
//                 }
//                 column(DestinationNo; "Destination No.")
//                 {
//                 }
//                 column(ShippingAdvice; "Shipping Advice")
//                 {
//                 }

//                 dataitem(ItemTracking; "Reservation Entry")
//                 {
//                     DataItemLink = "Source Type" = WhseShipmentLine."Source Type", "Source Subtype" = WhseShipmentLine."Source Subtype", "Source ID" = WhseShipmentLine."Source No.", "Source Ref. No." = WhseShipmentLine."Source Line No.";
//                     SqlJoinType = LeftOuterJoin;

//                     column(TrackEntryNo; "Entry No.")
//                     {
//                     }
//                     column(TrackSerialNo; "Serial No.")
//                     {
//                     }
//                     column(TrackLotNo; "Lot No.")
//                     {
//                     }
//                     column(TrackPackageNo; "Package No.")
//                     {
//                     }
//                     column(TrackExpirationDate; "Expiration Date")
//                     {
//                     }
//                     column(TrackQuantityBase; "Quantity (Base)")
//                     {
//                     }
//                     column(TrackQtyToHandleBase; "Qty. to Handle (Base)")
//                     {
//                     }
//                     column(TrackReservationStatus; "Reservation Status")
//                     {
//                     }
//                 }
//             }
//         }
//     }
// }