CREATE TABLE [VAS_property].[STAGING_public_space_zone_mappings] (
    [id]              INT           NULL,
    [property_id]     INT           NULL,
    [public_space_id] INT           NULL,
    [zone_id]         INT           NULL,
    [created_at]      DATETIME2 (6) NULL,
    [updated_at]      DATETIME2 (6) NULL,
    [deleted_at]      DATETIME2 (6) NULL
);


GO