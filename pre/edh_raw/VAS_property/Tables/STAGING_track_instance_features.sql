CREATE TABLE [VAS_property].[STAGING_track_instance_features] (
    [id]          BIGINT         NULL,
    [instance_id] INT            NULL,
    [datestamp]   DATETIME2 (6)  NULL,
    [timestamp]   INT            NULL,
    [frame_num]   BIGINT         NULL,
    [view_id]     INT            NULL,
    [objdet_idx]  INT            NULL,
    [track_id]    BIGINT         NULL,
    [embeddings]  VARCHAR (8000) NULL,
    [created_at]  DATETIME2 (6)  NULL,
    [updated_at]  DATETIME2 (6)  NULL
);


GO