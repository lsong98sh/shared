CREATE TABLE [simphony].[pipeline_metadata] (
    [pipeline_id]        VARCHAR (8000) NULL,
    [metadata_sha256]    VARCHAR (8000) NULL,
    [mappings_sha256]    VARCHAR (8000) NULL,
    [configuration_json] VARCHAR (8000) NULL,
    [mappings_json]      VARCHAR (8000) NULL,
    [registered_at_utc]  DATETIME2 (6)  NULL
);


GO