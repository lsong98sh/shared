CREATE TABLE [VAS_property].[STAGING_lift_lobby_lift_mappings] (
    [id]            INT           NULL,
    [property_id]   INT           NULL,
    [lift_lobby_id] INT           NULL,
    [lift_id]       INT           NULL,
    [created_at]    DATETIME2 (6) NULL,
    [updated_at]    DATETIME2 (6) NULL,
    [deleted_at]    DATETIME2 (6) NULL
);


GO