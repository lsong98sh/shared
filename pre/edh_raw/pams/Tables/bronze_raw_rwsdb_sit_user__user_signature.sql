CREATE TABLE [pams].[bronze_raw_rwsdb_sit_user__user_signature] (
    [id]               BIGINT         NULL,
    [signature_id]     VARCHAR (8000) NULL,
    [signature_name]   VARCHAR (8000) NULL,
    [signature_key]    VARCHAR (8000) NULL,
    [signature_secret] VARCHAR (8000) NULL,
    [create_time]      DATETIME2 (6)  NULL,
    [modify_time]      DATETIME2 (6)  NULL
);


GO