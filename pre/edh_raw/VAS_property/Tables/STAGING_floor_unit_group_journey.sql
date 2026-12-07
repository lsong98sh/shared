CREATE TABLE [VAS_property].[STAGING_floor_unit_group_journey] (
    [id]              BIGINT         NULL,
    [property_id]     INT            NULL,
    [timestamp]       DATETIME2 (6)  NULL,
    [floor_id]        INT            NULL,
    [floor_name]      VARCHAR (8000) NULL,
    [floor_code]      VARCHAR (8000) NULL,
    [unit_group_id]   INT            NULL,
    [unit_group_name] VARCHAR (8000) NULL,
    [unit_group_code] VARCHAR (8000) NULL,
    [footfall]        INT            NULL,
    [journey_nodes]   VARCHAR (8000) NULL,
    [created_at]      DATETIME2 (6)  NULL,
    [updated_at]      DATETIME2 (6)  NULL
);


GO