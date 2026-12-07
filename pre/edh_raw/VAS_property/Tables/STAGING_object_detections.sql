CREATE TABLE [VAS_property].[STAGING_object_detections] (
    [id]                   BIGINT        NULL,
    [instance_id]          INT           NULL,
    [datestamp]            DATETIME2 (6) NULL,
    [timestamp]            INT           NULL,
    [cluster_id]           BIGINT        NULL,
    [frame_num]            BIGINT        NULL,
    [view_id]              INT           NULL,
    [objdet_idx]           INT           NULL,
    [track_id]             BIGINT        NULL,
    [track_feature_id]     BIGINT        NULL,
    [track_demographic_id] BIGINT        NULL,
    [created_at]           DATETIME2 (6) NULL,
    [updated_at]           DATETIME2 (6) NULL
);


GO