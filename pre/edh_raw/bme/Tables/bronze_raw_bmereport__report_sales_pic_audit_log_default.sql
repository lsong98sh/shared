CREATE TABLE [bme].[bronze_raw_bmereport__report_sales_pic_audit_log_default] (
    [id]                BIGINT         NULL,
    [year]              VARCHAR (8000) NULL,
    [member_no]         VARCHAR (8000) NULL,
    [before_pic]        VARCHAR (8000) NULL,
    [before_pic_name]   VARCHAR (8000) NULL,
    [after_pic]         VARCHAR (8000) NULL,
    [after_pic_name]    VARCHAR (8000) NULL,
    [operate_user_code] VARCHAR (8000) NULL,
    [operate_user_name] VARCHAR (8000) NULL,
    [create_time]       DATETIME2 (6)  NULL,
    [update_time]       DATETIME2 (6)  NULL
);


GO