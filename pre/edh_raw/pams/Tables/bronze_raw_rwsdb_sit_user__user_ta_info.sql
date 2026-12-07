CREATE TABLE [pams].[bronze_raw_rwsdb_sit_user__user_ta_info] (
    [ID]            BIGINT         NULL,
    [USER_CODE]     VARCHAR (8000) NULL,
    [FULL_NAME]     VARCHAR (8000) NULL,
    [EMAIL]         VARCHAR (8000) NULL,
    [PHONE]         VARCHAR (8000) NULL,
    [COMPANY_ID]    BIGINT         NULL,
    [ADDRESS]       VARCHAR (8000) NULL,
    [MASTER_USER]   VARCHAR (8000) NULL,
    [CREATE_DATE]   DATETIME2 (6)  NULL,
    [UPDATE_DATE]   DATETIME2 (6)  NULL,
    [REMARKS]       VARCHAR (8000) NULL,
    [OFFICE_NUMBER] VARCHAR (8000) NULL
);


GO