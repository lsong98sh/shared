CREATE TABLE [bmeportalreact_bmeportalreact].[STAGING_bfm_security_rule] (
    [framework_source_name] VARCHAR (8000) NULL,
    [framework_created_eid] BIGINT         NULL,
    [framework_updated_eid] BIGINT         NULL,
    [framework_updated_at]  DATETIME2 (6)  NULL,
    [LEVEL_ID]              DECIMAL (6)    NULL,
    [LEVEL_CODE]            VARCHAR (8000) NULL,
    [USER_CODE_COMPOSITION] VARCHAR (8000) NULL,
    [USER_CODE_MIN_LENGTH]  DECIMAL (6)    NULL,
    [USER_CODE_MAX_LENGTH]  DECIMAL (6)    NULL,
    [PWD_MIN_LENGTH]        DECIMAL (6)    NULL,
    [PWD_COMPOSITION]       VARCHAR (8000) NULL,
    [PWD_HIS_NUM]           DECIMAL (6)    NULL,
    [PWD_EXC_DAYS]          DECIMAL (6)    NULL
);


GO