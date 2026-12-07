CREATE TABLE [VAS_property].[STAGING_track_features_track_mappings] (
    [id]                BIGINT        NULL,
    [instance_id]       INT           NULL,
    [datestamp]         DATETIME2 (6) NULL,
    [view_id]           INT           NULL,
    [track_id]          BIGINT        NULL,
    [track_features_id] BIGINT        NULL,
    [created_at]        DATETIME2 (6) NULL,
    [updated_at]        DATETIME2 (6) NULL
);


GO