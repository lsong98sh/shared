CREATE TABLE [VAS_property].[STAGING_view_zones_features_mappings] (
    [id]              INT           NULL,
    [property_id]     INT           NULL,
    [view_zone_id]    INT           NULL,
    [feature_type_id] INT           NULL,
    [grading_value]   INT           NULL,
    [created_at]      DATETIME2 (6) NULL,
    [updated_at]      DATETIME2 (6) NULL,
    [deleted_at]      DATETIME2 (6) NULL
);


GO