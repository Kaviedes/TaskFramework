codeunit 60002 "Document Import Processor" implements iTaskProcessor
{
    Access = Internal;

    procedure ProcessTask(var TaskLogEntry: Record "Task Log Entry")
    var
        VoucherEntry: Record "Voucher Entry";
        PostVouchers: Codeunit "Post Vouchers";
        PayloadText: Text;
        InStr: InStream;
        VoucherNo: Code[20];
        CustomerNo: Code[20];
        Amount: Decimal;
        PayloadKeyVoucherNoTok: Label 'VOUCHERNO', Locked = true;
        PayloadKeyCustomerNoTok: Label 'CUSTOMERNO', Locked = true;
        PayloadKeyAmountTok: Label 'AMOUNT', Locked = true;
        VoucherNoTaskFormatTok: Label 'VOUCH-TASK-%1', Locked = true;
        ImportedViaTaskLbl: Label 'Imported via task %1';
    begin
        // ANTI-PATTERN: Document import logic inline in framework.
        // Parses payload, creates Voucher Entry, IMMEDIATELY posts it — no staging/review.
        //
        // TODO: (Step 3 - DI / Strategy via Interfaces)
        TaskLogEntry.CalcFields(Payload);
        if TaskLogEntry.Payload.HasValue() then begin
            TaskLogEntry.Payload.CreateInStream(InStr, TextEncoding::UTF8);
            InStr.ReadText(PayloadText);
        end;

        VoucherNo := CopyStr(ExtractValue(PayloadText, PayloadKeyVoucherNoTok), 1, 20);
        CustomerNo := CopyStr(ExtractValue(PayloadText, PayloadKeyCustomerNoTok), 1, 20);
        Evaluate(Amount, ExtractValue(PayloadText, PayloadKeyAmountTok));

        if VoucherNo = '' then
            VoucherNo := StrSubstNo(VoucherNoTaskFormatTok, TaskLogEntry."Entry No.");

        VoucherEntry.Init();
        VoucherEntry."Voucher No." := VoucherNo;
        VoucherEntry."Customer No." := CustomerNo;
        VoucherEntry.Amount := Amount;
        VoucherEntry.Description := StrSubstNo(ImportedViaTaskLbl, TaskLogEntry."Entry No.");
        VoucherEntry.Insert(true);

        // Immediately post — no staging, no review, no batch validation
        PostVouchers.PostVoucher(VoucherEntry);
    end;

    // Crude key=value parser for the anti-pattern payload format "KEY=VALUE;KEY2=VALUE2"
    local procedure ExtractValue(PayloadText: Text; FieldKey: Text): Text
    var
        Part: List of [Text];
        Segment: Text;
        i: Integer;
    begin
        Part := PayloadText.Split(';');
        for i := 1 to Part.Count() do begin
            Segment := Part.Get(i).Trim();
            if Segment.IndexOf(FieldKey + '=') = 1 then
                exit(CopyStr(Segment, StrLen(FieldKey) + 2));
        end;
        exit('');
    end;
}