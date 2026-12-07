CREATE TABLE [opera_cloud].[financial_payments_and_revenue] (
    [framework_source_name] VARCHAR (8000) NULL,
    [framework_created_eid] BIGINT         NULL,
    [framework_updated_eid] BIGINT         NULL,
    [framework_updated_at]  DATETIME2 (6)  NULL,
    [last_year]             VARCHAR (8000) NULL,
    [grp1_sort_col1]        VARCHAR (8000) NULL,
    [grp1_sort_col2]        VARCHAR (8000) NULL,
    [tc_group]              VARCHAR (8000) NULL,
    [grp2_sort_col1]        VARCHAR (8000) NULL,
    [grp2_sort_col2]        VARCHAR (8000) NULL,
    [tc_subgroup]           VARCHAR (8000) NULL,
    [sort_trx_code]         VARCHAR (8000) NULL,
    [trx_code]              VARCHAR (8000) NULL,
    [description]           VARCHAR (8000) NULL,
    [heading_order]         BIGINT         NULL,
    [heading1]              VARCHAR (8000) NULL,
    [header_year]           BIGINT         NULL,
    [heading2]              VARCHAR (8000) NULL,
    [trx_type]              VARCHAR (8000) NULL,
    [amount]                FLOAT (53)     NULL,
    [cur_amount]            FLOAT (53)     NULL,
    [logo]                  VARCHAR (8000) NULL,
    [amount_default]        BIGINT         NULL
);


GO