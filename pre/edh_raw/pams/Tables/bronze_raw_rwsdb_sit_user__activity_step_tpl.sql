CREATE TABLE [pams].[bronze_raw_rwsdb_sit_user__activity_step_tpl] (
    [id]                BIGINT         NULL,
    [code]              VARCHAR (8000) NULL,
    [name]              VARCHAR (8000) NULL,
    [activity_tpl_code] VARCHAR (8000) NULL,
    [dispatch_service]  VARCHAR (8000) NULL,
    [template_class]    VARCHAR (8000) NULL,
    [first_step]        SMALLINT       NULL,
    [remarks]           VARCHAR (8000) NULL,
    [update_time]       DATETIME2 (6)  NULL,
    [create_time]       DATETIME2 (6)  NULL
);


GO