CREATE TABLE [VAS_property].[STAGING_floor_unit_group_demographic_summary_hourly] (
    [id]                       BIGINT        NULL,
    [property_id]              INT           NULL,
    [datestamp]                DATETIME2 (6) NULL,
    [timestamp]                DATETIME2 (6) NULL,
    [floor_id]                 INT           NULL,
    [unit_group_id]            INT           NULL,
    [footfall_zo]              INT           NULL,
    [num_dwellers_zo]          INT           NULL,
    [average_dwell_mins_zo]    REAL          NULL,
    [gender_group_id]          INT           NULL,
    [age_group_id]             INT           NULL,
    [race_group_id]            INT           NULL,
    [created_at]               DATETIME2 (6) NULL,
    [updated_at]               DATETIME2 (6) NULL,
    [footfall_percentage_zo]   REAL          NULL,
    [footfall_reid]            INT           NULL,
    [num_dwellers_reid]        INT           NULL,
    [average_dwell_mins_reid]  FLOAT (53)    NULL,
    [footfall_percentage_reid] FLOAT (53)    NULL
);


GO