CREATE TABLE [VAS_property].[STAGING_floors] (
    [id]                   INT            NULL,
    [property_id]          INT            NULL,
    [name]                 VARCHAR (8000) NULL,
    [order]                INT            NULL,
    [height]               INT            NULL,
    [width]                INT            NULL,
    [raw_img]              VARCHAR (8000) NULL,
    [processed_img]        VARCHAR (8000) NULL,
    [processed_img_width]  INT            NULL,
    [processed_img_height] INT            NULL,
    [floor_code]           VARCHAR (8000) NULL,
    [created_at]           DATETIME2 (6)  NULL,
    [updated_at]           DATETIME2 (6)  NULL
);


GO