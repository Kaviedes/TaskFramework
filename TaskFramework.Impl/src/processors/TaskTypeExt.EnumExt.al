enumextension 60000 TaskTypeExt extends "Task Processing Type"
{
    value(60000; VendorImport)
    {
        Caption = 'Vendor Import';
        Implementation = iTaskProcessor = "Vendor Import Processor";
    }
    value(60001; DocumentImport)
    {
        Caption = 'Document Import';
        Implementation = iTaskProcessor = "Document Import Processor";
    }
}