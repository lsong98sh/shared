CREATE TABLE [VAS_property].[STAGING_views] (
    [id]          INT            NULL,
    [property_id] INT            NULL,
    [camera_id]   INT            NULL,
    [description] VARCHAR (8000) NULL,
    [is_tracking] BIT            NULL,
    [properties]  VARCHAR (8000) NULL,
    [created_at]  DATETIME2 (6)  NULL,
    [updated_at]  DATETIME2 (6)  NULL,
    [deleted_at]  DATETIME2 (6)  NULL,
    [x]           INT            NULL,
    [y]           INT            NULL,
    [zoom]        INT            NULL
);


GO