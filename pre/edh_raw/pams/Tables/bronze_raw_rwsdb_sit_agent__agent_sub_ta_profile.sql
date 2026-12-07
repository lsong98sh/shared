CREATE TABLE [pams].[bronze_raw_rwsdb_sit_agent__agent_sub_ta_profile] (
    [ID]               BIGINT         NULL,
    [full_name]        VARCHAR (8000) NULL,
    [email]            VARCHAR (8000) NULL,
    [company_name]     VARCHAR (8000) NULL,
    [country]          VARCHAR (8000) NULL,
    [address]          VARCHAR (8000) NULL,
    [create_time]      DATETIME2 (6)  NULL,
    [update_time]      DATETIME2 (6)  NULL,
    [status]           VARCHAR (8000) NULL,
    [phone_country]    VARCHAR (8000) NULL,
    [phone]            VARCHAR (8000) NULL,
    [mobile_country]   VARCHAR (8000) NULL,
    [mobile_number]    VARCHAR (8000) NULL,
    [notification_ids] VARCHAR (8000) NULL,
    [action_by]        VARCHAR (8000) NULL
);


GO