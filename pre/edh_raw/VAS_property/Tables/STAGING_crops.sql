CREATE TABLE [VAS_property].[STAGING_crops] (
    [id]            BIGINT         NULL,
    [instance_id]   INT            NULL,
    [datestamp]     DATETIME2 (6)  NULL,
    [timestamp]     INT            NULL,
    [frame_num]     BIGINT         NULL,
    [view_id]       INT            NULL,
    [objdet_idx]    BIGINT         NULL,
    [track_id]      BIGINT         NULL,
    [x1]            INT            NULL,
    [x2]            INT            NULL,
    [y1]            INT            NULL,
    [y2]            INT            NULL,
    [crop_filepath] VARCHAR (8000) NULL,
    [created_at]    DATETIME2 (6)  NULL,
    [updated_at]    DATETIME2 (6)  NULL
);


GO