CREATE TABLE [VAS_property].[STAGING_track_cluster_mapping] (
    [id]                    BIGINT        NULL,
    [instance_id]           INT           NULL,
    [datestamp]             DATETIME2 (6) NULL,
    [view_id]               INT           NULL,
    [cluster_id]            BIGINT        NULL,
    [cluster_idx]           INT           NULL,
    [track_id]              BIGINT        NULL,
    [track_mean_feature_id] BIGINT        NULL,
    [created_at]            DATETIME2 (6) NULL,
    [updated_at]            DATETIME2 (6) NULL
);


GO