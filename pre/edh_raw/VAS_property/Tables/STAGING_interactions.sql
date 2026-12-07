CREATE TABLE [VAS_property].[STAGING_interactions] (
    [id]                  BIGINT         NULL,
    [cam_id]              INT            NULL,
    [view_id]             INT            NULL,
    [datestamp]           DATETIME2 (6)  NULL,
    [track_ids]           VARCHAR (8000) NULL,
    [interaction_time]    INT            NULL,
    [timestamp_intervals] VARCHAR (8000) NULL
);


GO