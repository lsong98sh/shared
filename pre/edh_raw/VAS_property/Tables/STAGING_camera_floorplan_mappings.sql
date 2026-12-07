CREATE TABLE [VAS_property].[STAGING_camera_floorplan_mappings] (
    [id]          INT           NULL,
    [floor_id]    INT           NULL,
    [cam_id]      INT           NULL,
    [zone_x1]     FLOAT (53)    NULL,
    [zone_y1]     FLOAT (53)    NULL,
    [zone_x2]     FLOAT (53)    NULL,
    [zone_y2]     FLOAT (53)    NULL,
    [cam_view_x1] FLOAT (53)    NULL,
    [cam_view_y1] FLOAT (53)    NULL,
    [cam_view_x2] FLOAT (53)    NULL,
    [cam_view_y2] FLOAT (53)    NULL,
    [created_at]  DATETIME2 (6) NULL,
    [updated_at]  DATETIME2 (6) NULL
);


GO