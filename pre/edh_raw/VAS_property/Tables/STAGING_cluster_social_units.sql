CREATE TABLE [VAS_property].[STAGING_cluster_social_units] (
    [id]             BIGINT        NULL,
    [property_id]    INT           NULL,
    [datestamp]      DATETIME2 (6) NULL,
    [social_unit_id] INT           NULL,
    [journey_id]     BIGINT        NULL,
    [created_at]     DATETIME2 (6) NULL,
    [updated_at]     DATETIME2 (6) NULL
);


GO