CREATE TABLE [pams].[bronze_raw_rwsdb_sit_user__cust_contact_info] (
    [ID]             BIGINT         NULL,
    [CXMID]          VARCHAR (8000) NULL,
    [CONTACT_TYPE]   VARCHAR (8000) NULL,
    [SUBS_TYPE]      VARCHAR (8000) NULL,
    [CONTACT_OPTION] VARCHAR (8000) NULL,
    [IS_PRIMARY]     INT            NULL,
    [COUNTRY]        VARCHAR (8000) NULL,
    [STATE]          VARCHAR (8000) NULL,
    [CITY]           VARCHAR (8000) NULL,
    [AREA]           VARCHAR (8000) NULL,
    [POSTTAL_CODE]   VARCHAR (8000) NULL,
    [CONTACT_INFO]   VARCHAR (8000) NULL,
    [CONTACT_STATUS] VARCHAR (8000) NULL,
    [STATUS]         INT            NULL,
    [CREATE_TIME]    DATETIME2 (6)  NULL,
    [MODIFY_TIME]    DATETIME2 (6)  NULL,
    [SOURCE_SYSTEM]  VARCHAR (8000) NULL
);


GO