codeunit 50146 "LIMS Attachment API"
{
    // Entry point for LIMS. Publish as a web service named LIMSAttach.
    procedure AttachToSalesOrder(OrderNo: Code[20]; FileName: Text; Base64Content: Text; LimsReportId: Text): Text
    var
        LogEntry: Record "LIMS Attachment Log";
        Done: Record "LIMS Attachment Log";
        Worker: Codeunit "LIMS Attach Worker";
        ErrorText: Text;
    begin
        // The same report sent again: do nothing.
        if LimsReportId <> '' then begin
            Done.SetRange("LIMS Report ID", CopyStr(LimsReportId, 1, MaxStrLen(Done."LIMS Report ID")));
            Done.SetRange(Status, Done.Status::Success);
            if not Done.IsEmpty() then
                exit('Already attached');
        end;

        LogEntry.Init();
        LogEntry."LIMS Report ID" := CopyStr(LimsReportId, 1, MaxStrLen(LogEntry."LIMS Report ID"));
        LogEntry."Sales Order No." := OrderNo;
        LogEntry."File Name" := CopyStr(FileName, 1, MaxStrLen(LogEntry."File Name"));
        LogEntry."Received At" := CurrentDateTime();

        Worker.SetContent(Base64Content);
        if Worker.Run(LogEntry) then begin
            LogEntry.Status := LogEntry.Status::Success;
            LogEntry.Insert();
            exit(LogEntry."Result Text");
        end;

        // Save the failure, then return the error to LIMS.
        ErrorText := GetLastErrorText();
        LogEntry.Status := LogEntry.Status::Failed;
        LogEntry."Result Text" := CopyStr(ErrorText, 1, MaxStrLen(LogEntry."Result Text"));
        LogEntry.Insert();
        Commit();
        Error(ErrorText);
    end;
}