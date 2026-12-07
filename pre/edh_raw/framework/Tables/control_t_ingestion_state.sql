CREATE TABLE [framework].[control_t_ingestion_state] (
    [source_connection]                VARCHAR (8000) NULL,
    [source_entity]                    VARCHAR (8000) NULL,
    [target_entity]                    VARCHAR (8000) NULL,
    [last_successful_watermark]        VARCHAR (8000) NULL,
    [last_successful_primary_key_json] VARCHAR (8000) NULL,
    [last_successful_run_id]           VARCHAR (8000) NULL,
    [updated_at_utc]                   DATETIME2 (6)  NULL
);


GO