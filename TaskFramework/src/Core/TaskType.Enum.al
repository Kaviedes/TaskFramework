enum 50000 "Task Processing Type" implements ITaskProcessor
{
    // ANTI-PATTERN: Extensible = false — no other app can add task types.
    // Business-specific values belong in the impl app via enum extension.
    //
    // TODO: (Step 3 - DI / Strategy via Interfaces)
    Extensible = true;
    DefaultImplementation = iTaskProcessor = "Default Task Processor";

    value(0; None) { Caption = 'None'; Implementation = iTaskProcessor = "Default Task Processor"; }
    value(1; LogRetention) { Caption = 'Log Retention'; Implementation = iTaskProcessor = "Log Retention Processor"; }
}
