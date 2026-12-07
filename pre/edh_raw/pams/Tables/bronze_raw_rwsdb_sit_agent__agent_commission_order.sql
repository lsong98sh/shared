CREATE TABLE [pams].[bronze_raw_rwsdb_sit_agent__agent_commission_order] (
    [ID]                     BIGINT         NULL,
    [order_no]               VARCHAR (8000) NULL,
    [order_payment_type]     VARCHAR (8000) NULL,
    [usage_scope]            VARCHAR (8000) NULL,
    [order_time]             DATETIME2 (6)  NULL,
    [order_status]           VARCHAR (8000) NULL,
    [order_status_time]      DATETIME2 (6)  NULL,
    [commission_status]      VARCHAR (8000) NULL,
    [commission_status_time] DATETIME2 (6)  NULL,
    [create_time]            DATETIME2 (6)  NULL,
    [agent_id]               VARCHAR (8000) NULL,
    [transaction_no]         VARCHAR (8000) NULL
);


GO