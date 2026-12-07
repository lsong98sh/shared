CREATE TABLE [VAS_property].[STAGING_properties] (
    [id]                               INT            NULL,
    [organization_id]                  INT            NULL,
    [name]                             VARCHAR (8000) NULL,
    [type]                             INT            NULL,
    [unique_id]                        VARCHAR (8000) NULL,
    [property_code]                    VARCHAR (8000) NULL,
    [description]                      VARCHAR (8000) NULL,
    [country]                          VARCHAR (8000) NULL,
    [time_zone]                        VARCHAR (8000) NULL,
    [property_x]                       INT            NULL,
    [property_y]                       INT            NULL,
    [location_x]                       INT            NULL,
    [location_y]                       INT            NULL,
    [zone_id]                          INT            NULL,
    [zone_name]                        VARCHAR (8000) NULL,
    [zones_covered_by_cameras]         VARCHAR (8000) NULL,
    [initial_rate_per_onboarding_rate] FLOAT (53)     NULL,
    [total_occupancy]                  VARCHAR (8000) NULL,
    [img]                              VARCHAR (8000) NULL,
    [created_at]                       DATETIME2 (6)  NULL,
    [updated_at]                       DATETIME2 (6)  NULL
);


GO