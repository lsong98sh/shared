CREATE TABLE [silver].[silver_fct_trans_sub_order_product_fee_di] (
    [order_no]          VARCHAR (8000) NULL,
    [sub_order_prod_id] BIGINT         NULL,
    [offer_id]          VARCHAR (8000) NULL,
    [tax_rate]          DECIMAL (5, 3) NULL,
    [fee_net_amount]    DECIMAL (8, 2) NULL,
    [tax_amount]        DECIMAL (8, 2) NULL
);


GO