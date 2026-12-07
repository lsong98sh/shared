CREATE TABLE [VAS_property].[STAGING_escalators] (
    [id]                INT            NULL,
    [property_id]       INT            NULL,
    [name]              VARCHAR (8000) NULL,
    [bottom_floor_id]   INT            NULL,
    [top_floor_id]      INT            NULL,
    [ascending]         BIT            NULL,
    [escalator_code]    VARCHAR (8000) NULL,
    [created_at]        DATETIME2 (6)  NULL,
    [updated_at]        DATETIME2 (6)  NULL,
    [deleted_at]        DATETIME2 (6)  NULL,
    [other_side_esc_id] INT            NULL
);


GO