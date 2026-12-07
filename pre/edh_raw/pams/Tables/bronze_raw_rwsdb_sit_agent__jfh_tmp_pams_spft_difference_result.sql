CREATE TABLE [pams].[bronze_raw_rwsdb_sit_agent__jfh_tmp_pams_spft_difference_result] (
    [filename]                            VARCHAR (8000)  NULL,
    [theme_park]                          VARCHAR (8000)  NULL,
    [max_pams_booking_id]                 VARCHAR (8000)  NULL,
    [invoice_date]                        VARCHAR (8000)  NULL,
    [amount_with_gst_psft]                DECIMAL (23, 2) NULL,
    [amount_without_gst_psft]             DECIMAL (23, 2) NULL,
    [amount_gst_psft]                     DECIMAL (23, 2) NULL,
    [amount_with_gst_pams]                FLOAT (53)      NULL,
    [amount_without_gst_pams]             FLOAT (53)      NULL,
    [amount_gst_pams]                     FLOAT (53)      NULL,
    [abs_amount_psft_minus_pams_with_gst] DECIMAL (23, 2) NULL,
    [amount_psft_minus_pams_with_gst]     DECIMAL (23, 2) NULL,
    [amount_psft_minus_pams_without_gst]  DECIMAL (23, 2) NULL,
    [amount_psft_minus_pams_gst]          DECIMAL (23, 2) NULL,
    [filename_psft]                       VARCHAR (8000)  NULL,
    [filename_with_n]                     VARCHAR (8000)  NULL
);


GO