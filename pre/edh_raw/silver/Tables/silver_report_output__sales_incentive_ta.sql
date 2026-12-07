CREATE TABLE [silver].[silver_report_output__sales_incentive_ta] (
    [source]                 VARCHAR (8000) NULL,
    [country_of_residence]   VARCHAR (8000) NULL,
    [offer_code]             VARCHAR (8000) NULL,
    [pams_booking_id]        VARCHAR (8000) NULL,
    [galaxy_order_id]        VARCHAR (8000) NULL,
    [theme_park]             VARCHAR (8000) NULL,
    [visit_year]             VARCHAR (8000) NULL,
    [visit_month]            VARCHAR (8000) NULL,
    [visit_start_date]       VARCHAR (8000) NULL,
    [show_time]              VARCHAR (8000) NULL,
    [order_open_year]        VARCHAR (8000) NULL,
    [order_open_month]       VARCHAR (8000) NULL,
    [order_int_month]        VARCHAR (8000) NULL,
    [order_open_date]        VARCHAR (8000) NULL,
    [order_status]           VARCHAR (8000) NULL,
    [age_group]              VARCHAR (8000) NULL,
    [main_ta_id]             BIGINT         NULL,
    [create_time]            DATETIME2 (6)  NULL,
    [update_time]            DATETIME2 (6)  NULL,
    [offer_name]             VARCHAR (8000) NULL,
    [incentive_scheme_name]  VARCHAR (8000) NULL,
    [order_type]             VARCHAR (8000) NULL,
    [offer_quantity_ordered] FLOAT (53)     NULL,
    [theme_park_name]        VARCHAR (8000) NULL,
    [customer_name]          VARCHAR (8000) NULL,
    [customer_id]            BIGINT         NULL,
    [sub_customer_name]      VARCHAR (8000) NULL,
    [sub_customer_id]        VARCHAR (8000) NULL
);


GO