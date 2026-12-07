CREATE TABLE [VAS_property].[STAGING_unit_journey] (
    [id]            BIGINT         NULL,
    [property_id]   INT            NULL,
    [timestamp]     DATETIME2 (6)  NULL,
    [unit_id]       INT            NULL,
    [unit_name]     VARCHAR (8000) NULL,
    [unit_number]   VARCHAR (8000) NULL,
    [footfall]      INT            NULL,
    [journey_nodes] VARCHAR (8000) NULL,
    [unit_code]     VARCHAR (8000) NULL,
    [created_at]    DATETIME2 (6)  NULL,
    [updated_at]    DATETIME2 (6)  NULL
);


GO