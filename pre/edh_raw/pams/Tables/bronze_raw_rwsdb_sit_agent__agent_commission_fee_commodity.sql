CREATE TABLE [pams].[bronze_raw_rwsdb_sit_agent__agent_commission_fee_commodity] (
    [ID]                    BIGINT          NULL,
    [fee_id]                VARCHAR (8000)  NULL,
    [tpl_id]                VARCHAR (8000)  NULL,
    [commission_type]       VARCHAR (8000)  NULL,
    [commission_fee_amount] DECIMAL (13, 2) NULL,
    [commission_tax_amount] DECIMAL (13, 2) NULL,
    [order_no]              VARCHAR (8000)  NULL,
    [commodity_type]        VARCHAR (8000)  NULL,
    [commodity_spec_id]     VARCHAR (8000)  NULL,
    [commodity_inst_id]     VARCHAR (8000)  NULL,
    [commodity_fee_amount]  DECIMAL (13, 2) NULL,
    [attendance_number]     INT             NULL,
    [commodity_catalog_id]  VARCHAR (8000)  NULL,
    [COMMISSION_GST_AMOUNT] DECIMAL (13, 2) NULL
);


GO