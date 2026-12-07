CREATE TABLE [dbo].[audit_pams_ticket_json_rejects] (
    [order_no]               VARCHAR (8000) NULL,
    [sub_order_prod_spec_id] BIGINT         NULL,
    [spec_name]              VARCHAR (8000) NULL,
    [spec_value]             VARCHAR (8000) NULL,
    [reject_reason]          VARCHAR (8000) NULL
);


GO