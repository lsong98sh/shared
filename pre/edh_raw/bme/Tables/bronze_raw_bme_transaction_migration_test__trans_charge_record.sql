CREATE TABLE [bme].[bronze_raw_bme_transaction_migration_test__trans_charge_record] (
    [id]                  BIGINT          NULL,
    [order_no]            VARCHAR (8000)  NULL,
    [sub_order_no]        VARCHAR (8000)  NULL,
    [create_time]         DATETIME2 (6)   NULL,
    [result_code]         VARCHAR (8000)  NULL,
    [result_msg]          VARCHAR (8000)  NULL,
    [charge_amount]       DECIMAL (19, 4) NULL,
    [charge_currency]     VARCHAR (8000)  NULL,
    [charge_channel]      VARCHAR (8000)  NULL,
    [token]               VARCHAR (8000)  NULL,
    [external_ref]        VARCHAR (8000)  NULL,
    [status]              VARCHAR (8000)  NULL,
    [type]                VARCHAR (8000)  NULL,
    [rm_code]             VARCHAR (8000)  NULL,
    [rm_msg]              VARCHAR (8000)  NULL,
    [merchant_account]    VARCHAR (8000)  NULL,
    [rel_id]              BIGINT          NULL,
    [update_time]         DATETIME2 (6)   NULL,
    [operator_user_code]  VARCHAR (8000)  NULL,
    [approval_user_code]  VARCHAR (8000)  NULL,
    [operator_user_id]    VARCHAR (8000)  NULL,
    [operator_user_email] VARCHAR (8000)  NULL,
    [approval_user_id]    VARCHAR (8000)  NULL,
    [approval_user_email] VARCHAR (8000)  NULL,
    [confirmation_no]     VARCHAR (8000)  NULL
);


GO