CREATE TABLE [opera_cloud].[STAGING_financial_payments_and_revenue] (
    [framework_source_name]                                                                                    VARCHAR (8000) NULL,
    [framework_created_eid]                                                                                    BIGINT         NULL,
    [framework_updated_eid]                                                                                    BIGINT         NULL,
    [framework_updated_at]                                                                                     DATETIME2 (6)  NULL,
    [FINDEPTCODES.LIST_G_LAST_YEAR.G_LAST_YEAR.LAST_YEAR]                                                      VARCHAR (8000) NULL,
    [FINDEPTCODES.LIST_G_LAST_YEAR.G_LAST_YEAR.LIST_G_CROSS.G_CROSS.LIST_G_TC_GROUP.G_TC_GROUP.GRP1_SORT_COL1] VARCHAR (8000) NULL,
    [FINDEPTCODES.LIST_G_LAST_YEAR.G_LAST_YEAR.LIST_G_CROSS.G_CROSS.LIST_G_TC_GROUP.G_TC_GROUP.GRP1_SORT_COL2] VARCHAR (8000) NULL,
    [FINDEPTCODES.LIST_G_LAST_YEAR.G_LAST_YEAR.LIST_G_CROSS.G_CROSS.LIST_G_TC_GROUP.G_TC_GROUP.TC_GROUP]       VARCHAR (8000) NULL,
    [FINDEPTCODES.LOGO]                                                                                        VARCHAR (8000) NULL,
    [FINDEPTCODES.AMOUNT_DEFAULT]                                                                              BIGINT         NULL
);


GO