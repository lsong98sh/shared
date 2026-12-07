CREATE TABLE [pams].[bronze_raw_rwsdb_sit_user__user_bd_region_kpi_1006] (
    [id]          BIGINT          NULL,
    [region_code] VARCHAR (8000)  NULL,
    [kpi]         DECIMAL (20, 2) NULL,
    [month]       VARCHAR (8000)  NULL,
    [creator]     VARCHAR (8000)  NULL,
    [updater]     VARCHAR (8000)  NULL,
    [remark]      VARCHAR (8000)  NULL,
    [create_time] DATETIME2 (6)   NULL,
    [update_time] DATETIME2 (6)   NULL
);


GO