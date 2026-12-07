CREATE TABLE [framework].[t_ingestion_mapping] (
    [source_connection] VARCHAR (8000) NULL,
    [source_entity]     VARCHAR (8000) NULL,
    [source_column]     VARCHAR (8000) NULL,
    [target_connection] VARCHAR (8000) NULL,
    [target_entity]     VARCHAR (8000) NULL,
    [target_column]     VARCHAR (8000) NULL,
    [is_key]            BIT            NULL,
    [is_enabled]        BIT            NULL
);


GO