CREATE TABLE [pams_rwsdb_sit_user_rwsdb_sit_user].[STAGING_user_group_relation] (
    [ID]              INT            NULL,
    [PARENT_GROUP_ID] INT            NULL,
    [CHILD_GROUP_ID]  INT            NULL,
    [CREATOR]         VARCHAR (8000) NULL,
    [CREATOR_ID]      INT            NULL,
    [CREATE_TIME]     DATETIME2 (6)  NULL
);


GO