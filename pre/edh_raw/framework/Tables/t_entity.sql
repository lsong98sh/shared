CREATE TABLE [framework].[t_entity] (
    [source_connection]     VARCHAR (8000) NULL,
    [source_entity]         VARCHAR (8000) NULL,
    [source_schema]         VARCHAR (8000) NULL,
    [source_table]          VARCHAR (8000) NULL,
    [source_zone]           VARCHAR (8000) NULL,
    [source_format]         VARCHAR (8000) NULL,
    [target_connection]     VARCHAR (8000) NULL,
    [target_entity]         VARCHAR (8000) NULL,
    [target_zone]           VARCHAR (8000) NULL,
    [target_format]         VARCHAR (8000) NULL,
    [estimated_source_rows] BIGINT         NULL,
    [is_active]             BIT            NULL
);


GO