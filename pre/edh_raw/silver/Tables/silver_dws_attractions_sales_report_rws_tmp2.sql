CREATE TABLE [silver].[silver_dws_attractions_sales_report_rws_tmp2] (
    [order_no]                  VARCHAR (8000)  NULL,
    [offer_id]                  BIGINT          NULL,
    [offer_no]                  VARCHAR (8000)  NULL,
    [offer_name]                VARCHAR (8000)  NULL,
    [offer_qty]                 INT             NULL,
    [offer_price]               FLOAT (53)      NULL,
    [offer_unit_price]          FLOAT (53)      NULL,
    [sum_fee_net_amount]        FLOAT (53)      NULL,
    [sum_tax_amount]            FLOAT (53)      NULL,
    [sum_commission_fee_amount] DECIMAL (23, 2) NULL,
    [sum_commission_tax_amount] DECIMAL (23, 2) NULL
);


GO