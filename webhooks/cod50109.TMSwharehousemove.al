codeunit 50109 "Warehouse Move"
{
    [ServiceEnabled]
    procedure MoveStock(itemNo: Code[20]; fromLocation: Code[10]; toLocation: Code[10]; quantity: Decimal; inTransitCode: Code[10]): Code[20]
    var
        TransferHeader: Record "Transfer Header";
        TransferLine: Record "Transfer Line";
        ReleaseTransferDoc: Codeunit "Release Transfer Document";
        PostShipment: Codeunit "TransferOrder-Post Shipment";
        PostReceipt: Codeunit "TransferOrder-Post Receipt";
        DocNo: Code[20];
    begin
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

        ReleaseTransferDoc.Run(TransferHeader);
        PostShipment.Run(TransferHeader);

        TransferHeader.Get(DocNo);
        PostReceipt.Run(TransferHeader);

        exit(DocNo);
    end;
}