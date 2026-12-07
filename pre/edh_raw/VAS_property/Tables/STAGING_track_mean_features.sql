CREATE TABLE [VAS_property].[STAGING_track_mean_features] (
    [id]          BIGINT         NULL,
    [instance_id] INT            NULL,
    [datestamp]   DATETIME2 (6)  NULL,
    [view_id]     INT            NULL,
    [track_id]    BIGINT         NULL,
    [embeddings]  VARCHAR (8000) NULL,
    [created_at]  DATETIME2 (6)  NULL,
    [updated_at]  DATETIME2 (6)  NULL
);


GO