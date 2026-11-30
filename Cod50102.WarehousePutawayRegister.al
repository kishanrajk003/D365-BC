codeunit 50102 "Warehouse Putaway Register"
{
    procedure RegisterPutaway(putawayNo: Code[20]): Text
    var
        WhseActivityLine: Record "Warehouse Activity Line";
        WhseActivityRegister: Codeunit "Whse.-Activity-Register";
    begin
        WhseActivityLine.SetRange("Activity Type", WhseActivityLine."Activity Type"::"Put-away");
        WhseActivityLine.SetRange("No.", putawayNo);
        if WhseActivityLine.IsEmpty() then
            Error('Put-away %1 not found or has no lines.', putawayNo);

        WhseActivityLine.FindFirst();
        WhseActivityRegister.Run(WhseActivityLine);
        exit('Registered');
    end;
}