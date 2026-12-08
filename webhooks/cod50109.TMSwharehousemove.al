codeunit 50109 "Warehouse Move"
{
    [ServiceEnabled]
    procedure MoveStock(itemNo: Code[20]; fromLocation: Code[10]; toLocation: Code[10]; quantity: Decimal; inTransitCode: Code[10]; serialNumbers: Text): Code[20]
    var
        TransferHeader: Record "Transfer Header";
        TransferLine: Record "Transfer Line";
        FromLoc: Record Location;
        ToLoc: Record Location;
        ReleaseTransferDoc: Codeunit "Release Transfer Document";
        PostShipment: Codeunit "TransferOrder-Post Shipment";
        PostReceipt: Codeunit "TransferOrder-Post Receipt";
        DocNo: Code[20];
    begin
        if quantity <= 0 then
            Error('Quantity must be greater than 0.');

        FromLoc.Get(fromLocation);
        ToLoc.Get(toLocation);
        if FromLoc."Require Shipment" then
            Error('Location %1 has Require Shipment on. Direct transfer posting is not possible.', fromLocation);
        if ToLoc."Require Receive" then
            Error('Location %1 has Require Receive on. Direct transfer posting is not possible.', toLocation);

        TransferHeader.Init();
        TransferHeader.Insert(true);
        TransferHeader.Validate("Transfer-from Code", fromLocation);
        TransferHeader.Validate("Transfer-to Code", toLocation);
        TransferHeader.Validate("In-Transit Code", inTransitCode);
        TransferHeader.Modify(true);
        DocNo := TransferHeader."No.";

        TransferLine.Init();
        TransferLine."Document No." := DocNo;
        TransferLine."Line No." := 10000;
        TransferLine.Validate("Item No.", itemNo);
        TransferLine.Validate(Quantity, quantity);
        TransferLine.Insert(true);

        TransferLine.Get(DocNo, 10000);
        TransferLine.Validate("Qty. to Ship", quantity);
        TransferLine.Modify(true);

        if serialNumbers <> '' then
            AssignSerials(TransferLine, serialNumbers, quantity);

        TransferHeader.Get(DocNo);
        ReleaseTransferDoc.Run(TransferHeader);

        TransferHeader.Get(DocNo);
        PostShipment.Run(TransferHeader);

        TransferHeader.Get(DocNo);
        PostReceipt.Run(TransferHeader);

        exit(DocNo);
    end;

    local procedure AssignSerials(TransferLine: Record "Transfer Line"; serialNumbers: Text; quantity: Decimal)
    var
        ReservEntry: Record "Reservation Entry";
        CreateReservEntry: Codeunit "Create Reserv. Entry";
        SerialList: List of [Text];
        SerialText: Text;
        SerialNo: Code[50];
    begin
        SerialList := serialNumbers.Split(',');
        if SerialList.Count() <> quantity then
            Error('You sent %1 serial numbers but the quantity is %2.', SerialList.Count(), quantity);

        foreach SerialText in SerialList do begin
            SerialNo := CopyStr(SerialText.Trim(), 1, MaxStrLen(SerialNo));

            // Outbound side (leaving the from location)
            ReservEntry.Init();
            ReservEntry."Serial No." := SerialNo;
            CreateReservEntry.CreateReservEntryFor(
                Database::"Transfer Line", 0, TransferLine."Document No.", '', 0,
                TransferLine."Line No.", TransferLine."Qty. per Unit of Measure", -1, -1, ReservEntry);
            CreateReservEntry.CreateEntry(
                TransferLine."Item No.", TransferLine."Variant Code", TransferLine."Transfer-from Code",
                TransferLine.Description, 0D, TransferLine."Shipment Date", 0,
                Enum::"Reservation Status"::Surplus);

            // Inbound side (arriving at the to location)
            ReservEntry.Init();
            ReservEntry."Serial No." := SerialNo;
            CreateReservEntry.CreateReservEntryFor(
                Database::"Transfer Line", 1, TransferLine."Document No.", '', 0,
                TransferLine."Line No.", TransferLine."Qty. per Unit of Measure", 1, 1, ReservEntry);
            CreateReservEntry.CreateEntry(
                TransferLine."Item No.", TransferLine."Variant Code", TransferLine."Transfer-to Code",
                TransferLine.Description, TransferLine."Receipt Date", 0D, 0,
                Enum::"Reservation Status"::Surplus);
        end;
    end;
}