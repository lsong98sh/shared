CREATE TABLE [bmepaymentsit_bmepaymentsit].[STAGING_flyway_schema_history_v2] (
    [framework_source_name] VARCHAR (8000) NULL,
    [framework_created_eid] BIGINT         NULL,
    [framework_updated_eid] BIGINT         NULL,
    [framework_updated_at]  DATETIME2 (6)  NULL,
    [installed_rank]        INT            NULL,
    [version]               VARCHAR (8000) NULL,
    [description]           VARCHAR (8000) NULL,
    [type]                  VARCHAR (8000) NULL,
    [script]                VARCHAR (8000) NULL,
    [checksum]              INT            NULL,
    [installed_by]          VARCHAR (8000) NULL,
    [installed_on]          DATETIME2 (6)  NULL,
    [execution_time]        INT            NULL,
    [success]               SMALLINT       NULL
);


GO