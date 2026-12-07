CREATE TABLE [pams_rwsdb_sit_user_rwsdb_sit_user].[STAGING_user_bd_country] (
    [id]           BIGINT         NULL,
    [country_code] VARCHAR (8000) NULL,
    [country_name] VARCHAR (8000) NULL,
    [remark]       VARCHAR (8000) NULL,
    [create_time]  DATETIME2 (6)  NULL,
    [update_time]  DATETIME2 (6)  NULL
);


GO