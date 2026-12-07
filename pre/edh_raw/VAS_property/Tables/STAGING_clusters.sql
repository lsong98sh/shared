CREATE TABLE [VAS_property].[STAGING_clusters] (
    [id]          BIGINT        NULL,
    [property_id] INT           NULL,
    [datestamp]   DATETIME2 (6) NULL,
    [cluster_idx] INT           NULL,
    [created_at]  DATETIME2 (6) NULL,
    [updated_at]  DATETIME2 (6) NULL
);


GO