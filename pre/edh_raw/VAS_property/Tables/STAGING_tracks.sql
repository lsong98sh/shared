CREATE TABLE [VAS_property].[STAGING_tracks] (
    [instance_id] INT           NULL,
    [datestamp]   DATETIME2 (6) NULL,
    [view_id]     INT           NULL,
    [cluster_id]  BIGINT        NULL,
    [track_id]    BIGINT        NULL,
    [created_at]  DATETIME2 (6) NULL,
    [updated_at]  DATETIME2 (6) NULL
);


GO