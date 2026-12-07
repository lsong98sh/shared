CREATE TABLE [VAS_property].[STAGING_escalator_zone_mappings] (
    [id]           INT            NULL,
    [property_id]  INT            NULL,
    [escalator_id] INT            NULL,
    [zone_id]      INT            NULL,
    [position]     VARCHAR (8000) NULL,
    [created_at]   DATETIME2 (6)  NULL,
    [updated_at]   DATETIME2 (6)  NULL,
    [deleted_at]   DATETIME2 (6)  NULL
);


GO