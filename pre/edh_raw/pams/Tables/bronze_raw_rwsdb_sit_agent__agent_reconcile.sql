CREATE TABLE [pams].[bronze_raw_rwsdb_sit_agent__agent_reconcile] (
    [id]                      BIGINT          NULL,
    [invoice_no]              VARCHAR (8000)  NULL,
    [customer_id]             VARCHAR (8000)  NULL,
    [gst_no]                  VARCHAR (8000)  NULL,
    [invoice_date]            DATETIME2 (6)   NULL,
    [theme_park]              VARCHAR (8000)  NULL,
    [commission_amt]          DECIMAL (20, 2) NULL,
    [commission_gst_amt]      DECIMAL (20, 2) NULL,
    [gst_speed_type_key]      VARCHAR (8000)  NULL,
    [comm_speed_type_key]     VARCHAR (8000)  NULL,
    [ta_name]                 VARCHAR (8000)  NULL,
    [commission_type]         VARCHAR (8000)  NULL,
    [commission_payment_type] VARCHAR (8000)  NULL,
    [create_time]             DATETIME2 (6)   NULL,
    [update_time]             DATETIME2 (6)   NULL,
    [sub_invoice_no]          VARCHAR (8000)  NULL,
    [gst_rate]                VARCHAR (8000)  NULL
);


GO