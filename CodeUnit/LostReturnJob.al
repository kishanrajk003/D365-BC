codeunit 50127 "TMS Lost Return Job"
{
    TableNo = "Job Queue Entry";
    Permissions = tabledata "TMS Lost Return Log" = IM;
    trigger OnRun()
    var
        Setup: Record "TMS Lost Return Setup";
        Header: Record "Sales Header";
        Log: Record "TMS Lost Return Log";
        TempWork: Record "TMS Lost Return Log" temporary;
        Hold: Duration;
    begin
        Setup.Get('');
        Hold := Setup."Hold Hours";
        Hold := Hold * 3600000;
        Header.SetRange("Document Type", Header."Document Type"::"Return Order");
        Header.SetRange("Lost In Transit", true);
        Header.SetFilter(SystemCreatedAt, '<=%1', CurrentDateTime() - Hold);
        if Header.FindSet() then
            repeat
                if not TempWork.Get(Header."TMS Reference No.") then begin
                    TempWork.Init();
                    TempWork."TMS Reference No." := Header."TMS Reference No.";
                    TempWork."Return Order No." := Header."No.";
                    TempWork.Insert();
                end;
            until Header.Next() = 0;

        // Sales may already have deleted the order. Retry only our own unfinished work.
        Log.SetRange(Adjusted, false);
        Log.SetFilter("Receipt No.", '<>%1', '');
        if Log.FindSet() then
            repeat
                if not TempWork.Get(Log."TMS Reference No.") then begin
                    TempWork := Log;
                    TempWork.Insert();
                end;
            until Log.Next() = 0;
        if TempWork.FindSet() then
            repeat
                Process(TempWork."TMS Reference No.", TempWork."Return Order No.", '', false);
            until TempWork.Next() = 0;
    end;

    procedure PostNow(Header: Record "Sales Header")
    begin
        Header.TestField("Document Type", Header."Document Type"::"Return Order");
        Header.TestField("Lost In Transit");
        Header.TestField("TMS Reference No.");
        Process(Header."TMS Reference No.", Header."No.", '', true);
    end;

    procedure Retry(Receipt: Record "Return Receipt Header")
    begin
        Receipt.TestField("Lost In Transit");
        Receipt.TestField("TMS Reference No.");
        Receipt.TestField("No.");
        Process(Receipt."TMS Reference No.", Receipt."Return Order No.", Receipt."No.", true);
    end;

    local procedure Process(Reference: Code[50]; OrderNo: Code[20]; ReceiptNo: Code[20]; Interactive: Boolean)
    var
        Log: Record "TMS Lost Return Log";
        Failure: Text;
    begin
        Log.LockTable();
        if not Log.Get(Reference) then begin
            if ReceiptNo <> '' then
                Error('This receipt has no automatic posting record.');
            Log."TMS Reference No." := Reference;
            Log."Return Order No." := OrderNo;
            if not Log.Insert() then
                Log.Get(Reference);
        end;
        if Interactive then begin
            Log.TestField("Return Order No.", OrderNo);
            if ReceiptNo <> '' then
                Log.TestField("Receipt No.", ReceiptNo);
        end;
        Commit();
        if Log.Adjusted then begin
            if Interactive then
                Message('Receipt %1 was already adjusted.', Log."Receipt No.");
            exit;
        end;

        // Each Boolean Run has its own transaction and rolls back on error.
        ClearLastError();
        if Log."Receipt No." = '' then
            if not Codeunit.Run(Codeunit::"TMS Lost Sales Post", Log) then begin
                Failure := GetLastErrorText();
                SaveFailure(Reference, Failure, false, Interactive);
                exit;
            end;
        Log.Get(Reference);
        ClearLastError();
        if not Codeunit.Run(Codeunit::"TMS Lost Adjustment", Log) then begin
            Failure := GetLastErrorText();
            SaveFailure(Reference, Failure, true, Interactive);
            exit;
        end;
        if Interactive then
            Message('Receipt %1 and credit memo %2 posted. Inventory adjustment complete.', Log."Receipt No.", Log."Credit Memo No.");
    end;

    local procedure SaveFailure(Reference: Code[50]; Failure: Text; Adjustment: Boolean; Interactive: Boolean)
    var
        Log: Record "TMS Lost Return Log";
    begin
        Log.LockTable();
        Log.Get(Reference);
        if Failure = '' then
            Failure := 'Posting stopped without an error message. Check the posting setup and document.';
        if not Log.Adjusted and (Adjustment or (Log."Receipt No." = '')) then begin
            Log."Last Error" := CopyStr(Failure, 1, MaxStrLen(Log."Last Error"));
            Log.Modify();
        end;
        Commit();
        if Interactive then
            Message('Lost return %1 stopped. %2', Reference, Failure);
    end;
}
