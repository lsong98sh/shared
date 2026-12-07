CREATE TABLE [VAS_property].[STAGING_property_entrypoints] (
    [id]              INT           NULL,
    [property_id]     INT           NULL,
    [floor_id]        INT           NULL,
    [entrance_id]     INT           NULL,
    [escalator_id]    INT           NULL,
    [lift_lobby_id]   INT           NULL,
    [created_at]      DATETIME2 (6) NULL,
    [updated_at]      DATETIME2 (6) NULL,
    [deleted_at]      DATETIME2 (6) NULL,
    [entity_floor_id] INT           NULL,
    [zone_id]         INT           NULL
);


GO