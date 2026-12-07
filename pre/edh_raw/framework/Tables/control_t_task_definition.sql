CREATE TABLE [framework].[control_t_task_definition] (
    [job_code]           VARCHAR (8000) NULL,
    [task_type]          VARCHAR (8000) NULL,
    [task_partition]     VARCHAR (8000) NULL,
    [source_connection]  VARCHAR (8000) NULL,
    [source_entity_name] VARCHAR (8000) NULL,
    [target_connection]  VARCHAR (8000) NULL,
    [target_entity_name] VARCHAR (8000) NULL,
    [is_full_load]       BIT            NULL,
    [incremental_rule]   VARCHAR (8000) NULL,
    [is_active]          BIT            NULL
);


GO