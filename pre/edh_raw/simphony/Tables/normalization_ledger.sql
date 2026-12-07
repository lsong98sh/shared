CREATE TABLE [simphony].[normalization_ledger] (
    [source_file]               VARCHAR (8000) NULL,
    [file_sha256]               VARCHAR (8000) NULL,
    [normalization_fingerprint] VARCHAR (8000) NULL,
    [processed_at_utc]          DATETIME2 (6)  NULL
);


GO