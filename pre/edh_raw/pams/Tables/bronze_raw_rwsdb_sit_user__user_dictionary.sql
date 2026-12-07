CREATE TABLE [pams].[bronze_raw_rwsdb_sit_user__user_dictionary] (
    [id]        BIGINT         NULL,
    [parent_id] BIGINT         NULL,
    [dic_type]  INT            NULL,
    [dic_name]  VARCHAR (8000) NULL,
    [dic_value] VARCHAR (8000) NULL,
    [status]    INT            NULL,
    [comments]  VARCHAR (8000) NULL
);


GO