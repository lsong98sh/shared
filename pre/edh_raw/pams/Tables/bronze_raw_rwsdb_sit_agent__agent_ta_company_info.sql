CREATE TABLE [pams].[bronze_raw_rwsdb_sit_agent__agent_ta_company_info] (
    [ID]                 BIGINT         NULL,
    [ta_id]              BIGINT         NULL,
    [company_name]       VARCHAR (8000) NULL,
    [registration_no]    VARCHAR (8000) NULL,
    [organization_role]  VARCHAR (8000) NULL,
    [incorporation_date] DATETIME2 (6)  NULL,
    [country]            VARCHAR (8000) NULL,
    [city]               VARCHAR (8000) NULL,
    [address]            VARCHAR (8000) NULL,
    [postal_code]        VARCHAR (8000) NULL,
    [travel_agent_no]    VARCHAR (8000) NULL,
    [gst_reg_no]         VARCHAR (8000) NULL,
    [gst_effective_date] DATETIME2 (6)  NULL,
    [category]           VARCHAR (8000) NULL,
    [customer_group]     VARCHAR (8000) NULL,
    [market]             VARCHAR (8000) NULL,
    [sales_person]       VARCHAR (8000) NULL,
    [effective_date]     DATETIME2 (6)  NULL,
    [end_date]           DATETIME2 (6)  NULL,
    [settlement_cycle]   VARCHAR (8000) NULL,
    [settlement_value]   INT            NULL,
    [apply_ar_account]   VARCHAR (8000) NULL,
    [create_time]        DATETIME2 (6)  NULL,
    [update_time]        DATETIME2 (6)  NULL,
    [galaxy_customer_id] VARCHAR (8000) NULL,
    [remark]             VARCHAR (8000) NULL,
    [SALES_PRODUCT]      VARCHAR (8000) NULL,
    [action_by]          VARCHAR (8000) NULL,
    [notification_ids]   VARCHAR (8000) NULL
);


GO