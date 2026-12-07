CREATE TABLE [bme].[bronze_raw_bme_transaction_migration_test__trans_order_offer] (
    [offer_id]          BIGINT         NULL,
    [order_no]          VARCHAR (8000) NULL,
    [offer_type]        VARCHAR (8000) NULL,
    [offer_no]          VARCHAR (8000) NULL,
    [offer_name]        VARCHAR (8000) NULL,
    [offer_qty]         INT            NULL,
    [offer_basic_price] DECIMAL (8, 2) NULL,
    [trans_month]       INT            NULL,
    [create_time]       DATETIME2 (6)  NULL,
    [price_rule_id]     BIGINT         NULL,
    [offer_mark]        SMALLINT       NULL,
    [offer_group]       VARCHAR (8000) NULL
);


GO