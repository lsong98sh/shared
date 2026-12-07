CREATE TABLE [pams].[bronze_raw_rwsdb_sit_agent__agent_commission_order_commodity] (
    [ID]                         BIGINT          NULL,
    [order_commodity_id]         VARCHAR (8000)  NULL,
    [order_no]                   VARCHAR (8000)  NULL,
    [commodity_type]             VARCHAR (8000)  NULL,
    [commodity_spec_id]          VARCHAR (8000)  NULL,
    [commodity_inst_id]          VARCHAR (8000)  NULL,
    [commodity_start_date]       DATETIME2 (6)   NULL,
    [commodity_fee_amount]       DECIMAL (13, 2) NULL,
    [commodity_status]           VARCHAR (8000)  NULL,
    [commodity_status_time]      DATETIME2 (6)   NULL,
    [attendance_number]          INT             NULL,
    [order_commodity_catalog_id] VARCHAR (8000)  NULL,
    [commission_status]          VARCHAR (8000)  NULL,
    [commission_status_time]     DATETIME2 (6)   NULL
);


GO