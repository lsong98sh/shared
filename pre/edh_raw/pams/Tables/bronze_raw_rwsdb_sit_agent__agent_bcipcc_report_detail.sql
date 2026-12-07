CREATE TABLE [pams].[bronze_raw_rwsdb_sit_agent__agent_bcipcc_report_detail] (
    [id]                BIGINT          NULL,
    [invoice_no]        VARCHAR (8000)  NULL,
    [order_no]          VARCHAR (8000)  NULL,
    [commission_amount] DECIMAL (23, 2) NULL,
    [create_time]       DATETIME2 (6)   NULL
);


GO