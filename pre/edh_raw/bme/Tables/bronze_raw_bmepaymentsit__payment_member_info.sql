CREATE TABLE [bme].[bronze_raw_bmepaymentsit__payment_member_info] (
    [ID]               BIGINT         NULL,
    [MEMBER_TYPE]      VARCHAR (8000) NULL,
    [MEMBER_NO]        VARCHAR (8000) NULL,
    [MPGS_TOKEN]       VARCHAR (8000) NULL,
    [CARD_TYPE]        VARCHAR (8000) NULL,
    [MASKED_CARD]      VARCHAR (8000) NULL,
    [EXPIRY_DATE]      VARCHAR (8000) NULL,
    [CARD_HOLDER_NAME] VARCHAR (8000) NULL,
    [CREATE_TIME]      DATETIME2 (6)  NULL,
    [UPDATE_TIME]      DATETIME2 (6)  NULL
);


GO