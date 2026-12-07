CREATE TABLE [bme].[bronze_raw_bmereport__shedlock] (
    [name]       VARCHAR (8000) NULL,
    [lock_until] DATETIME2 (6)  NULL,
    [locked_at]  DATETIME2 (6)  NULL,
    [locked_by]  VARCHAR (8000) NULL
);


GO