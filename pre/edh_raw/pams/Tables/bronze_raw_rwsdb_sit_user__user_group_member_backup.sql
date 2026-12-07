CREATE TABLE [pams].[bronze_raw_rwsdb_sit_user__user_group_member_backup] (
    [ID]          INT            NULL,
    [GROUP_ID]    INT            NULL,
    [USER_ID]     INT            NULL,
    [USER_NAME]   VARCHAR (8000) NULL,
    [EMAIL]       VARCHAR (8000) NULL,
    [IS_OWNER]    INT            NULL,
    [CREATOR]     VARCHAR (8000) NULL,
    [CREATOR_ID]  INT            NULL,
    [CREATE_TIME] DATETIME2 (6)  NULL,
    [role_id]     INT            NULL
);


GO