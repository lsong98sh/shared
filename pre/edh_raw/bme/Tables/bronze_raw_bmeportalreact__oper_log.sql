CREATE TABLE [bme].[bronze_raw_bmeportalreact__oper_log] (
    [ID]               INT              NULL,
    [oper_id]          INT              NULL,
    [oper_name]        VARCHAR (8000)   NULL,
    [oper_object_id]   INT              NULL,
    [oper_object_name] VARCHAR (8000)   NULL,
    [oper_type]        VARCHAR (8000)   NULL,
    [oper_time]        DATETIME2 (6)    NULL,
    [comment]          VARBINARY (8000) NULL,
    [before_value]     VARBINARY (8000) NULL,
    [after_value]      VARBINARY (8000) NULL
);


GO