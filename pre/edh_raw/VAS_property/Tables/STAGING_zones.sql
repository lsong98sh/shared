CREATE TABLE [VAS_property].[STAGING_zones] (
    [id]            INT            NULL,
    [property_id]   INT            NULL,
    [floor_id]      INT            NULL,
    [zone_type_id]  INT            NULL,
    [unit]          VARCHAR (8000) NULL,
    [unit_number]   VARCHAR (8000) NULL,
    [name]          VARCHAR (8000) NULL,
    [type]          VARCHAR (8000) NULL,
    [class]         VARCHAR (8000) NULL,
    [zone_coverage] INT            NULL,
    [points]        VARCHAR (8000) NULL,
    [created_at]    DATETIME2 (6)  NULL,
    [updated_at]    DATETIME2 (6)  NULL,
    [deleted_at]    DATETIME2 (6)  NULL
);


GO