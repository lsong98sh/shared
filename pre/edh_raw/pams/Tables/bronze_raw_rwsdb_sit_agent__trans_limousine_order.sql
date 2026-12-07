CREATE TABLE [pams].[bronze_raw_rwsdb_sit_agent__trans_limousine_order] (
    [id]                BIGINT         NULL,
    [order_no]          VARCHAR (8000) NULL,
    [trans_type]        VARCHAR (8000) NULL,
    [trans_channel]     VARCHAR (8000) NULL,
    [trans_status]      VARCHAR (8000) NULL,
    [trans_result_desc] VARCHAR (8000) NULL,
    [trans_time]        DATETIME2 (6)  NULL,
    [trans_fee]         DECIMAL (8, 2) NULL,
    [revise_time]       DATETIME2 (6)  NULL,
    [cancel_time]       DATETIME2 (6)  NULL,
    [trans_month]       INT            NULL,
    [payment_mode]      VARCHAR (8000) NULL,
    [comments]          VARCHAR (8000) NULL,
    [create_user_id]    BIGINT         NULL,
    [update_user_id]    BIGINT         NULL,
    [relation_order_no] VARCHAR (8000) NULL,
    [external_order_no] VARCHAR (8000) NULL,
    [create_time]       DATETIME2 (6)  NULL,
    [update_time]       DATETIME2 (6)  NULL
);


GO