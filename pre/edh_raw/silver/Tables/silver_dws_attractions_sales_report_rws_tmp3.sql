CREATE TABLE [silver].[silver_dws_attractions_sales_report_rws_tmp3] (
    [order_no]                    VARCHAR (8000)  NULL,
    [offer_no]                    VARCHAR (8000)  NULL,
    [offer_unit_price]            FLOAT (53)      NULL,
    [offer_qty]                   BIGINT          NULL,
    [offer_fee_net_amount]        FLOAT (53)      NULL,
    [offer_tax_amount]            FLOAT (53)      NULL,
    [offer_commission_fee_amount] DECIMAL (33, 2) NULL,
    [offer_commission_tax_amount] DECIMAL (33, 2) NULL
);


GO