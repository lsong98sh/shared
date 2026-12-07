CREATE TABLE [pams].[bronze_raw_rwsdb_sit_user__user_group_relation] (
    [ID]              INT            NULL,
    [PARENT_GROUP_ID] INT            NULL,
    [CHILD_GROUP_ID]  INT            NULL,
    [CREATOR]         VARCHAR (8000) NULL,
    [CREATOR_ID]      INT            NULL,
    [CREATE_TIME]     DATETIME2 (6)  NULL
);


GO