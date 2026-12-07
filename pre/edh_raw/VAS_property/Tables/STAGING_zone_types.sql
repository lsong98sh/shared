CREATE TABLE [VAS_property].[STAGING_zone_types] (
    [id]            BIGINT         NULL,
    [property_id]   BIGINT         NULL,
    [name]          VARCHAR (8000) NULL,
    [description]   VARCHAR (8000) NULL,
    [dynamic]       BIT            NULL,
    [associated]    BIT            NULL,
    [container]     BIT            NULL,
    [color_id]      BIGINT         NULL,
    [zone_function] VARCHAR (8000) NULL,
    [created_at]    DATETIME2 (6)  NULL,
    [updated_at]    DATETIME2 (6)  NULL
);


GO