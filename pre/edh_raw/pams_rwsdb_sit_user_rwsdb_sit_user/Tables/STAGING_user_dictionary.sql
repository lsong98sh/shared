CREATE TABLE [pams_rwsdb_sit_user_rwsdb_sit_user].[STAGING_user_dictionary] (
    [id]        BIGINT         NULL,
    [parent_id] BIGINT         NULL,
    [dic_type]  INT            NULL,
    [dic_name]  VARCHAR (8000) NULL,
    [dic_value] VARCHAR (8000) NULL,
    [status]    INT            NULL,
    [comments]  VARCHAR (8000) NULL
);


GO