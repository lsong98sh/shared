--*****************************************
-- pams_report_incentive_ta_reports_3.6
--*****************************************


--report 1, ta view
insert
overwrite table rws_pams_report_prd.dws_Sales_Incentive_Report_TA partition (ds)
select case
           when a.ORDER_SOURCE_CHANNEL = 'OTA'
               then 'Partners API'
           when a.ORDER_SOURCE_CHANNEL = 'Pams' or a.trans_channel = 'Pams'
               then 'Partners Portal'
           else ''
    end                                                                             as source
     , a.country                                                                    as country_of_residence
     , a.OFFER_IDENTIFIER                                                           as offer_code
     , a.order_no                                                                   as pams_booking_id
     , case
           when trans_type = 'revalidation' and trans_status = 'Complete'
               then a.comments
           else a.RwsReferenceNo
    end                                                                             as galaxy_order_id
     , a.Park                                                                       as theme_park
     , substr(a.ValidFrom, 1, 4)                                                    as visit_year
     , decode(substr(a.ValidFrom, 6, 2), '01', 'JAN', '02', 'FEB', '03', 'MAR', '04', 'APR', '05', 'MAY', '06', 'JUN'
    , '07', 'JUL', '08', 'AUG', '09', 'SEP', '10', 'OCT', '11', 'NOV', '12', 'DEC') as visit_month
     , NULLIF(a.ValidFrom, '')                                                      as visit_start_date
     , NULLIF(a.SessionTime, '')                                                    as show_time
     , substr(a.trans_time, 1, 4)                                                   as order_open_year
     --,substr(CONVERT(VARCHAR(10),a.trans_time,110),1,4) as order_open_month
     , decode(substr(a.trans_time, 6, 2), '01', 'JAN', '02', 'FEB', '03', 'MAR', '04', 'APR', '05', 'MAY', '06', 'JUN'
    , '07', 'JUL', '08', 'AUG', '09', 'SEP', '10', 'OCT', '11', 'NOV', '12', 'DEC') as order_open_month
     , to_char(to_date(a.trans_time, 'yyyy-mm-dd hh:mi:ss'), 'yyyymm')              as order_int_month
     , NULLIF(substr(a.trans_time, 1, 10), '')                                      as order_open_date
     , decode(a.trans_status, 'Complete', 'Confirmed', a.trans_status)              as order_status
     , a.AgeGroup                                                                   as age_group
     , a.main_ta_id
     , getdate()                                                                    as create_time
     , getdate()                                                                    as update_time
     , a.offer_name
     --,a.commission_type as incentive_scheme_name -- 2020-12-08
     , a.commission_name                                                            as incentive_scheme_name
     , a.trans_type                                                                 as order_type
     , a.calcu_offer_qty                                                            as offer_quantity_ordered
     , a.ParkName                                                                   as theme_park_name
     , a.company_name                                                               as customer_name
     , a.ta_id                                                                      as customer_id
     --,${bizdate}
     , a.ds
from rws_pams_report_prd.dws_Sales_Incentive_Report_tmp_ta a
where a.ds = '100031';


--report 2, ta view
insert
overwrite table rws_pams_report_prd.dws_Attendance_Incentive_Report_P_TA partition (ds)
select case
           when a.ORDER_SOURCE_CHANNEL = 'OTA'
               then 'Partners API'
           when a.ORDER_SOURCE_CHANNEL = 'Pams' or a.trans_channel = 'Pams'
               then 'Partners Portal'
           else ''
    end                                                                                                              as source
     , a.country                                                                                                     as country_of_residence
     , a.OFFER_IDENTIFIER                                                                                            as offer_code
     , a.order_no                                                                                                    as pams_booking_id
     , case
           when trans_type = 'revalidation' and trans_status = 'Complete'
               then a.comments
           else a.RwsReferenceNo
    end                                                                                                              as galaxy_order_id
     , a.Park                                                                                                        as theme_park
     , substr(a.ValidFrom, 1, 4)                                                                                     as visit_year
     , decode(substr(a.ValidFrom, 6, 2), '01', 'JAN', '02', 'FEB', '03', 'MAR', '04', 'APR', '05', 'MAY', '06', 'JUN'
    , '07', 'JUL', '08', 'AUG', '09', 'SEP', '10', 'OCT', '11', 'NOV', '12',
              'DEC')                                                                                                 as visit_month
     , NULLIF(a.ValidFrom, '')                                                                                       as visit_start_date
     , NULLIF(a.SessionTime, '')                                                                                     as show_time
     , substr(a.trans_time, 1, 4)                                                                                    as order_open_year
     --,substr(CONVERT(VARCHAR(10),a.trans_time,110),1,4) as order_open_month
     , decode(substr(a.trans_time, 6, 2), '01', 'JAN', '02', 'FEB', '03', 'MAR', '04', 'APR', '05', 'MAY', '06', 'JUN'
    , '07', 'JUL', '08', 'AUG', '09', 'SEP', '10', 'OCT', '11', 'NOV', '12',
              'DEC')                                                                                                 as order_open_month
     , to_char(to_date(a.trans_time, 'yyyy-mm-dd hh:mi:ss'), 'yyyymm')                                               as order_int_month
     , NULLIF(substr(a.trans_time, 1, 10), '')                                                                       as order_open_date
     , decode(a.trans_status, 'Complete', 'Confirmed', a.trans_status)                                               as order_status
     , substr(to_char(DATEADD(to_date(a.commodity_status_time, 'yyyy-mm-dd hh:mi:ss'), -1, 'dd'), 'yyyy-mm-dd'), 1,
              4)                                                                                                     as attendance_year
     , decode(
        substr(to_char(DATEADD(to_date(a.commodity_status_time, 'yyyy-mm-dd hh:mi:ss'), -1, 'dd'), 'yyyy-mm-dd'), 6, 2)
    , '01', 'JAN', '02', 'FEB', '03', 'MAR', '04', 'APR', '05', 'MAY', '06', 'JUN'
    , '07', 'JUL', '08', 'AUG', '09', 'SEP', '10', 'OCT', '11', 'NOV', '12',
        'DEC')                                                                                                       as attendance_month
     , NULLIF(to_char(DATEADD(to_date(a.commodity_status_time, 'yyyy-mm-dd hh:mi:ss'), -1, 'dd'), 'yyyy-mm-dd'),
              '')                                                                                                    as attendance_date
     , a.AgeGroup
     -- ,a.sum_attendance_number as no_of_attendance
     , a.sum_attendance_number                                                                                       as no_of_attendance
     , a.eligible
     , a.main_ta_id
     , getdate()                                                                                                     as create_time
     , getdate()                                                                                                     as update_time
     -- ,a.ta_name as sub_customer_name
     -- ,a.trans_order_customer_ta_id as sub_customer_id
     , a.offer_name
     --,a.commission_type as incentive_scheme_name -- 2020-12-08
     , a.commission_name                                                                                             as incentive_scheme_name
     , a.trans_type                                                                                                  as order_type
     , a.ParkName                                                                                                    as theme_park_name
     , a.company_name                                                                                                as customer_name
     , a.ta_id                                                                                                       as customer_id
     --,${bizdate}
     , a.ds
from rws_pams_report_prd.dws_Attendance_Incentive_Report_P_tmp_ta a

where a.ds = '100031';