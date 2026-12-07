CREATE TABLE [bme].[bronze_raw_bmereport__report_audit_log_detail] (
    [id]           BIGINT         NULL,
    [audit_log_id] BIGINT         NULL,
    [detail_sn_id] VARCHAR (8000) NULL,
    [value_name]   VARCHAR (8000) NULL,
    [before_value] VARCHAR (8000) NULL,
    [after_value]  VARCHAR (8000) NULL,
    [action]       VARCHAR (8000) NULL,
    [created_by]   VARCHAR (8000) NULL,
    [created_time] DATETIME2 (6)  NULL,
    [updated_time] DATETIME2 (6)  NULL
);


GO