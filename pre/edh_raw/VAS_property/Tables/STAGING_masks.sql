CREATE TABLE [VAS_property].[STAGING_masks] (
    [id]         INT            NULL,
    [cam_id]     INT            NULL,
    [points]     VARCHAR (8000) NULL,
    [created_at] DATETIME2 (6)  NULL,
    [deleted_at] DATETIME2 (6)  NULL
);


GO