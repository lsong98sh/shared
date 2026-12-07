CREATE TABLE [silver].[silver_fct_agent_commission_fee_commodity_di] (
    [fee_id]                 VARCHAR (8000)  NULL,
    [order_no]               VARCHAR (8000)  NULL,
    [commodity_inst_id]      VARCHAR (8000)  NULL,
    [commodity_spec_id]      VARCHAR (8000)  NULL,
    [commission_fee_amount]  DECIMAL (13, 2) NULL,
    [commission_tax_amount]  DECIMAL (13, 2) NULL,
    [attendance_number]      INT             NULL,
    [status]                 VARCHAR (8000)  NULL,
    [commission_type]        VARCHAR (8000)  NULL,
    [commission_status]      VARCHAR (8000)  NULL,
    [commission_status_time] DATETIME2 (6)   NULL,
    [commodity_status]       VARCHAR (8000)  NULL,
    [commodity_status_time]  DATETIME2 (6)   NULL,
    [FixedGstSpeedTypeKey]   VARCHAR (8000)  NULL,
    [FixedSpeedTypeKey]      VARCHAR (8000)  NULL
);


GO