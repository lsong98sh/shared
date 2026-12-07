CREATE TABLE [VAS_property].[STAGING_person_journey_summary] (
    [id]                      INT           NULL,
    [property_id]             INT           NULL,
    [datestamp]               DATETIME2 (6) NULL,
    [journey_id]              BIGINT        NULL,
    [zone_id]                 INT           NULL,
    [journey_node_first_seen] DATETIME2 (6) NULL,
    [journey_node_last_seen]  DATETIME2 (6) NULL,
    [travel_order]            INT           NULL,
    [dwell_mins]              REAL          NULL,
    [is_dweller]              BIT           NULL,
    [unit_id]                 INT           NULL,
    [entrance_id]             INT           NULL,
    [public_space_id]         INT           NULL,
    [digital_signage_id]      INT           NULL,
    [escalator_id]            INT           NULL,
    [lift_lobby_id]           INT           NULL,
    [created_at]              DATETIME2 (6) NULL,
    [updated_at]              DATETIME2 (6) NULL
);


GO