CREATE TABLE [silver].[silver_dws_attendance_incentive_report_p_tmp_ta] (
    [order_no]              VARCHAR (8000) NULL,
    [inure_time]            VARCHAR (8000) NULL,
    [trans_type]            VARCHAR (8000) NULL,
    [trans_channel]         VARCHAR (8000) NULL,
    [trans_status]          VARCHAR (8000) NULL,
    [comments]              VARCHAR (8000) NULL,
    [trans_time]            DATETIME2 (6)  NULL,
    [main_ta_id]            BIGINT         NULL,
    [country]               VARCHAR (8000) NULL,
    [company_name]          VARCHAR (8000) NULL,
    [ta_id]                 BIGINT         NULL,
    [offer_name]            VARCHAR (8000) NULL,
    [rwsreferenceno]        VARCHAR (8000) NULL,
    [park]                  VARCHAR (8000) NULL,
    [ParkName]              VARCHAR (8000) NULL,
    [sessiontime]           VARCHAR (8000) NULL,
    [ValidFrom]             VARCHAR (8000) NULL,
    [agegroup]              VARCHAR (8000) NULL,
    [VisitDate]             VARCHAR (8000) NULL,
    [offer_identifier]      VARCHAR (8000) NULL,
    [ORDER_SOURCE_CHANNEL]  VARCHAR (8000) NULL,
    [commodity_status_time] VARCHAR (8000) NULL,
    [sum_attendance_number] FLOAT (53)     NULL,
    [eligible]              VARCHAR (8000) NULL,
    [commission_type]       VARCHAR (8000) NULL,
    [commission_name]       VARCHAR (8000) NULL
);


GO