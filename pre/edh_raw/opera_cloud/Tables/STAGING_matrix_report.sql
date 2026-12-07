CREATE TABLE [opera_cloud].[STAGING_matrix_report] (
    [framework_source_name]                                                                                                    VARCHAR (8000) NULL,
    [framework_created_eid]                                                                                                    BIGINT         NULL,
    [framework_updated_eid]                                                                                                    BIGINT         NULL,
    [framework_updated_at]                                                                                                     DATETIME2 (6)  NULL,
    [MATRIX_REPORT.LIST_G_CROSS.G_CROSS.LIST_G_VERTICAL_CODE.G_VERTICAL_CODE.VERTICAL_ORDER]                                   BIGINT         NULL,
    [MATRIX_REPORT.LIST_G_CROSS.G_CROSS.LIST_G_VERTICAL_CODE.G_VERTICAL_CODE.VERTICAL_CODE]                                    VARCHAR (8000) NULL,
    [MATRIX_REPORT.LIST_G_CROSS.G_CROSS.LIST_G_VERTICAL_CODE.G_VERTICAL_CODE.VERTICAL_DESCRIPTION]                             VARCHAR (8000) NULL,
    [MATRIX_REPORT.LIST_G_CROSS.G_CROSS.LIST_G_VERTICAL_CODE.G_VERTICAL_CODE.PRINT_LINE_YN]                                    VARCHAR (8000) NULL,
    [MATRIX_REPORT.LIST_G_CROSS.G_CROSS.LIST_G_VERTICAL_CODE.G_VERTICAL_CODE.IS_TOTAL_YN]                                      VARCHAR (8000) NULL,
    [MATRIX_REPORT.LIST_G_CROSS.G_CROSS.LIST_G_VERTICAL_CODE.G_VERTICAL_CODE.LIST_G_VALUE_CODE.G_VALUE_CODE.VALUE_ORDER]       BIGINT         NULL,
    [MATRIX_REPORT.LIST_G_CROSS.G_CROSS.LIST_G_VERTICAL_CODE.G_VERTICAL_CODE.LIST_G_VALUE_CODE.G_VALUE_CODE.VALUE_CODE]        VARCHAR (8000) NULL,
    [MATRIX_REPORT.LIST_G_CROSS.G_CROSS.LIST_G_VERTICAL_CODE.G_VERTICAL_CODE.LIST_G_VALUE_CODE.G_VALUE_CODE.VALUE_DESCRIPTION] VARCHAR (8000) NULL,
    [MATRIX_REPORT.CF_LOGO]                                                                                                    VARCHAR (8000) NULL,
    [MATRIX_REPORT.CF_HORTYPEDESC]                                                                                             VARCHAR (8000) NULL,
    [MATRIX_REPORT.CF_VERTYPEDESC]                                                                                             VARCHAR (8000) NULL
);


GO