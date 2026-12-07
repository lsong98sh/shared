CREATE TABLE [pams].[bronze_raw_rwsdb_sit_agent__agent_ta_finance_contact] (
    [ID]             BIGINT         NULL,
    [ta_id]          BIGINT         NULL,
    [contact_person] VARCHAR (8000) NULL,
    [contact_no]     VARCHAR (8000) NULL,
    [contact_email]  VARCHAR (8000) NULL,
    [finance_type]   VARCHAR (8000) NULL,
    [create_time]    DATETIME2 (6)  NULL,
    [update_time]    DATETIME2 (6)  NULL,
    [country]        VARCHAR (8000) NULL,
    [mobile_country] VARCHAR (8000) NULL,
    [mobile_number]  VARCHAR (8000) NULL
);


GO