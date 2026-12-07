CREATE TABLE [VAS_property].[STAGING_zone_occupancy] (
    [id]          BIGINT        NULL,
    [instance_id] INT           NULL,
    [datestamp]   DATETIME2 (6) NULL,
    [timestamp]   INT           NULL,
    [view_id]     INT           NULL,
    [zone_id]     INT           NULL,
    [ingress]     INT           NULL,
    [egress]      INT           NULL,
    [created_at]  DATETIME2 (6) NULL,
    [updated_at]  DATETIME2 (6) NULL
);


GO