CREATE TABLE [framework].[t_incremental_config] (
    [source_connection]    VARCHAR (8000) NULL,
    [source_entity]        VARCHAR (8000) NULL,
    [watermark_column]     VARCHAR (8000) NULL,
    [watermark_type]       VARCHAR (8000) NULL,
    [load_strategy]        VARCHAR (8000) NULL,
    [overlap_minutes]      INT            NULL,
    [delete_check_enabled] BIT            NULL,
    [is_enabled]           BIT            NULL,
    [review_status]        VARCHAR (8000) NULL
);


GO