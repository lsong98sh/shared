CREATE TABLE [VAS_property].[STAGING_journey_membership] (
    [run_date]    DATETIME2 (6)  NULL,
    [crop_id]     BIGINT         NULL,
    [tif_id]      BIGINT         NULL,
    [instance_id] BIGINT         NULL,
    [view_id]     BIGINT         NULL,
    [track_id]    BIGINT         NULL,
    [frame_num]   BIGINT         NULL,
    [timestamp]   BIGINT         NULL,
    [objdet_idx]  BIGINT         NULL,
    [piece_uid]   VARCHAR (8000) NULL,
    [segment_id]  BIGINT         NULL,
    [journey_id]  BIGINT         NULL,
    [created_at]  DATETIME2 (6)  NULL,
    [updated_at]  DATETIME2 (6)  NULL,
    [property_id] INT            NULL
);


GO