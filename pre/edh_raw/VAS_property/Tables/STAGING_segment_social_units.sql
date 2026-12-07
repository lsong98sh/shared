CREATE TABLE [VAS_property].[STAGING_segment_social_units] (
    [id]             BIGINT        NULL,
    [datestamp]      DATETIME2 (6) NULL,
    [instance_id]    INT           NULL,
    [view_id]        INT           NULL,
    [segment_id]     BIGINT        NULL,
    [zone_id]        INT           NULL,
    [timestamp]      INT           NULL,
    [social_unit_id] INT           NULL,
    [created_at]     DATETIME2 (6) NULL,
    [updated_at]     DATETIME2 (6) NULL
);


GO