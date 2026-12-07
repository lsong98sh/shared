CREATE TABLE [VAS_property].[STAGING_cluster_demographics] (
    [id]              BIGINT        NULL,
    [property_id]     INT           NULL,
    [datestamp]       DATETIME2 (6) NULL,
    [journey_id]      BIGINT        NULL,
    [gender_group_id] INT           NULL,
    [age_group_id]    INT           NULL,
    [race_group_id]   INT           NULL,
    [created_at]      DATETIME2 (6) NULL,
    [updated_at]      DATETIME2 (6) NULL
);


GO