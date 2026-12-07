CREATE TABLE [VAS_property].[STAGING_digital_signages] (
    [id]                      INT            NULL,
    [property_id]             INT            NULL,
    [floor_id]                INT            NULL,
    [name]                    VARCHAR (8000) NULL,
    [digital_signage_type_id] INT            NULL,
    [x]                       VARCHAR (8000) NULL,
    [y]                       VARCHAR (8000) NULL,
    [counter]                 INT            NULL,
    [digital_signage_code]    VARCHAR (8000) NULL,
    [created_at]              DATETIME2 (6)  NULL,
    [updated_at]              DATETIME2 (6)  NULL,
    [deleted_at]              DATETIME2 (6)  NULL,
    [is_deleted]              BIT            NULL
);


GO