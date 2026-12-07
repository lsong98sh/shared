CREATE TABLE [bme].[bronze_raw_bmeportalreact__bfm_security_rule] (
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