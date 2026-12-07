CREATE TABLE [bme].[bronze_raw_bmereport__report_package_capacity] (
    [id]                         BIGINT         NULL,
    [product_no]                 VARCHAR (8000) NULL,
    [product_name]               VARCHAR (8000) NULL,
    [sales_channel]              VARCHAR (8000) NULL,
    [channel]                    VARCHAR (8000) NULL,
    [offer_type]                 VARCHAR (8000) NULL,
    [offer_no]                   VARCHAR (8000) NULL,
    [txn_id]                     VARCHAR (8000) NULL,
    [txn_date]                   DATETIME2 (6)  NULL,
    [txn_month]                  INT            NULL,
    [visit_date_from]            DATETIME2 (6)  NULL,
    [visit_date_to]              DATETIME2 (6)  NULL,
    [promotion_code]             VARCHAR (8000) NULL,
    [package_code]               VARCHAR (8000) NULL,
    [package_name]               VARCHAR (8000) NULL,
    [allotment_type]             VARCHAR (8000) NULL,
    [total_allocated]            INT            NULL,
    [allocated_unit]             VARCHAR (8000) NULL,
    [total_sales]                INT            NULL,
    [balance]                    INT            NULL,
    [reservation_type]           VARCHAR (8000) NULL,
    [sales_by_wcms]              INT            NULL,
    [sales_by_call_center]       INT            NULL,
    [sales_by_counter_sales]     INT            NULL,
    [sales_by_membership_portal] INT            NULL,
    [create_time]                DATETIME2 (6)  NULL,
    [update_time]                DATETIME2 (6)  NULL
);


GO