CREATE TABLE [bme].[bronze_raw_bme_product_migration_test__prod_config_offer_channel_relationship] (
    [ID]                    BIGINT         NULL,
    [OFFER_NO]              VARCHAR (8000) NULL,
    [CHANNEL_ID]            BIGINT         NULL,
    [CREATE_TIME]           DATETIME2 (6)  NULL,
    [UPDATE_TIME]           DATETIME2 (6)  NULL,
    [audit_status]          VARCHAR (8000) NULL,
    [publish_time]          DATETIME2 (6)  NULL,
    [unpublish_time]        DATETIME2 (6)  NULL,
    [publish_flag]          VARCHAR (8000) NULL,
    [CHANNEL_API]           SMALLINT       NULL,
    [CHANNEL_PORTAL]        SMALLINT       NULL,
    [BACKUP_UNPUBLISH_TIME] DATETIME2 (6)  NULL
);


GO