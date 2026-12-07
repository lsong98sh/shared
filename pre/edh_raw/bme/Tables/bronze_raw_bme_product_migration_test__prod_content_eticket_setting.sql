CREATE TABLE [bme].[bronze_raw_bme_product_migration_test__prod_content_eticket_setting] (
    [id]               BIGINT         NULL,
    [offer_no]         VARCHAR (8000) NULL,
    [prod_no]          VARCHAR (8000) NULL,
    [template_id]      VARCHAR (8000) NULL,
    [template_desc]    VARCHAR (8000) NULL,
    [valid_type]       VARCHAR (8000) NULL,
    [valid_from]       DATETIME2 (6)  NULL,
    [conditions]       VARCHAR (8000) NULL,
    [htu]              VARCHAR (8000) NULL,
    [tac]              VARCHAR (8000) NULL,
    [status]           INT            NULL,
    [create_time]      DATETIME2 (6)  NULL,
    [update_time]      DATETIME2 (6)  NULL,
    [CONTENT_LANGUAGE] VARCHAR (8000) NULL,
    [valid_to]         DATETIME2 (6)  NULL,
    [valid_to_type]    VARCHAR (8000) NULL,
    [visit_date_days]  VARCHAR (8000) NULL,
    [ITEM_CODE]        VARCHAR (8000) NULL,
    [SUPPRESS_TICKETS] SMALLINT       NULL,
    [CHANNEL_ID]       INT            NULL
);


GO