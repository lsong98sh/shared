CREATE TABLE [bme].[bronze_raw_bmereport__report_attraction_attendance] (
    [id]                       BIGINT          NULL,
    [source]                   VARCHAR (8000)  NULL,
    [sales_channel]            VARCHAR (8000)  NULL,
    [ticket_usage_date]        DATETIME2 (6)   NULL,
    [ticket_usage_month]       INT             NULL,
    [theme_park]               VARCHAR (8000)  NULL,
    [plu_code]                 VARCHAR (8000)  NULL,
    [plu_description]          VARCHAR (8000)  NULL,
    [offer_code]               VARCHAR (8000)  NULL,
    [offer_description]        VARCHAR (8000)  NULL,
    [ticket_type]              VARCHAR (8000)  NULL,
    [age_group]                VARCHAR (8000)  NULL,
    [category_type]            VARCHAR (8000)  NULL,
    [category_name]            VARCHAR (8000)  NULL,
    [quantity]                 INT             NULL,
    [ticket_price_exc_gst]     DECIMAL (20, 2) NULL,
    [unit_gst]                 DECIMAL (20, 2) NULL,
    [amount_exc_gst]           DECIMAL (20, 2) NULL,
    [unit_fixed_comm_exc_gst]  DECIMAL (20, 2) NULL,
    [total_fixed_comm_exc_gst] DECIMAL (20, 2) NULL,
    [main_ta_id]               BIGINT          NULL,
    [create_time]              DATETIME2 (6)   NULL,
    [update_time]              DATETIME2 (6)   NULL,
    [package_plu_code]         VARCHAR (8000)  NULL,
    [package_plu_description]  VARCHAR (8000)  NULL,
    [coa]                      VARCHAR (8000)  NULL,
    [day_admission]            VARCHAR (8000)  NULL,
    [theme_park_name]          VARCHAR (8000)  NULL,
    [gst_rate]                 VARCHAR (8000)  NULL
);


GO