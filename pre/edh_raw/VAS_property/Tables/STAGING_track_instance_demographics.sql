CREATE TABLE [VAS_property].[STAGING_track_instance_demographics] (
    [id]              BIGINT        NULL,
    [instance_id]     INT           NULL,
    [datestamp]       DATETIME2 (6) NULL,
    [frame_num]       BIGINT        NULL,
    [view_id]         INT           NULL,
    [objdet_idx]      INT           NULL,
    [track_id]        BIGINT        NULL,
    [gender_group_id] INT           NULL,
    [age_group_id]    INT           NULL,
    [race_group_id]   INT           NULL,
    [timestamp]       INT           NULL,
    [created_at]      DATETIME2 (6) NULL,
    [updated_at]      DATETIME2 (6) NULL,
    [zone_id]         INT           NULL
);


GO