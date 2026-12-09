codeunit 50111 "Warehouse Move"
{
    [ServiceEnabled]
    procedure MoveStock(itemNo: Code[20]; fromLocation: Code[10]; toLocation: Code[10]; quantity: Decimal; inTransitCode: Code[10]; serialNumbers: Text; lotNo: Code[50]): Code[20]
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

        // Direct posting is not possible when warehouse handling is required
        FromLoc.Get(fromLocation);
        ToLoc.Get(toLocation);
        if FromLoc."Require Shipment" then
            Error('Location %1 has Require Shipment on. Direct transfer posting is not possible.', fromLocation);
        if ToLoc."Require Receive" then
            Error('Location %1 has Require Receive on. Direct transfer posting is not possible.', toLocation);

        // Header
        TransferHeader.Init();
        TransferHeader.Insert(true);
        TransferHeader.Validate("Transfer-from Code", fromLocation);
        TransferHeader.Validate("Transfer-to Code", toLocation);
        TransferHeader.Validate("In-Transit Code", inTransitCode);
        TransferHeader.Modify(true);
        DocNo := TransferHeader."No.";

        // Line
        TransferLine.Init();
        TransferLine."Document No." := DocNo;
        TransferLine."Line No." := 10000;
        TransferLine.Validate("Item No.", itemNo);
        TransferLine.Validate(Quantity, quantity);
        TransferLine.Insert(true);

        TransferLine.Get(DocNo, 10000);
        TransferLine.Validate("Qty. to Ship", quantity);
        TransferLine.Modify(true);

        // Item tracking (only needed for tracked items)
        if (serialNumbers <> '') or (lotNo <> '') then
            AssignTracking(TransferLine, serialNumbers, lotNo, quantity);

        // Release, ship, receive
        TransferHeader.Get(DocNo);
        ReleaseTransferDoc.Run(TransferHeader);

        TransferHeader.Get(DocNo);
        PostShipment.Run(TransferHeader);

        TransferHeader.Get(DocNo);
        PostReceipt.Run(TransferHeader);

        exit(DocNo);
    end;

    local procedure AssignTracking(TransferLine: Record "Transfer Line"; serialNumbers: Text; lotNo: Code[50]; quantity: Decimal)
    var
        SerialList: List of [Text];
        SerialText: Text;
        SerialNo: Code[50];
    begin
        if serialNumbers = '' then begin
            // Lot tracking only: one entry for the whole quantity
            CreateOutboundEntry(TransferLine, '', lotNo, quantity);
            exit;
        end;

        // Serial tracking (with or without a lot): one entry per unit
        SerialList := serialNumbers.Split(',');
        if SerialList.Count() <> quantity then
            Error('You sent %1 serial numbers but the quantity is %2.', SerialList.Count(), quantity);

        foreach SerialText in SerialList do begin
            SerialNo := CopyStr(SerialText.Trim(), 1, MaxStrLen(SerialNo));
            CreateOutboundEntry(TransferLine, SerialNo, lotNo, 1);
        end;
    end;

    local procedure CreateOutboundEntry(TransferLine: Record "Transfer Line"; SerialNo: Code[50]; LotNo: Code[50]; EntryQty: Decimal)
    var
        ReservEntry: Record "Reservation Entry";
        CreateReservEntry: Codeunit "Create Reserv. Entry";
    begin
        ReservEntry.Init();
        ReservEntry."Serial No." := SerialNo;
        ReservEntry."Lot No." := LotNo;

        // Outbound side only (leaving the from location)
        CreateReservEntry.CreateReservEntryFor(
            Database::"Transfer Line", 0, TransferLine."Document No.", '', 0,
            TransferLine."Line No.", TransferLine."Qty. per Unit of Measure", -EntryQty, -EntryQty, ReservEntry);
        CreateReservEntry.CreateEntry(
            TransferLine."Item No.", TransferLine."Variant Code", TransferLine."Transfer-from Code",
            TransferLine.Description, 0D, TransferLine."Shipment Date", 0,
            Enum::"Reservation Status"::Surplus);
    end;
}