CREATE TABLE [bmeportalreact_bmeportalreact].[bfm_mvno_his] (
    [framework_source_name] VARCHAR (8000) NULL,
    [framework_created_eid] BIGINT         NULL,
    [framework_updated_eid] BIGINT         NULL,
    [framework_updated_at]  DATETIME2 (6)  NULL,
    [REC_ID]                DECIMAL (6)    NULL,
    [SP_ID]                 DECIMAL (9)    NULL,
    [SP_NAME]               VARCHAR (8000) NULL,
    [STD_CODE]              VARCHAR (8000) NULL,
    [CONTACT_NAME]          VARCHAR (8000) NULL,
    [CONTACT_INFO]          VARCHAR (8000) NULL,
    [STATE]                 VARCHAR (8000) NULL,
    [STATE_DATE]            DATE           NULL,
    [REC_USER_ID]           DECIMAL (9)    NULL,
    [REC_CREATE_DATE]       DATE           NULL,
    [IP_ADDRESS]            VARCHAR (8000) NULL,
    [COMMENTS]              VARCHAR (8000) NULL
);


GO