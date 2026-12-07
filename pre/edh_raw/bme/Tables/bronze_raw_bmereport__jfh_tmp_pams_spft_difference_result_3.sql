CREATE TABLE [bme].[bronze_raw_bmereport__jfh_tmp_pams_spft_difference_result_3] (
    [filename]                    VARCHAR (8000)  NULL,
    [ori_amount_with_gst_psft]    DECIMAL (23, 2) NULL,
    [change_amount_with_gst_psft] DECIMAL (23, 2) NULL,
    [amount_without_gst_psft]     DECIMAL (23, 2) NULL,
    [amount_gst_psft]             DECIMAL (23, 2) NULL,
    [amount_pams]                 DECIMAL (23, 2) NULL,
    [amount_psft_minus_pams]      DECIMAL (23, 2) NULL,
    [abs_amount_psft_minus_pams]  DECIMAL (23, 2) NULL,
    [amount_acw_without_gst_psft] DECIMAL (23, 2) NULL,
    [amount_sea_without_gst_psft] DECIMAL (23, 2) NULL,
    [amount_uss_without_gst_psft] DECIMAL (23, 2) NULL,
    [amount_acw_gst_psft]         DECIMAL (23, 2) NULL,
    [amount_sea_gst_psft]         DECIMAL (23, 2) NULL,
    [amount_uss_gst_psft]         DECIMAL (23, 2) NULL,
    [amount_acw_with_gst_psft]    DECIMAL (23, 2) NULL,
    [amount_sea_with_gst_psft]    DECIMAL (23, 2) NULL,
    [amount_uss_with_gst_psft]    DECIMAL (23, 2) NULL,
    [invoice_date]                VARCHAR (8000)  NULL,
    [pams_booking_id]             VARCHAR (8000)  NULL
);


GO