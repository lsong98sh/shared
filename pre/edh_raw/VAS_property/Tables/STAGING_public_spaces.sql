CREATE TABLE [VAS_property].[STAGING_public_spaces] (
    [id]                INT            NULL,
    [property_id]       INT            NULL,
    [name]              VARCHAR (8000) NULL,
    [public_space_code] VARCHAR (8000) NULL,
    [floor_id]          INT            NULL,
    [created_at]        DATETIME2 (6)  NULL,
    [updated_at]        DATETIME2 (6)  NULL,
    [deleted_at]        DATETIME2 (6)  NULL
);


GO