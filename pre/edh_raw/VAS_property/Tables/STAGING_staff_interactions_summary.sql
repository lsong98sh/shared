CREATE TABLE [VAS_property].[STAGING_staff_interactions_summary] (
    [cam_id]                       INT            NULL,
    [view_id]                      INT            NULL,
    [datestamp]                    DATETIME2 (6)  NULL,
    [interaction_id]               BIGINT         NULL,
    [staff_track_id]               INT            NULL,
    [customer_track_ids]           VARCHAR (8000) NULL,
    [staff_timestamp_interval]     VARCHAR (8000) NULL,
    [customer_timestamp_intervals] VARCHAR (8000) NULL,
    [interaction_duration]         INT            NULL,
    [zone_id]                      INT            NULL
);


GO