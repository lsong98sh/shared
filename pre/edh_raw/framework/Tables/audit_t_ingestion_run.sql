CREATE TABLE [framework].[audit_t_ingestion_run] (
    [run_id]            VARCHAR (8000) NULL,
    [job_code]          VARCHAR (8000) NULL,
    [source_connection] VARCHAR (8000) NULL,
    [source_entity]     VARCHAR (8000) NULL,
    [target_entity]     VARCHAR (8000) NULL,
    [load_rule]         VARCHAR (8000) NULL,
    [status]            VARCHAR (8000) NULL,
    [source_rows]       BIGINT         NULL,
    [inserted_rows]     BIGINT         NULL,
    [updated_rows]      BIGINT         NULL,
    [deleted_rows]      BIGINT         NULL,
    [started_at_utc]    DATETIME2 (6)  NULL,
    [finished_at_utc]   DATETIME2 (6)  NULL,
    [error_message]     VARCHAR (8000) NULL
);


GO