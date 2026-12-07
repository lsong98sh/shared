CREATE TABLE [VAS_property].[STAGING_zone_occupancy_summary_hourly] (
    [id]                 BIGINT        NULL,
    [property_id]        INT           NULL,
    [datestamp]          DATETIME2 (6) NULL,
    [timestamp]          DATETIME2 (6) NULL,
    [zone_id]            INT           NULL,
    [unit_id]            INT           NULL,
    [entrance_id]        INT           NULL,
    [public_space_id]    INT           NULL,
    [digital_signage_id] INT           NULL,
    [escalator_id]       INT           NULL,
    [lift_lobby_id]      INT           NULL,
    [ingress]            INT           NULL,
    [egress]             INT           NULL,
    [created_at]         DATETIME2 (6) NULL,
    [updated_at]         DATETIME2 (6) NULL,
    [view_id]            INT           NULL
);


GO