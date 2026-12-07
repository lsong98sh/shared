CREATE TABLE [VAS_property].[STAGING_property_journey] (
    [id]            BIGINT         NULL,
    [property_id]   INT            NULL,
    [timestamp]     DATETIME2 (6)  NULL,
    [footfall]      INT            NULL,
    [journey_nodes] VARCHAR (8000) NULL,
    [property_code] VARCHAR (8000) NULL,
    [created_at]    DATETIME2 (6)  NULL,
    [updated_at]    DATETIME2 (6)  NULL
);


GO