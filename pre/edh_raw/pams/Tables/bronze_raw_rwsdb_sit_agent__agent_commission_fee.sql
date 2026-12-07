CREATE TABLE [pams].[bronze_raw_rwsdb_sit_agent__agent_commission_fee] (
    [ID]                     BIGINT          NULL,
    [fee_id]                 VARCHAR (8000)  NULL,
    [agent_id]               VARCHAR (8000)  NULL,
    [order_no]               VARCHAR (8000)  NULL,
    [commission_type]        VARCHAR (8000)  NULL,
    [commission_fee_amount]  DECIMAL (13, 2) NULL,
    [commission_tax_amount]  DECIMAL (13, 2) NULL,
    [commission_status]      VARCHAR (8000)  NULL,
    [commission_status_time] DATETIME2 (6)   NULL,
    [description]            VARCHAR (8000)  NULL,
    [create_time]            DATETIME2 (6)   NULL,
    [tpl_id]                 VARCHAR (8000)  NULL,
    [fee_start_date]         DATETIME2 (6)   NULL,
    [fee_end_date]           DATETIME2 (6)   NULL,
    [status]                 VARCHAR (8000)  NULL,
    [status_time]            DATETIME2 (6)   NULL,
    [report_file]            VARCHAR (8000)  NULL,
    [report_file_path]       VARCHAR (8000)  NULL,
    [calculation_cycle]      VARCHAR (8000)  NULL,
    [COMMISSION_GST_AMOUNT]  DECIMAL (13, 2) NULL,
    [file_status]            VARCHAR (8000)  NULL,
    [file_source_name]       VARCHAR (8000)  NULL
);


GO