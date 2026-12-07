CREATE TABLE [VAS_property].[STAGING_lifts] (
    [id]              INT            NULL,
    [property_id]     INT            NULL,
    [name]            VARCHAR (8000) NULL,
    [bottom_floor_id] INT            NULL,
    [top_floor_id]    INT            NULL,
    [lift_code]       VARCHAR (8000) NULL,
    [created_at]      DATETIME2 (6)  NULL,
    [updated_at]      DATETIME2 (6)  NULL,
    [deleted_at]      DATETIME2 (6)  NULL
);


GO