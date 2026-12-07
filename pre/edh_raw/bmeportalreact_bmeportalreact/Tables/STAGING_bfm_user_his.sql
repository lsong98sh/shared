CREATE TABLE [bmeportalreact_bmeportalreact].[STAGING_bfm_user_his] (
    [framework_source_name] VARCHAR (8000) NULL,
    [framework_created_eid] BIGINT         NULL,
    [framework_updated_eid] BIGINT         NULL,
    [framework_updated_at]  DATETIME2 (6)  NULL,
    [REC_ID]                DECIMAL (6)    NULL,
    [USER_ID]               DECIMAL (9)    NULL,
    [USER_NAME]             VARCHAR (8000) NULL,
    [EMAIL]                 VARCHAR (8000) NULL,
    [PHONE]                 VARCHAR (8000) NULL,
    [USER_CODE]             VARCHAR (8000) NULL,
    [PWD]                   VARCHAR (8000) NULL,
    [ADDRESS]               VARCHAR (8000) NULL,
    [MEMO]                  VARCHAR (8000) NULL,
    [USER_EFF_DATE]         DATETIME2 (6)  NULL,
    [USER_EXP_DATE]         DATETIME2 (6)  NULL,
    [CREATED_DATE]          DATETIME2 (6)  NULL,
    [STATE]                 VARCHAR (8000) NULL,
    [STATE_DATE]            DATETIME2 (6)  NULL,
    [IS_LOCKED]             VARCHAR (8000) NULL,
    [PWD_EXP_DATE]          DATETIME2 (6)  NULL,
    [LOGIN_FAIL]            DECIMAL (6)    NULL,
    [UNLOCK_DATE]           DATETIME2 (6)  NULL,
    [PORTAL_ID]             DECIMAL (6)    NULL,
    [REC_USER_ID]           DECIMAL (9)    NULL,
    [REC_CREATE_DATE]       DATETIME2 (6)  NULL,
    [IP_ADDRESS]            VARCHAR (8000) NULL,
    [COMMENTS]              VARCHAR (8000) NULL
);


GO