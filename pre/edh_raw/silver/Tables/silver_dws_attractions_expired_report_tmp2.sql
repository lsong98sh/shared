CREATE TABLE [silver].[silver_dws_attractions_expired_report_tmp2] (
    [rws_order_no]            VARCHAR (8000)  NULL,
    [channel_name]            VARCHAR (8000)  NULL,
    [ticket_expired_date]     DATETIME2 (6)   NULL,
    [theme_park]              VARCHAR (8000)  NULL,
    [theme_park_name]         VARCHAR (8000)  NULL,
    [plu_code]                VARCHAR (8000)  NULL,
    [plu_description]         VARCHAR (8000)  NULL,
    [ticket_type]             VARCHAR (8000)  NULL,
    [age_group]               VARCHAR (8000)  NULL,
    [quantity]                INT             NULL,
    [ticket_price_exc_gst]    DECIMAL (10, 2) NULL,
    [gst_amount]              DECIMAL (10, 2) NULL,
    [fixed_comm_exc_gst]      DECIMAL (10, 2) NULL,
    [trans_channel]           VARCHAR (8000)  NULL,
    [OFFER_IDENTIFIER]        VARCHAR (8000)  NULL,
    [content_value]           VARCHAR (8000)  NULL,
    [offer_no]                VARCHAR (8000)  NULL,
    [offer_qty]               INT             NULL,
    [category]                VARCHAR (8000)  NULL,
    [order_no]                VARCHAR (8000)  NULL,
    [pkg_plu]                 VARCHAR (8000)  NULL,
    [pkg_PluDescription]      VARCHAR (8000)  NULL,
    [DICT_NAME_category_name] VARCHAR (8000)  NULL,
    [trans_type]              VARCHAR (8000)  NULL,
    [main_ta_id]              BIGINT          NULL
);


GO