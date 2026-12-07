CREATE TABLE [silver].[silver_dws_attractions_sales_sum_tmp4] (
    [order_no]                  VARCHAR (8000)  NULL,
    [offer_no]                  VARCHAR (8000)  NULL,
    [fee_id]                    VARCHAR (8000)  NULL,
    [sum_fee_net_amount]        FLOAT (53)      NULL,
    [sum_tax_amount]            FLOAT (53)      NULL,
    [sum_commission_fee_amount] DECIMAL (38, 2) NULL,
    [sum_commission_tax_amount] DECIMAL (38, 2) NULL
);


GO