CREATE TABLE [VAS_property].[STAGING_view_zones] (
    [id]          INT            NULL,
    [property_id] INT            NULL,
    [zone_id]     INT            NULL,
    [view_id]     INT            NULL,
    [points]      VARCHAR (8000) NULL,
    [created_at]  DATETIME2 (6)  NULL,
    [updated_at]  DATETIME2 (6)  NULL,
    [deleted_at]  DATETIME2 (6)  NULL
);


GO