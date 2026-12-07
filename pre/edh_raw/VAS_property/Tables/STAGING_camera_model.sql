CREATE TABLE [VAS_property].[STAGING_camera_model] (
    [id]               INT            NULL,
    [property_id]      INT            NULL,
    [manufacturer]     INT            NULL,
    [model_name]       VARCHAR (8000) NULL,
    [camera_type_id]   INT            NULL,
    [focal_length_min] FLOAT (53)     NULL,
    [focal_length_max] FLOAT (53)     NULL,
    [field_of_view]    INT            NULL,
    [resolution_mp]    INT            NULL,
    [mounting_height]  INT            NULL,
    [protocol]         VARCHAR (8000) NULL,
    [created_at]       DATETIME2 (6)  NULL,
    [updated_at]       DATETIME2 (6)  NULL
);


GO