CREATE TABLE [bme].[bronze_raw_bmereport__report_audit_log] (
    [id]                    BIGINT         NULL,
    [audit_type]            VARCHAR (8000) NULL,
    [audit_sub_type]        VARCHAR (8000) NULL,
    [object_type]           VARCHAR (8000) NULL,
    [object_type_value]     VARCHAR (8000) NULL,
    [object_sub_type]       VARCHAR (8000) NULL,
    [object_sub_type_value] VARCHAR (8000) NULL,
    [object_item]           VARCHAR (8000) NULL,
    [object_item_value]     VARCHAR (8000) NULL,
    [created_by]            VARCHAR (8000) NULL,
    [created_time]          DATETIME2 (6)  NULL,
    [updated_time]          DATETIME2 (6)  NULL
);


GO