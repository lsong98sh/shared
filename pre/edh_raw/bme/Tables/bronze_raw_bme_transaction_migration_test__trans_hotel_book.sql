CREATE TABLE [bme].[bronze_raw_bme_transaction_migration_test__trans_hotel_book] (
    [ID]                 BIGINT         NULL,
    [MEMBER_ID]          VARCHAR (8000) NULL,
    [NAME]               VARCHAR (8000) NULL,
    [NATIONALITY]        VARCHAR (8000) NULL,
    [TIER]               VARCHAR (8000) NULL,
    [PROPERTY]           VARCHAR (8000) NULL,
    [ROOM_TYPE]          VARCHAR (8000) NULL,
    [ROOM_NO]            VARCHAR (8000) NULL,
    [ARRIVAL_DATE]       DATETIME2 (6)  NULL,
    [DEPATURE_DATE]      DATETIME2 (6)  NULL,
    [NIGHTS]             INT            NULL,
    [SOURCE_SYSTEM]      VARCHAR (8000) NULL,
    [COMMENTS]           VARCHAR (8000) NULL,
    [CREATED_ID]         VARCHAR (8000) NULL,
    [CREATED_BY]         VARCHAR (8000) NULL,
    [CREATED_ON]         DATETIME2 (6)  NULL,
    [CREATED_TIME]       DATETIME2 (6)  NULL,
    [UPDATE_TIME]        DATETIME2 (6)  NULL,
    [BOOK_ID]            VARCHAR (8000) NULL,
    [RESERVATION_STATUS] VARCHAR (8000) NULL
);


GO