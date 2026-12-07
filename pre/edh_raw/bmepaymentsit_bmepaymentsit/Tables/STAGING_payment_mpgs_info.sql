CREATE TABLE [bmepaymentsit_bmepaymentsit].[STAGING_payment_mpgs_info] (
    [framework_source_name] VARCHAR (8000) NULL,
    [framework_created_eid] BIGINT         NULL,
    [framework_updated_eid] BIGINT         NULL,
    [framework_updated_at]  DATETIME2 (6)  NULL,
    [ID]                    BIGINT         NULL,
    [PAYMENT_SUB_ORDER_ID]  BIGINT         NULL,
    [MONTH]                 INT            NULL,
    [SESSION_ID]            VARCHAR (8000) NULL,
    [TOKEN_ID]              VARCHAR (8000) NULL,
    [SECURITY_ID]           VARCHAR (8000) NULL,
    [XID]                   VARCHAR (8000) NULL,
    [MASKED_CARD]           VARCHAR (8000) NULL,
    [EXPIRY_DATE]           VARCHAR (8000) NULL,
    [SAVE_MEMBER_TOKEN]     VARCHAR (8000) NULL,
    [PAY_BY_NEW_CARD]       VARCHAR (8000) NULL,
    [IS_3DS_TRANSACTION]    VARCHAR (8000) NULL,
    [ACS_ECI]               VARCHAR (8000) NULL,
    [AUTHORIZATION_CODE]    VARCHAR (8000) NULL,
    [CARD_HOLDER_NAME]      VARCHAR (8000) NULL,
    [CREATE_TIME]           DATETIME2 (6)  NULL,
    [UPDATE_TIME]           DATETIME2 (6)  NULL,
    [ACQUIRER_CODE]         VARCHAR (8000) NULL,
    [DONATION_TOKEN]        VARCHAR (8000) NULL
);


GO