CREATE TABLE [framework].[t_load_review] (
    [source_connection]     VARCHAR (8000) NULL,
    [source_entity]         VARCHAR (8000) NULL,
    [target_entity]         VARCHAR (8000) NULL,
    [primary_keys]          VARCHAR (8000) NULL,
    [watermark_column]      VARCHAR (8000) NULL,
    [timestamp_name_hint]   VARCHAR (8000) NULL,
    [incremental_rule]      VARCHAR (8000) NULL,
    [estimated_source_rows] BIGINT         NULL,
    [review_note]           VARCHAR (8000) NULL
);


GO