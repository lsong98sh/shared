CREATE TABLE [framework].[t_entity_column] (
    [connection]         VARCHAR (8000) NULL,
    [entity]             VARCHAR (8000) NULL,
    [column_name]        VARCHAR (8000) NULL,
    [column_type]        VARCHAR (8000) NULL,
    [is_key]             BIT            NULL,
    [is_nullable]        BIT            NULL,
    [is_active]          BIT            NULL,
    [ordinal_position]   INT            NULL,
    [source_data_type]   VARCHAR (8000) NULL,
    [source_default]     VARCHAR (8000) NULL,
    [source_extra]       VARCHAR (8000) NULL,
    [target_conn]        VARCHAR (8000) NULL,
    [target_entity]      VARCHAR (8000) NULL,
    [target_column_name] VARCHAR (8000) NULL,
    [target_type_status] VARCHAR (8000) NULL
);


GO