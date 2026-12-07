CREATE TABLE [silver].[silver_pams_agent_commission_fee_amount_refund_tmp] (
    [order_no]               VARCHAR (8000)  NULL,
    [trans_type]             VARCHAR (8000)  NULL,
    [relation_order_no]      VARCHAR (8000)  NULL,
    [commission_fee_amount]  DECIMAL (13, 2) NULL,
    [commission_tax_amount]  DECIMAL (13, 2) NULL,
    [commission_status_time] VARCHAR (8000)  NULL,
    [commission_status]      VARCHAR (8000)  NULL,
    [commission_type]        VARCHAR (8000)  NULL,
    [fee_id]                 VARCHAR (8000)  NULL
);


GO