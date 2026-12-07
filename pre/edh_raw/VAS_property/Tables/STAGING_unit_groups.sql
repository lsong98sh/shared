CREATE TABLE [VAS_property].[STAGING_unit_groups] (
    [id]              INT            NULL,
    [property_id]     INT            NULL,
    [name]            VARCHAR (8000) NULL,
    [type]            VARCHAR (8000) NULL,
    [color]           VARCHAR (8000) NULL,
    [unit_group_code] VARCHAR (8000) NULL,
    [created_at]      DATETIME2 (6)  NULL,
    [updated_at]      DATETIME2 (6)  NULL,
    [deleted_at]      DATETIME2 (6)  NULL
);


GO