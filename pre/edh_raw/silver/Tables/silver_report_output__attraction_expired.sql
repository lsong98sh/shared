CREATE TABLE [silver].[silver_report_output__attraction_expired] (
    [source]                   VARCHAR (8000)   NULL,
    [sales_channel]            VARCHAR (8000)   NULL,
    [expired_date]             DATETIME2 (6)    NULL,
    [expired_month]            INT              NULL,
    [theme_park]               VARCHAR (8000)   NULL,
    [plu_code]                 VARCHAR (8000)   NULL,
    [plu_description]          VARCHAR (8000)   NULL,
    [offer_code]               VARCHAR (8000)   NULL,
    [offer_description]        VARCHAR (8000)   NULL,
    [ticket_type]              VARCHAR (8000)   NULL,
    [age_group]                VARCHAR (8000)   NULL,
    [category_type]            VARCHAR (8000)   NULL,
    [category_name]            VARCHAR (8000)   NULL,
    [pams_order_no]            VARCHAR (8000)   NULL,
    [galaxy_order_no]          VARCHAR (8000)   NULL,
    [quantity_sold]            BIGINT           NULL,
    [quantity_expired]         INT              NULL,
    [ticket_price_exc_gst]     DECIMAL (10, 2)  NULL,
    [unit_gst]                 DECIMAL (10, 2)  NULL,
    [amount_exc_gst]           DECIMAL (21, 2)  NULL,
    [unit_fixed_comm_exc_gst]  DECIMAL (21, 13) NULL,
    [total_fixed_comm_exc_gst] DECIMAL (10, 2)  NULL,
    [transaction_type]         VARCHAR (8000)   NULL,
    [main_ta_id]               BIGINT           NULL,
    [create_time]              DATETIME2 (6)    NULL,
    [update_time]              DATETIME2 (6)    NULL,
    [theme_park_name]          VARCHAR (8000)   NULL,
    [gst_rate]                 VARCHAR (8000)   NULL
);


GO