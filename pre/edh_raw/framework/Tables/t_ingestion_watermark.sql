CREATE TABLE [framework].[t_ingestion_watermark] (
    [connection]       VARCHAR (8000) NULL,
    [source_entity]    VARCHAR (8000) NULL,
    [target_conn]      VARCHAR (8000) NULL,
    [target_entity]    VARCHAR (8000) NULL,
    [source_watermark] VARCHAR (8000) NULL,
    [target_watermark] VARCHAR (8000) NULL,
    [watermark_type]   VARCHAR (8000) NULL,
    [evidence]         VARCHAR (8000) NULL,
    [status]           VARCHAR (8000) NULL
);


GO