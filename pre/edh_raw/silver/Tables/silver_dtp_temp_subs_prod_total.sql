CREATE TABLE [silver].[silver_dtp_temp_subs_prod_total] (
    [sub_order_prod_id] BIGINT          NULL,
    [order_no]          VARCHAR (8000)  NULL,
    [offer_no]          VARCHAR (8000)  NULL,
    [product_name]      VARCHAR (8000)  NULL,
    [product_no]        VARCHAR (8000)  NULL,
    [unit_price]        DECIMAL (8, 2)  NULL,
    [inure_time]        VARCHAR (8000)  NULL,
    [expire_time]       VARCHAR (8000)  NULL,
    [product_qty]       BIGINT          NULL,
    [subtotal]          DECIMAL (18, 2) NULL,
    [offer_id]          BIGINT          NULL
);


GO