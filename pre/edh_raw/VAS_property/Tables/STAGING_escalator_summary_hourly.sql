CREATE TABLE [VAS_property].[STAGING_escalator_summary_hourly] (
    [id]                      BIGINT        NULL,
    [property_id]             INT           NULL,
    [escalator_id]            INT           NULL,
    [footfall_zo_ingress]     INT           NULL,
    [num_dwellers_zo]         INT           NULL,
    [average_dwell_mins_zo]   REAL          NULL,
    [timestamp]               DATETIME2 (6) NULL,
    [datestamp]               DATETIME2 (6) NULL,
    [created_at]              DATETIME2 (6) NULL,
    [updated_at]              DATETIME2 (6) NULL,
    [footfall_reid]           INT           NULL,
    [num_dwellers_reid]       INT           NULL,
    [average_dwell_mins_reid] FLOAT (53)    NULL,
    [engagement_rate_reid]    FLOAT (53)    NULL,
    [footfall_zo_egress]      INT           NULL
);


GO