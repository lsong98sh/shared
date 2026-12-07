CREATE TABLE [VAS_property].[STAGING_view_zone_occupancy_summary_fivemin] (
    [id]          BIGINT        NULL,
    [property_id] INT           NULL,
    [view_id]     INT           NULL,
    [zone_id]     INT           NULL,
    [datestamp]   DATETIME2 (6) NULL,
    [timestamp]   DATETIME2 (6) NULL,
    [ingress]     INT           NULL,
    [egress]      INT           NULL,
    [created_at]  DATETIME2 (6) NULL,
    [updated_at]  DATETIME2 (6) NULL
);


GO