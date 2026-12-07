CREATE TABLE [VAS_property].[STAGING_metric_gaps] (
    [id]           BIGINT         NULL,
    [instance_id]  INT            NULL,
    [datestamp]    DATETIME2 (6)  NULL,
    [cam_id]       INT            NULL,
    [view_zone_id] INT            NULL,
    [gap_start]    INT            NULL,
    [gap_end]      INT            NULL,
    [source]       VARCHAR (8000) NULL,
    [created_at]   DATETIME2 (6)  NULL
);


GO