CREATE TABLE [VAS_property].[STAGING_digital_signage_types] (
    [id]             INT            NULL,
    [label]          VARCHAR (8000) NULL,
    [type]           VARCHAR (8000) NULL,
    [selected_color] VARCHAR (8000) NULL,
    [pin_icon]       VARCHAR (8000) NULL,
    [selected_icon]  VARCHAR (8000) NULL,
    [icon]           VARCHAR (8000) NULL,
    [created_at]     DATETIME2 (6)  NULL,
    [updated_at]     DATETIME2 (6)  NULL
);


GO