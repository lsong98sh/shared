CREATE TABLE [VAS_property].[STAGING_camera_uptimes] (
    [id]                    BIGINT        NULL,
    [property_id]           INT           NULL,
    [timestamp]             DATETIME2 (6) NULL,
    [cam_id]                INT           NULL,
    [camera_status_type_id] INT           NULL,
    [connection_attempt]    SMALLINT      NULL,
    [next_connection]       DATETIME2 (6) NULL
);


GO