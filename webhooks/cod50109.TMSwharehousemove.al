codeunit 50109 "Warehouse Move"
{
    [ServiceEnabled]
    procedure MoveStock(itemNo: Code[20]; fromLocation: Code[10]; toLocation: Code[10]; quantity: Decimal; inTransitCode: Code[10]): Code[20]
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

        // Make sure the quantities to ship and receive are set
        TransferLine.Get(DocNo, 10000);
        TransferLine.Validate("Qty. to Ship", quantity);
        TransferLine.Modify(true);

        if TransferLine."Qty. to Ship" = 0 then
            Error('Qty. to Ship is 0 on the transfer line for item %1.', itemNo);

        // Release, ship, receive
        TransferHeader.Get(DocNo);
        ReleaseTransferDoc.Run(TransferHeader);

        TransferHeader.Get(DocNo);
        PostShipment.Run(TransferHeader);

        TransferHeader.Get(DocNo);
        PostReceipt.Run(TransferHeader);

        exit(DocNo);
    end;
}