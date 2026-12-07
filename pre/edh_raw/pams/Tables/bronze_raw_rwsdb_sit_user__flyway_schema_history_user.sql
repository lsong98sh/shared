CREATE TABLE [pams].[bronze_raw_rwsdb_sit_user__flyway_schema_history_user] (
    [installed_rank] INT            NULL,
    [version]        VARCHAR (8000) NULL,
    [description]    VARCHAR (8000) NULL,
    [type]           VARCHAR (8000) NULL,
    [script]         VARCHAR (8000) NULL,
    [checksum]       INT            NULL,
    [installed_by]   VARCHAR (8000) NULL,
    [installed_on]   DATETIME2 (6)  NULL,
    [execution_time] INT            NULL,
    [success]        SMALLINT       NULL
);


GO