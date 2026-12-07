#bizdate = args['bizdate']
# [SAP] 本脚本各报表段：a 侧（rws_pams_report_prd）加 nvl(source_system,'PSFT')='PSFT' 并改成显式原列清单；b 侧（rws_ads_prd 旧表）不引用任何新列。
# [SAP] 已弃用的 6 张报表（Sales / Attendance Incentive、Attraction Transaction / Expired）不在 SAP 范围，不改。

begin_string = '2023-09-01 00:00:00'
end_string = '2023-09-28 00:00:00'

codeMap = {}
check_tables = None
def checkTables(start_time, end_time):
    tableNames = check_tables if check_tables is not None else list(codeMap.keys())
    for table_name in tableNames:
        sql = codeMap[table_name]
        sql = sql.replace('${start_time}', start_time)
        sql = sql.replace('${end_time}', end_time)
        print('------------------------------------------------------------------------------------------')
        print('checking ', table_name, ' filter date: ', start_time, end_time)
        result = o.execute_sql(sql, hints={'odps.sql.allow.cartesian': True})
        with result.open_reader() as reader:
            for record in reader:
                if (record[1] == 'false'):
                    print(start_time, '-', end_time,record[0]," check failed. message: ",record[2])
                else:
                    print(start_time, '-', end_time, record[0]," check succeed. message: ",record[2])

def do_main():
    import time
    format = '%Y-%m-%d %H:%M:%S'
    begin_number = time.mktime(time.strptime(begin_string, format))
    end_number = time.mktime(time.strptime(end_string, format))

    step_start = begin_number
    step_end = step_start + 24 * 60 * 60
    while step_end < end_number:
        checkTables(time.strftime(format, time.localtime(step_start)), time.strftime(format, time.localtime(step_end)))
        step_start = step_end
        step_end = step_end + 24 * 60 * 60

codeMap['dws_ta_account_balance_summary_report_for_araccount'] = """
-- table dws_ta_account_balance_summary_report_for_araccount checking
WITH a as (
    SELECT 1 as flag, transaction_date, transaction_month, customer_name, customer_group, customer_group_name, category_type, category_name, people_soft_customer_id, pams_customer_id, opening_balance, payment, utilized_amount, closing_balance, threshold, credit_limit, main_ta_id, create_time, update_time, sales_update FROM dws_ta_account_balance_summary_report_for_araccount where ds = '100031' and nvl(source_system, 'PSFT') = 'PSFT' and transaction_date > '${start_time}' and transaction_date < '${end_time}' -- [SAP] a 侧只取 PSFT 行，显式原列清单（不含新增列）
), b as (
    SELECT 2 as flag,* FROM rws_ads_prd.dws_ta_account_balance_summary_report_for_araccount where ds = '100031' and transaction_date > '${start_time}' and transaction_date < '${end_time}'
), count_diff as (
      SELECT (SELECT count(1) FROM a) as dw_cnt,(SELECT count(1) FROM b) as dp_cnt
), join_diff as (
    select count_if(a.flag is null) dp_nocount,count_if(b.flag is null) dw_notfound,
    count_if(a.flag is not null and b.flag is not null) joined_size
     from b full join a on
    ((a.transaction_date = b.transaction_date) or b.transaction_date is null)
and ((a.transaction_month = b.transaction_month) or b.transaction_month is null)
and ((a.category_type = b.category_type) or b.category_type is null)
and ((a.category_name = b.category_name) or b.category_name is null)
and ((a.customer_group = b.customer_group) or b.customer_group is null)
and ((a.customer_group_name = b.customer_group_name) or b.customer_group_name is null)
and ((a.customer_name = b.customer_name) or b.customer_name is null)
and ((a.people_soft_customer_id = b.people_soft_customer_id) or b.people_soft_customer_id is null)
and ((a.pams_customer_id = b.pams_customer_id) or b.pams_customer_id is null)
and ((a.opening_balance = b.opening_balance) or b.opening_balance is null)
and ((a.payment = b.payment) or b.payment is null)
and ((a.utilized_amount = b.utilized_amount) or b.utilized_amount is null)
and ((a.closing_balance = b.closing_balance) or b.closing_balance is null)
and ((a.threshold = b.threshold) or b.threshold is null)
and ((a.credit_limit = b.credit_limit) or b.credit_limit is null)
and ((a.main_ta_id = b.main_ta_id) or b.main_ta_id is null)
and (abs(a.sales_update - b.sales_update) < 0.000001 or b.sales_update is null)
 group by 1
)
select 'dws_ta_account_balance_summary_report_for_araccount' AS table_name, if(dw_cnt=dp_cnt and dp_nocount=0 and dw_notfound=0, true, false),
'DW table has ' || dw_cnt || ' rows, DP table has ' || dp_cnt || ' rows. For provided matching criteria, there are '
|| NVL(joined_size,0) ||' rows between the two tables that match.\n DP table not match found ' || NVL(dp_nocount,0) || ' rows. DW table not match found '
|| NVL(dw_notfound,0) ||' rows.\n'
from count_diff left join join_diff"""

codeMap['dws_ta_account_balance_summary_report_for_ewallet_ta'] = """
-- table dws_ta_account_balance_summary_report_for_ewallet_ta checking
WITH a as (
    SELECT 1 as flag, transaction_date, transaction_month, opening_balance, payment, utilized_amount, closing_balance, threshold, main_ta_id, create_time, update_time, customer_name, pams_customer_id FROM dws_ta_account_balance_summary_report_for_ewallet_ta where ds = '100031' and nvl(source_system, 'PSFT') = 'PSFT' and transaction_date > '${start_time}' and transaction_date < '${end_time}' -- [SAP] a 侧只取 PSFT 行，显式原列清单（不含新增列）
), b as (
    SELECT 2 as flag,* FROM rws_ads_prd.dws_ta_account_balance_summary_report_for_ewallet_ta where ds = '100031' and transaction_date > '${start_time}' and transaction_date < '${end_time}'
), count_diff as (
      SELECT (SELECT count(1) FROM a) as dw_cnt,(SELECT count(1) FROM b) as dp_cnt
), join_diff as (
    select count_if(a.flag is null) dp_nocount,count_if(b.flag is null) dw_notfound,
    count_if(a.flag is not null and b.flag is not null) joined_size
     from b full join a on
    ((a.transaction_date = b.transaction_date) or NULLIF(b.transaction_date, '') is null)
and ((a.transaction_month = b.transaction_month) or b.transaction_month is null)
and (abs(a.opening_balance - b.opening_balance) < 0.000001 or b.opening_balance is null)
and (abs(a.payment - b.payment) < 0.000001 or b.payment is null)
and (abs(a.utilized_amount - b.utilized_amount) < 0.000001 or b.utilized_amount is null)
and (abs(a.closing_balance - b.closing_balance) < 0.000001 or b.closing_balance is null)
and (abs(a.threshold - b.threshold) < 0.000001 or b.threshold is null)
and ((a.main_ta_id = b.main_ta_id) or b.main_ta_id is null)
and ((a.customer_name = b.customer_name) or b.customer_name is null)
and ((a.pams_customer_id = b.pams_customer_id) or b.pams_customer_id is null)
 group by 1
)
select 'dws_ta_account_balance_summary_report_for_ewallet_ta' AS table_name, if(dw_cnt=dp_cnt and dp_nocount=0 and dw_notfound=0, true, false),
'DW table has ' || dw_cnt || ' rows, DP table has ' || dp_cnt || ' rows. For provided matching criteria, there are '
|| NVL(joined_size,0) ||' rows between the two tables that match.\n DP table not match found ' || NVL(dp_nocount,0) || ' rows. DW table not match found '
|| NVL(dw_notfound,0) ||' rows.\n'
from count_diff left join join_diff"""

codeMap['dws_attendance_incentive_report_p_ta'] = """
-- table dws_attendance_incentive_report_p_ta checking
WITH a as (
    SELECT 1 as flag,* FROM dws_attendance_incentive_report_p_ta where ds = '100031' and true
), b as (
    SELECT 2 as flag,* FROM rws_ads_prd.dws_attendance_incentive_report_p_ta where ds = '100031' and true
), count_diff as (
      SELECT (SELECT count(1) FROM a) as dw_cnt,(SELECT count(1) FROM b) as dp_cnt
), join_diff as (
    select count_if(a.flag is null) dp_nocount,count_if(b.flag is null) dw_notfound,
    count_if(a.flag is not null and b.flag is not null) joined_size
     from b full join a on
    ((a.source = b.source) or b.source is null)
and ((a.country_of_residence = b.country_of_residence) or b.country_of_residence is null)
and ((a.offer_code = b.offer_code) or b.offer_code is null)
and ((a.pams_booking_id = b.pams_booking_id) or b.pams_booking_id is null)
and ((a.galaxy_order_id = b.galaxy_order_id) or b.galaxy_order_id is null)
and ((a.theme_park = b.theme_park) or b.theme_park is null)
and ((a.visit_year = b.visit_year) or b.visit_year is null)
and ((a.visit_month = b.visit_month) or b.visit_month is null)
and ((a.visit_start_date = b.visit_start_date) or NULLIF(b.visit_start_date, '') is null)
and ((a.show_time = b.show_time) or NULLIF(b.show_time, '') is null)
and ((a.order_open_year = b.order_open_year) or b.order_open_year is null)
and ((a.order_open_month = b.order_open_month) or b.order_open_month is null)
and ((a.order_int_month = b.order_int_month) or b.order_int_month is null)
and ((a.order_open_date = b.order_open_date) or NULLIF(b.order_open_date, '') is null)
and ((a.order_status = b.order_status) or b.order_status is null)
and ((a.attendance_year = b.attendance_year) or b.attendance_year is null)
and ((a.attendance_month = b.attendance_month) or b.attendance_month is null)
and ((a.attendance_date = b.attendance_date) or NULLIF(b.attendance_date, '') is null)
and ((a.age_group = b.age_group) or b.age_group is null)
and ((a.no_of_attendance = b.no_of_attendance) or b.no_of_attendance is null)
and ((a.eligible = b.eligible) or b.eligible is null)
and ((a.main_ta_id = b.main_ta_id) or b.main_ta_id is null)
and ((a.offer_name = b.offer_name) or b.offer_name is null)
and ((a.incentive_scheme_name = b.incentive_scheme_name) or b.incentive_scheme_name is null)
and ((a.order_type = b.order_type) or b.order_type is null)
and ((a.theme_park_name = b.theme_park_name) or b.theme_park_name is null)
and ((a.customer_name = b.customer_name) or b.customer_name is null)
and ((a.customer_id = b.customer_id) or b.customer_id is null)
 group by 1
)
select 'dws_attendance_incentive_report_p_ta' AS table_name, if(dw_cnt=dp_cnt and dp_nocount=0 and dw_notfound=0, true, false),
'DW table has ' || dw_cnt || ' rows, DP table has ' || dp_cnt || ' rows. For provided matching criteria, there are '
|| NVL(joined_size,0) ||' rows between the two tables that match.\n DP table not match found ' || NVL(dp_nocount,0) || ' rows. DW table not match found '
|| NVL(dw_notfound,0) ||' rows.\n'
from count_diff left join join_diff"""

codeMap['dws_attraction_expired_report'] = """
-- table dws_attraction_expired_report checking
WITH a as (
    SELECT 1 as flag,* FROM dws_attraction_expired_report where ds = '100031' and true
), b as (
    SELECT 2 as flag,* FROM rws_ads_prd.dws_attraction_expired_report where ds = '100031' and true
), count_diff as (
      SELECT (SELECT count(1) FROM a) as dw_cnt,(SELECT count(1) FROM b) as dp_cnt
), join_diff as (
    select count_if(a.flag is null) dp_nocount,count_if(b.flag is null) dw_notfound,
    count_if(a.flag is not null and b.flag is not null) joined_size
     from b full join a on
    ((a.source = b.source) or b.source is null)
and ((a.sales_channel = b.sales_channel) or b.sales_channel is null)
and ((a.expired_date = b.expired_date) or NULLIF(b.expired_date, '') is null)
and ((a.expired_month = b.expired_month) or b.expired_month is null)
and ((a.theme_park = b.theme_park) or b.theme_park is null)
and ((a.plu_code = b.plu_code) or b.plu_code is null)
and ((a.plu_description = b.plu_description) or b.plu_description is null)
and ((a.offer_code = b.offer_code) or b.offer_code is null)
and ((a.offer_description = b.offer_description) or b.offer_description is null)
and ((a.ticket_type = b.ticket_type) or b.ticket_type is null)
and ((a.age_group = b.age_group) or b.age_group is null)
and ((a.category_type = b.category_type) or b.category_type is null)
and ((a.category_name = b.category_name) or b.category_name is null)
and ((a.pams_order_no = b.pams_order_no) or b.pams_order_no is null)
and ((a.galaxy_order_no = b.galaxy_order_no) or b.galaxy_order_no is null)
and ((a.quantity_sold = b.quantity_sold) or b.quantity_sold is null)
and ((a.quantity_expired = b.quantity_expired) or b.quantity_expired is null)
and (abs(a.ticket_price_exc_gst - b.ticket_price_exc_gst) < 0.000001 or b.ticket_price_exc_gst is null)
and (abs(a.unit_gst - b.unit_gst) < 0.000001 or b.unit_gst is null)
and (abs(a.amount_exc_gst - b.amount_exc_gst) < 0.000001 or b.amount_exc_gst is null)
and (abs(a.unit_fixed_comm_exc_gst - b.unit_fixed_comm_exc_gst) < 0.000001 or b.unit_fixed_comm_exc_gst is null)
and (abs(a.total_fixed_comm_exc_gst - b.total_fixed_comm_exc_gst) < 0.000001 or b.total_fixed_comm_exc_gst is null)
and ((a.transaction_type = b.transaction_type) or b.transaction_type is null)
and ((a.main_ta_id = b.main_ta_id) or b.main_ta_id is null)
and ((a.theme_park_name = b.theme_park_name) or b.theme_park_name is null)
and ((a.gst_rate = b.gst_rate) or b.gst_rate is null)
 group by 1
)
select 'dws_attraction_expired_report' AS table_name, if(dw_cnt=dp_cnt and dp_nocount=0 and dw_notfound=0, true, false),
'DW table has ' || dw_cnt || ' rows, DP table has ' || dp_cnt || ' rows. For provided matching criteria, there are '
|| NVL(joined_size,0) ||' rows between the two tables that match.\n DP table not match found ' || NVL(dp_nocount,0) || ' rows. DW table not match found '
|| NVL(dw_notfound,0) ||' rows.\n'
from count_diff left join join_diff"""

codeMap['dws_sales_incentive_report'] = """
-- table dws_sales_incentive_report checking
WITH a as (
    SELECT 1 as flag,* FROM dws_sales_incentive_report where ds = '100031' and true
), b as (
    SELECT 2 as flag,* FROM rws_ads_prd.dws_sales_incentive_report where ds = '100031' and true
), count_diff as (
      SELECT (SELECT count(1) FROM a) as dw_cnt,(SELECT count(1) FROM b) as dp_cnt
), join_diff as (
    select count_if(a.flag is null) dp_nocount,count_if(b.flag is null) dw_notfound,
    count_if(a.flag is not null and b.flag is not null) joined_size
     from b full join a on
    ((a.source = b.source) or b.source is null)
and ((a.country_of_residence = b.country_of_residence) or b.country_of_residence is null)
and ((a.ta_market = b.ta_market) or b.ta_market is null)
and ((a.ta_market_name = b.ta_market_name) or b.ta_market_name is null)
and ((a.customer_name = b.customer_name) or b.customer_name is null)
and ((a.customer_id = b.customer_id) or b.customer_id is null)
and ((a.galaxy_customer_id = b.galaxy_customer_id) or b.galaxy_customer_id is null)
and ((a.plu = b.plu) or b.plu is null)
and ((a.plu_description = b.plu_description) or b.plu_description is null)
and ((a.offer_code = b.offer_code) or b.offer_code is null)
and ((a.item_description = b.item_description) or b.item_description is null)
and ((a.pams_booking_id = b.pams_booking_id) or b.pams_booking_id is null)
and ((a.galaxy_order_id = b.galaxy_order_id) or b.galaxy_order_id is null)
and ((a.theme_park = b.theme_park) or b.theme_park is null)
and ((a.visit_year = b.visit_year) or b.visit_year is null)
and ((a.visit_month = b.visit_month) or b.visit_month is null)
and ((a.visit_start_date = b.visit_start_date) or NULLIF(b.visit_start_date, '') is null)
and ((a.show_time = b.show_time) or NULLIF(b.show_time, '') is null)
and ((a.order_open_year = b.order_open_year) or b.order_open_year is null)
and ((a.order_open_month = b.order_open_month) or b.order_open_month is null)
and ((a.order_int_month = b.order_int_month) or b.order_int_month is null)
and ((a.order_open_date = b.order_open_date) or NULLIF(b.order_open_date, '') is null)
and ((a.order_status = b.order_status) or b.order_status is null)
and ((a.age_group = b.age_group) or b.age_group is null)
and ((a.quantity_ordered = b.quantity_ordered) or b.quantity_ordered is null)
and (abs(a.ticket_price - b.ticket_price) < 0.000001 or b.ticket_price is null)
and (abs(a.total_amount - b.total_amount) < 0.000001 or b.total_amount is null)
and ((a.account_manager = b.account_manager) or b.account_manager is null)
and ((a.main_ta_id = b.main_ta_id) or b.main_ta_id is null)
and ((a.sub_customer_name = b.sub_customer_name) or b.sub_customer_name is null)
and ((a.sub_customer_id = b.sub_customer_id) or b.sub_customer_id is null)
and ((a.offer_name = b.offer_name) or b.offer_name is null)
and ((a.incentive_scheme_name = b.incentive_scheme_name) or b.incentive_scheme_name is null)
and ((a.order_type = b.order_type) or b.order_type is null)
and ((a.offer_quantity_ordered = b.offer_quantity_ordered) or b.offer_quantity_ordered is null)
and ((a.theme_park_name = b.theme_park_name) or b.theme_park_name is null)
 group by 1
)
select 'dws_sales_incentive_report' AS table_name, if(dw_cnt=dp_cnt and dp_nocount=0 and dw_notfound=0, true, false),
'DW table has ' || dw_cnt || ' rows, DP table has ' || dp_cnt || ' rows. For provided matching criteria, there are '
|| NVL(joined_size,0) ||' rows between the two tables that match.\n DP table not match found ' || NVL(dp_nocount,0) || ' rows. DW table not match found '
|| NVL(dw_notfound,0) ||' rows.\n'
from count_diff left join join_diff"""

codeMap['dws_ta_account_balance_detail_report_for_ar_account_ta'] = """
-- table dws_ta_account_balance_detail_report_for_ar_account_ta checking
WITH a as (
    SELECT 1 as flag, transaction_date, transaction_month, transaction_type, invoice_date, invoice_number, pams_order_no, invoice_amount_exc_gst, invoice_gst_amount, invoice_amount_inc_gst, ta_reference_no, main_ta_id, create_time, update_time, commission_amount_exc_gst, commission_gst_amount, commission_amount_inc_gst, opening_balance, payment, closing_balance, threshold, credit_limit, customer_name, pams_customer_id, sales_update, account_book_flow_id, relation_no, gst_rate FROM dws_ta_account_balance_detail_report_for_ar_account_ta where ds = '100031' and nvl(source_system, 'PSFT') = 'PSFT' and transaction_date > '${start_time}' and transaction_date < '${end_time}' -- [SAP] a 侧只取 PSFT 行，显式原列清单（不含新增列）
), b as (
    SELECT 2 as flag,* FROM rws_ads_prd.dws_ta_account_balance_detail_report_for_ar_account_ta where ds = '100031' and transaction_date > '${start_time}' and transaction_date < '${end_time}'
), count_diff as (
      SELECT (SELECT count(1) FROM a) as dw_cnt,(SELECT count(1) FROM b) as dp_cnt
), join_diff as (
    select count_if(a.flag is null) dp_nocount,count_if(b.flag is null) dw_notfound,
    count_if(a.flag is not null and b.flag is not null) joined_size
     from b full join a on
    ((a.transaction_date = b.transaction_date) or NULLIF(b.transaction_date, '') is null)
and ((a.transaction_month = b.transaction_month) or b.transaction_month is null)
and ((a.transaction_type = b.transaction_type) or b.transaction_type is null)
and ((a.invoice_date = b.invoice_date) or NULLIF(b.invoice_date, '') is null)
and ((a.invoice_number = b.invoice_number) or b.invoice_number is null)
and ((a.pams_order_no = b.pams_order_no) or b.pams_order_no is null)
and (abs(a.invoice_amount_exc_gst - b.invoice_amount_exc_gst) < 0.000001 or b.invoice_amount_exc_gst is null)
and (abs(a.invoice_gst_amount - b.invoice_gst_amount) < 0.000001 or b.invoice_gst_amount is null)
and (abs(a.invoice_amount_inc_gst - b.invoice_amount_inc_gst) < 0.000001 or b.invoice_amount_inc_gst is null)
and ((a.ta_reference_no = b.ta_reference_no) or b.ta_reference_no is null)
and ((a.main_ta_id = b.main_ta_id) or b.main_ta_id is null)
and (abs(a.commission_amount_exc_gst - b.commission_amount_exc_gst) < 0.000001 or b.commission_amount_exc_gst is null)
and (abs(a.commission_gst_amount - b.commission_gst_amount) < 0.000001 or b.commission_gst_amount is null)
and (abs(a.commission_amount_inc_gst - b.commission_amount_inc_gst) < 0.000001 or b.commission_amount_inc_gst is null)
and (abs(a.opening_balance - b.opening_balance) < 0.000001 or b.opening_balance is null)
and (abs(a.payment - b.payment) < 0.000001 or b.payment is null)
and (abs(a.closing_balance - b.closing_balance) < 0.000001 or b.closing_balance is null)
and (abs(a.threshold - b.threshold) < 0.000001 or b.threshold is null)
and (abs(a.credit_limit - b.credit_limit) < 0.000001 or b.credit_limit is null)
and ((a.customer_name = b.customer_name) or b.customer_name is null)
and ((a.pams_customer_id = b.pams_customer_id) or b.pams_customer_id is null)
and (abs(a.sales_update - b.sales_update) < 0.000001 or b.sales_update is null)
and ((a.account_book_flow_id = b.account_book_flow_id) or b.account_book_flow_id is null)
and ((a.relation_no = b.relation_no) or b.relation_no is null)
and ((a.gst_rate = b.gst_rate) or b.gst_rate is null)
 group by 1
)
select 'dws_ta_account_balance_detail_report_for_ar_account_ta' AS table_name, if(dw_cnt=dp_cnt and dp_nocount=0 and dw_notfound=0, true, false),
'DW table has ' || dw_cnt || ' rows, DP table has ' || dp_cnt || ' rows. For provided matching criteria, there are '
|| NVL(joined_size,0) ||' rows between the two tables that match.\n DP table not match found ' || NVL(dp_nocount,0) || ' rows. DW table not match found '
|| NVL(dw_notfound,0) ||' rows.\n'
from count_diff left join join_diff"""

codeMap['dws_tax_invoice_listing_report'] = """
-- table dws_tax_invoice_listing_report checking
WITH a as (
    SELECT 1 as flag, type, customer_name, customer_group, customer_group_name, category_type, category_name, people_soft_customer_id, pams_customer_id, galaxy_customer_id, invoice_date, invoice_number, item_description, gst_code, invoice_amount_exc_gst, gst_amount, invoice_amount_inc_gst, payment_date, payment_month, payment_type, payment_id, payment_reference_id, main_ta_id, create_time, update_time, incentive_amount_exc_gst, incentive_gst_amount, incentive_amount_inc_gst, account_book_flow_id, tax_invoice_number, admin_fee, admin_fee_before_gst, admin_fee_gst_amount FROM dws_tax_invoice_listing_report where ds = '100031' and nvl(source_system, 'PSFT') = 'PSFT' and invoice_date > '${start_time}' and invoice_date < '${end_time}' -- [SAP] a 侧只取 PSFT 行，显式原列清单（不含新增列）
), b as (
    SELECT 2 as flag,* FROM rws_ads_prd.dws_tax_invoice_listing_report where ds = '100031' and invoice_date > '${start_time}' and invoice_date < '${end_time}'
), count_diff as (
      SELECT (SELECT count(1) FROM a) as dw_cnt,(SELECT count(1) FROM b) as dp_cnt
), join_diff as (
    select count_if(a.flag is null) dp_nocount,count_if(b.flag is null) dw_notfound,
    count_if(a.flag is not null and b.flag is not null) joined_size
     from b full join a on
    ((a.type = b.type) or b.type is null)
and ((a.category_type = b.category_type) or b.category_type is null)
and ((a.category_name = b.category_name) or b.category_name is null)
and ((a.customer_group = b.customer_group) or b.customer_group is null)
and ((a.customer_group_name = b.customer_group_name) or b.customer_group_name is null)
and ((a.customer_name = b.customer_name) or b.customer_name is null)
and ((a.people_soft_customer_id = b.people_soft_customer_id) or b.people_soft_customer_id is null)
and ((a.pams_customer_id = b.pams_customer_id) or b.pams_customer_id is null)
and ((a.galaxy_customer_id = b.galaxy_customer_id) or b.galaxy_customer_id is null)
and ((a.invoice_date = b.invoice_date) or NULLIF(b.invoice_date, '') is null)
and ((a.invoice_number = b.invoice_number) or b.invoice_number is null)
and ((a.item_description = b.item_description) or b.item_description is null)
and (abs(a.invoice_amount_exc_gst - b.invoice_amount_exc_gst) < 0.000001 or b.invoice_amount_exc_gst is null)
and (abs(a.gst_amount - b.gst_amount) < 0.000001 or b.gst_amount is null)
and (abs(a.invoice_amount_inc_gst - b.invoice_amount_inc_gst) < 0.000001 or b.invoice_amount_inc_gst is null)
and ((a.payment_date = b.payment_date) or NULLIF(b.payment_date, '') is null)
and ((a.payment_month = b.payment_month) or b.payment_month is null)
and ((a.payment_type = b.payment_type) or b.payment_type is null)
and ((a.payment_id = b.payment_id) or b.payment_id is null)
and (replace(a.payment_reference_id, 'UPC', 'UTPC') = replace(b.payment_reference_id, 'UPC', 'UTPC') or b.payment_reference_id is null)
and ((a.main_ta_id = b.main_ta_id) or b.main_ta_id is null)
and (abs(a.incentive_amount_exc_gst - b.incentive_amount_exc_gst) < 0.000001 or b.incentive_amount_exc_gst is null)
and (abs(a.incentive_gst_amount - b.incentive_gst_amount) < 0.000001 or b.incentive_gst_amount is null)
and (abs(a.incentive_amount_inc_gst - b.incentive_amount_inc_gst) < 0.000001 or b.incentive_amount_inc_gst is null)
and ((a.account_book_flow_id = b.account_book_flow_id) or b.account_book_flow_id is null)
and ((a.gst_code = b.gst_code) or b.gst_code is null)
 group by 1
)
select 'dws_tax_invoice_listing_report' AS table_name, if(dw_cnt=dp_cnt and dp_nocount=0 and dw_notfound=0, true, false),
'DW table has ' || dw_cnt || ' rows, DP table has ' || dp_cnt || ' rows. For provided matching criteria, there are '
|| NVL(joined_size,0) ||' rows between the two tables that match.\n DP table not match found ' || NVL(dp_nocount,0) || ' rows. DW table not match found '
|| NVL(dw_notfound,0) ||' rows.\n'
from count_diff left join join_diff"""

codeMap['dws_ta_account_balance_detail_report_for_ewallet_ta'] = """
-- table dws_ta_account_balance_detail_report_for_ewallet_ta checking
WITH a as (
    SELECT 1 as flag, order_date_special_define, transaction_date, transaction_month, transaction_type, invoice_date, invoice_number, pams_order_no, galaxy_order_no, invoice_amount_exc_gst, invoice_gst_amount, invoice_amount_inc_gst, ta_reference_no, main_ta_id, create_time, update_time, commission_amount_exc_gst, commission_gst_amount, commission_amount_inc_gst, closing_balance, threshold, opening_balance, customer_name, pams_customer_id, account_book_flow_id, tax_invoice_or_credit_note_no, admin_fee, admin_fee_before_gst, admin_fee_gst_amount, relation_no, gst_rate FROM dws_ta_account_balance_detail_report_for_ewallet_ta where ds = '100031' and nvl(source_system, 'PSFT') = 'PSFT' and transaction_date > '${start_time}' and transaction_date < '${end_time}' -- [SAP] a 侧只取 PSFT 行，显式原列清单（不含新增列）
), b as (
    SELECT 2 as flag,* FROM rws_ads_prd.dws_ta_account_balance_detail_report_for_ewallet_ta where ds = '100031' and transaction_date > '${start_time}' and transaction_date < '${end_time}'
), count_diff as (
      SELECT (SELECT count(1) FROM a) as dw_cnt,(SELECT count(1) FROM b) as dp_cnt
), join_diff as (
    select count_if(a.flag is null) dp_nocount,count_if(b.flag is null) dw_notfound,
    count_if(a.flag is not null and b.flag is not null) joined_size
     from b full join a on
    ((a.transaction_date = b.transaction_date) or NULLIF(b.transaction_date, '') is null)
and ((a.transaction_month = b.transaction_month) or b.transaction_month is null)
and ((a.transaction_type = b.transaction_type) or b.transaction_type is null)
and ((a.invoice_date = b.invoice_date) or NULLIF(b.invoice_date, '') is null)
and ((a.invoice_number = b.invoice_number) or b.invoice_number is null)
and ((a.pams_order_no = b.pams_order_no) or b.pams_order_no is null)
and ((a.galaxy_order_no = b.galaxy_order_no) or b.galaxy_order_no is null)
and (abs(a.invoice_amount_exc_gst) = abs(b.invoice_amount_exc_gst) or b.invoice_amount_exc_gst is null)
and (abs(a.invoice_gst_amount) = abs(b.invoice_gst_amount) or b.invoice_gst_amount is null)
and (abs(a.invoice_amount_inc_gst) = abs(b.invoice_amount_inc_gst) or b.invoice_amount_inc_gst is null)
and ((a.ta_reference_no = b.ta_reference_no) or b.ta_reference_no is null)
and ((a.main_ta_id = b.main_ta_id) or b.main_ta_id is null)
and (abs(a.commission_amount_exc_gst - b.commission_amount_exc_gst) < 0.000001 or b.commission_amount_exc_gst is null)
and (abs(a.commission_gst_amount - b.commission_gst_amount) < 0.000001 or b.commission_gst_amount is null)
and (abs(a.commission_amount_inc_gst - b.commission_amount_inc_gst) < 0.000001 or b.commission_amount_inc_gst is null)
and (abs(a.closing_balance - b.closing_balance) < 0.000001 or b.closing_balance is null)
and (abs(a.threshold - b.threshold) < 0.000001 or b.threshold is null)
and (abs(a.opening_balance - b.opening_balance) < 0.000001 or b.opening_balance is null)
and ((a.customer_name = b.customer_name) or b.customer_name is null)
and ((a.pams_customer_id = b.pams_customer_id) or b.pams_customer_id is null)
and ((a.account_book_flow_id = b.account_book_flow_id) or b.account_book_flow_id is null)
and (abs(a.admin_fee_before_gst - b.admin_fee_before_gst) < 0.000001 or b.admin_fee_before_gst is null)
and (abs(a.admin_fee_gst_amount - b.admin_fee_gst_amount) < 0.000001 or b.admin_fee_gst_amount is null)
and (abs(a.admin_fee - b.admin_fee) < 0.000001 or b.admin_fee is null)
and ((a.order_date_special_define = b.order_date_special_define) or NULLIF(b.order_date_special_define, '') is null)
and ((a.relation_no = b.relation_no) or b.relation_no is null)
and ((a.gst_rate = b.gst_rate) or b.gst_rate is null)
 group by 1
)
select 'dws_ta_account_balance_detail_report_for_ewallet_ta' AS table_name, if(dw_cnt=dp_cnt and dp_nocount=0 and dw_notfound=0, true, false),
'DW table has ' || dw_cnt || ' rows, DP table has ' || dp_cnt || ' rows. For provided matching criteria, there are '
|| NVL(joined_size,0) ||' rows between the two tables that match.\n DP table not match found ' || NVL(dp_nocount,0) || ' rows. DW table not match found '
|| NVL(dw_notfound,0) ||' rows.\n'
from count_diff left join join_diff"""

codeMap['dws_attractions_sales_report_rws'] = """
-- table dws_attractions_sales_report_rws checking
WITH a as (
    SELECT 1 as flag, order_date_special_define, source, country_of_residence, pams_booking_id, galaxy_order_id, order_status, order_date, order_year, order_month, order_week, order_day, validity_start_date, validity_start_year, validity_start_quarter, validity_start_month, validity_start_week, validity_start_day, show_time, pams_customer_id, galaxy_customer_id, customer_name, category_type, category_name, customer_group, customer_group_name, account_manager, ta_market, ta_market_name, plu, plu_description, offer_code, item_description, age_group, quantity_ordered, quantity_issued, quantity_used, ticket_balance, no_of_tickets_expired, unit_price, total_amount_inc_gst, total_amount_exc_gst, fixed_commission_amount_excl_gst, fixed_commission_gst, fixed_commission_inc_gst, net_sales_revenue, commission_model, theme_park, day_admission, ticket_type, order_lead_time, payment_mode, delivery_method, payment_date, trans_month, main_ta_id, create_time, update_time, order_type, sub_customer_name, sub_customer_id, offer_name, offer_quantity_ordered, offer_quantity_issued, offer_unit_price, total_amount_gst, total_offer_amount_excl_gst, total_offer_gst_amount, total_offer_amount_incl_gst, offer_commission_amount_excl_gst, offer_commission_gst_amount, offer_commission_amount_inc_gst, payment_amount_by_plu, settlement_type, payment_reference_id, invoice_no, created_by, user_role_for_created, process_by, user_role_for_process, ta_reference_no, theme_park_name, gst_rate FROM dws_attractions_sales_report_rws where ds = '100031' and nvl(source_system, 'PSFT') = 'PSFT' and order_date > '${start_time}' and order_date < '${end_time}' -- [SAP] a 侧只取 PSFT 行，显式原列清单（不含新增列）
), b as (
    SELECT 2 as flag,* FROM rws_ads_prd.dws_attractions_sales_report_rws where ds = '100031' and order_date > '${start_time}' and order_date < '${end_time}'
), count_diff as (
      SELECT (SELECT count(1) FROM a) as dw_cnt,(SELECT count(1) FROM b) as dp_cnt
), join_diff as (
    select count_if(a.flag is null) dp_nocount,count_if(b.flag is null) dw_notfound,
    count_if(a.flag is not null and b.flag is not null) joined_size
     from b full join a on
    ((a.source = b.source) or b.source is null)
and ((a.country_of_residence = b.country_of_residence) or b.country_of_residence is null)
and ((a.pams_booking_id = b.pams_booking_id) or b.pams_booking_id is null)
and ((a.galaxy_order_id = b.galaxy_order_id) or b.galaxy_order_id is null)
and ((a.order_status = b.order_status) or b.order_status is null)
and ((a.order_date = b.order_date) or NULLIF(b.order_date, '') is null)
and ((a.order_year = b.order_year) or b.order_year is null)
and ((a.order_month = b.order_month) or b.order_month is null)
and ((a.order_week = b.order_week) or b.order_week is null)
and ((a.order_day = b.order_day) or b.order_day is null)
and ((a.validity_start_date = b.validity_start_date) or NULLIF(b.validity_start_date, '') is null)
and ((a.validity_start_year = b.validity_start_year) or b.validity_start_year is null)
and ((a.validity_start_quarter = b.validity_start_quarter) or b.validity_start_quarter is null)
and ((a.validity_start_month = b.validity_start_month) or b.validity_start_month is null)
and ((a.validity_start_week = b.validity_start_week) or b.validity_start_week is null)
and ((a.validity_start_day = b.validity_start_day) or b.validity_start_day is null)
and ((a.show_time = b.show_time) or NULLIF(b.show_time, '') is null)
and ((a.pams_customer_id = b.pams_customer_id) or b.pams_customer_id is null)
and ((a.galaxy_customer_id = b.galaxy_customer_id) or b.galaxy_customer_id is null)
and ((a.customer_name = b.customer_name) or b.customer_name is null)
and ((a.category_type = b.category_type) or b.category_type is null)
and ((a.category_name = b.category_name) or b.category_name is null)
and ((a.customer_group = b.customer_group) or b.customer_group is null)
and ((a.customer_group_name = b.customer_group_name) or b.customer_group_name is null)
and ((a.account_manager = b.account_manager) or b.account_manager is null)
and ((a.ta_market = b.ta_market) or b.ta_market is null)
and ((a.ta_market_name = b.ta_market_name) or b.ta_market_name is null)
and ((a.plu = b.plu) or b.plu is null)
and ((a.plu_description = b.plu_description) or b.plu_description is null)
and ((a.offer_code = b.offer_code) or b.offer_code is null)
and ((a.item_description = b.item_description) or b.item_description is null)
and ((a.age_group = b.age_group) or b.age_group is null)
and ((a.quantity_ordered = b.quantity_ordered) or b.quantity_ordered is null)
and ((a.quantity_issued = b.quantity_issued) or b.quantity_issued is null)
and ((a.quantity_used = b.quantity_used) or b.quantity_used is null)
and ((a.ticket_balance = b.ticket_balance) or b.ticket_balance is null)
and ((a.no_of_tickets_expired = b.no_of_tickets_expired) or b.no_of_tickets_expired is null)
and (abs(a.unit_price - b.unit_price) < 0.000001 or b.unit_price is null)
and (abs(a.total_amount_inc_gst - b.total_amount_inc_gst) < 0.000001 or b.total_amount_inc_gst is null)
and (abs(a.total_amount_exc_gst - b.total_amount_exc_gst) < 0.000001 or b.total_amount_exc_gst is null)
and (abs(a.fixed_commission_amount_excl_gst - b.fixed_commission_amount_excl_gst) < 0.000001 or b.fixed_commission_amount_excl_gst is null)
and (abs(a.fixed_commission_gst - b.fixed_commission_gst) < 0.000001 or b.fixed_commission_gst is null)
and (abs(a.fixed_commission_inc_gst - b.fixed_commission_inc_gst) < 0.000001 or b.fixed_commission_inc_gst is null)
and (abs(a.net_sales_revenue - b.net_sales_revenue) < 0.000001 or b.net_sales_revenue is null)
and ((a.commission_model = b.commission_model) or b.commission_model is null)
and ((a.theme_park = b.theme_park) or b.theme_park is null)
and ((a.day_admission = b.day_admission) or b.day_admission is null)
and ((a.ticket_type = b.ticket_type) or b.ticket_type is null)
and ((a.order_lead_time = b.order_lead_time) or b.order_lead_time is null)
and ((a.payment_mode = b.payment_mode) or b.payment_mode is null)
and ((a.delivery_method = b.delivery_method) or b.delivery_method is null)
and ((a.payment_date = b.payment_date) or NULLIF(b.payment_date, '') is null)
and ((a.trans_month = b.trans_month) or b.trans_month is null)
and ((a.main_ta_id = b.main_ta_id) or b.main_ta_id is null)
and ((a.order_type = b.order_type) or b.order_type is null)
and ((a.sub_customer_name = b.sub_customer_name) or b.sub_customer_name is null)
and ((a.sub_customer_id = b.sub_customer_id) or b.sub_customer_id is null)
and ((a.offer_name = b.offer_name) or b.offer_name is null)
and ((a.offer_quantity_ordered = b.offer_quantity_ordered) or b.offer_quantity_ordered is null)
and ((a.offer_quantity_issued = b.offer_quantity_issued) or b.offer_quantity_issued is null)
and (abs(a.offer_unit_price - b.offer_unit_price) < 0.000001 or b.offer_unit_price is null)
and (abs(a.total_amount_gst - b.total_amount_gst) < 0.000001 or b.total_amount_gst is null)
and (abs(a.total_offer_amount_excl_gst - b.total_offer_amount_excl_gst) < 0.000001 or b.total_offer_amount_excl_gst is null)
and (abs(a.total_offer_gst_amount - b.total_offer_gst_amount) < 0.000001 or b.total_offer_gst_amount is null)
and (abs(a.total_offer_amount_incl_gst - b.total_offer_amount_incl_gst) < 0.000001 or b.total_offer_amount_incl_gst is null)
and (abs(a.offer_commission_amount_excl_gst - b.offer_commission_amount_excl_gst) < 0.000001 or b.offer_commission_amount_excl_gst is null)
and (abs(a.offer_commission_gst_amount - b.offer_commission_gst_amount) < 0.000001 or b.offer_commission_gst_amount is null)
and (abs(a.offer_commission_amount_inc_gst - b.offer_commission_amount_inc_gst) < 0.000001 or b.offer_commission_amount_inc_gst is null)
and (abs(a.payment_amount_by_plu - b.payment_amount_by_plu) < 0.000001 or b.payment_amount_by_plu is null)
and ((a.settlement_type = b.settlement_type) or b.settlement_type is null)
and (replace(a.payment_reference_id, 'UPC', 'UTPC') = replace(b.payment_reference_id, 'UPC', 'UTPC') or b.payment_reference_id is null)
and ((a.invoice_no = b.invoice_no) or b.invoice_no is null)
and ((a.created_by = b.created_by) or b.created_by is null)
and ((a.user_role_for_created = b.user_role_for_created) or b.user_role_for_created is null)
and ((a.process_by = b.process_by) or b.process_by is null)
and (sort_array(ARRAY_DISTINCT(split(a.user_role_for_process,','))) = sort_array(ARRAY_DISTINCT(split(b.user_role_for_process,','))) or b.user_role_for_process is null)
and ((a.ta_reference_no = b.ta_reference_no) or b.ta_reference_no is null)
and ((a.theme_park_name = b.theme_park_name) or b.theme_park_name is null)
and ((a.order_date_special_define = b.order_date_special_define) or NULLIF(b.order_date_special_define, '') is null)
and ((a.gst_rate = b.gst_rate) or b.gst_rate is null)
 group by 1
)
select 'dws_attractions_sales_report_rws' AS table_name, if(dw_cnt=dp_cnt and dp_nocount=0 and dw_notfound=0, true, false),
'DW table has ' || dw_cnt || ' rows, DP table has ' || dp_cnt || ' rows. For provided matching criteria, there are '
|| NVL(joined_size,0) ||' rows between the two tables that match.\n DP table not match found ' || NVL(dp_nocount,0) || ' rows. DW table not match found '
|| NVL(dw_notfound,0) ||' rows.\n'
from count_diff left join join_diff"""

codeMap['dws_detailed_transaction_report'] = """
-- table dws_detailed_transaction_report checking
WITH a as (
    SELECT 1 as flag, order_date_special_define, transaction_date, transaction_month, invoice_date, transaction_type, category_type, category_name, customer_group, customer_group_name, customer_name, people_soft_customer_id, pams_customer_id, galaxy_customer_id, invoice_no, pams_order_no, invoice_amount_exc_gst, gst_amount, invoice_amount_inc_gst, currency, ta_reference_no, fixed_comm_exc_gst, fixed_comm_inc_gst, fixed_comm_gst_amount, payment_reference_id, main_ta_id, create_time, update_time, commission_discounted_name, cc_type, bci_pcc_no, payment_mode, account_book_flow_id, tax_invoice_or_credit_note_no, ccp, tax_invoice_number, admin_fee, admin_fee_before_gst, admin_fee_gst_amount, relation_no, gst_rate FROM dws_detailed_transaction_report where ds = '100031' and nvl(source_system, 'PSFT') = 'PSFT' and transaction_date > '${start_time}' and transaction_date < '${end_time}' -- [SAP] a 侧只取 PSFT 行，显式原列清单（不含新增列）
), b as (
    SELECT 2 as flag,* FROM rws_ads_prd.dws_detailed_transaction_report where ds = '100031' and transaction_date > '${start_time}' and transaction_date < '${end_time}'
), count_diff as (
      SELECT (SELECT count(1) FROM a) as dw_cnt,(SELECT count(1) FROM b) as dp_cnt
), join_diff as (
    select count_if(a.flag is null) dp_nocount,count_if(b.flag is null) dw_notfound,
    count_if(a.flag is not null and b.flag is not null) joined_size
     from b full join a on
    ((a.transaction_date = b.transaction_date) or NULLIF(b.transaction_date, '') is null)
and ((a.transaction_month = b.transaction_month) or b.transaction_month is null)
and ((a.invoice_date = b.invoice_date) or NULLIF(b.invoice_date, '') is null)
and ((a.transaction_type = b.transaction_type) or b.transaction_type is null)
and ((a.category_type = b.category_type) or b.category_type is null)
and ((a.category_name = b.category_name) or b.category_name is null)
and ((a.customer_group = b.customer_group) or b.customer_group is null)
and ((a.customer_group_name = b.customer_group_name) or b.customer_group_name is null)
and ((a.customer_name = b.customer_name) or b.customer_name is null)
and ((a.people_soft_customer_id = b.people_soft_customer_id) or b.people_soft_customer_id is null)
and ((a.pams_customer_id = b.pams_customer_id) or b.pams_customer_id is null)
and ((a.galaxy_customer_id = b.galaxy_customer_id) or b.galaxy_customer_id is null)
and ((a.invoice_no = b.invoice_no) or b.invoice_no is null)
and ((a.pams_order_no = b.pams_order_no) or b.pams_order_no is null)
and (abs(a.invoice_amount_exc_gst) = abs(b.invoice_amount_exc_gst) or b.invoice_amount_exc_gst is null)
and (abs(a.gst_amount) = abs(b.gst_amount) or b.gst_amount is null)
and (abs(a.invoice_amount_inc_gst) = abs(b.invoice_amount_inc_gst) or b.invoice_amount_inc_gst is null)
and ((a.currency = b.currency) or b.currency is null)
and ((a.ta_reference_no = b.ta_reference_no) or b.ta_reference_no is null)
and (abs(a.fixed_comm_exc_gst - b.fixed_comm_exc_gst) < 0.000001 or b.fixed_comm_exc_gst is null)
and (abs(a.fixed_comm_inc_gst - b.fixed_comm_inc_gst) < 0.000001 or b.fixed_comm_inc_gst is null)
and (abs(a.fixed_comm_gst_amount - b.fixed_comm_gst_amount) < 0.000001 or b.fixed_comm_gst_amount is null)
and (replace(a.payment_reference_id, 'UPC', 'UTPC') = replace(b.payment_reference_id, 'UPC', 'UTPC') or b.payment_reference_id is null)
and ((a.main_ta_id = b.main_ta_id) or b.main_ta_id is null)
and ((a.commission_discounted_name = b.commission_discounted_name) or b.commission_discounted_name is null)
and ((a.cc_type = b.cc_type) or b.cc_type is null)
and ((a.bci_pcc_no = b.bci_pcc_no) or b.bci_pcc_no is null)
and ((a.payment_mode = b.payment_mode) or b.payment_mode is null)
and ((a.account_book_flow_id = b.account_book_flow_id) or b.account_book_flow_id is null)
and (abs(a.admin_fee_before_gst - b.admin_fee_before_gst) < 0.000001 or b.admin_fee_before_gst is null)
and (abs(a.admin_fee_gst_amount - b.admin_fee_gst_amount) < 0.000001 or b.admin_fee_gst_amount is null)
and (abs(a.admin_fee - b.admin_fee) < 0.000001 or b.admin_fee is null)
and ((a.order_date_special_define = b.order_date_special_define) or NULLIF(b.order_date_special_define, '') is null)
and ((a.relation_no = b.relation_no) or b.relation_no is null)
and ((a.gst_rate = b.gst_rate) or b.gst_rate is null)
 group by 1
)
select 'dws_detailed_transaction_report' AS table_name, if(dw_cnt=dp_cnt and dp_nocount=0 and dw_notfound=0, true, false),
'DW table has ' || dw_cnt || ' rows, DP table has ' || dp_cnt || ' rows. For provided matching criteria, there are '
|| NVL(joined_size,0) ||' rows between the two tables that match.\n DP table not match found ' || NVL(dp_nocount,0) || ' rows. DW table not match found '
|| NVL(dw_notfound,0) ||' rows.\n'
from count_diff left join join_diff"""

codeMap['dws_sales_incentive_report_ta'] = """
-- table dws_sales_incentive_report_ta checking
WITH a as (
    SELECT 1 as flag,* FROM dws_sales_incentive_report_ta where ds = '100031' and true
), b as (
    SELECT 2 as flag,* FROM rws_ads_prd.dws_sales_incentive_report_ta where ds = '100031' and true
), count_diff as (
      SELECT (SELECT count(1) FROM a) as dw_cnt,(SELECT count(1) FROM b) as dp_cnt
), join_diff as (
    select count_if(a.flag is null) dp_nocount,count_if(b.flag is null) dw_notfound,
    count_if(a.flag is not null and b.flag is not null) joined_size
     from b full join a on
    ((a.source = b.source) or b.source is null)
and ((a.country_of_residence = b.country_of_residence) or b.country_of_residence is null)
and ((a.offer_code = b.offer_code) or b.offer_code is null)
and ((a.pams_booking_id = b.pams_booking_id) or b.pams_booking_id is null)
and ((a.galaxy_order_id = b.galaxy_order_id) or b.galaxy_order_id is null)
and ((a.theme_park = b.theme_park) or b.theme_park is null)
and ((a.visit_year = b.visit_year) or b.visit_year is null)
and ((a.visit_month = b.visit_month) or b.visit_month is null)
and ((a.visit_start_date = b.visit_start_date) or NULLIF(b.visit_start_date, '') is null)
and ((a.show_time = b.show_time) or NULLIF(b.show_time, '') is null)
and ((a.order_open_year = b.order_open_year) or b.order_open_year is null)
and ((a.order_open_month = b.order_open_month) or b.order_open_month is null)
and ((a.order_int_month = b.order_int_month) or b.order_int_month is null)
and ((a.order_open_date = b.order_open_date) or NULLIF(b.order_open_date, '') is null)
and ((a.order_status = b.order_status) or b.order_status is null)
and ((a.age_group = b.age_group) or b.age_group is null)
and ((a.main_ta_id = b.main_ta_id) or b.main_ta_id is null)
and ((a.offer_name = b.offer_name) or b.offer_name is null)
and ((a.incentive_scheme_name = b.incentive_scheme_name) or b.incentive_scheme_name is null)
and ((a.order_type = b.order_type) or b.order_type is null)
and ((a.offer_quantity_ordered = b.offer_quantity_ordered) or b.offer_quantity_ordered is null)
and ((a.theme_park_name = b.theme_park_name) or b.theme_park_name is null)
and ((a.customer_name = b.customer_name) or b.customer_name is null)
and ((a.customer_id = b.customer_id) or b.customer_id is null)
 group by 1
)
select 'dws_sales_incentive_report_ta' AS table_name, if(dw_cnt=dp_cnt and dp_nocount=0 and dw_notfound=0, true, false),
'DW table has ' || dw_cnt || ' rows, DP table has ' || dp_cnt || ' rows. For provided matching criteria, there are '
|| NVL(joined_size,0) ||' rows between the two tables that match.\n DP table not match found ' || NVL(dp_nocount,0) || ' rows. DW table not match found '
|| NVL(dw_notfound,0) ||' rows.\n'
from count_diff left join join_diff"""

codeMap['dws_ta_account_balance_detail_report_for_ewallet'] = """
-- table dws_ta_account_balance_detail_report_for_ewallet checking
WITH a as (
    SELECT 1 as flag, order_date_special_define, transaction_date, transaction_month, customer_name, customer_group, customer_group_name, category_type, category_name, people_soft_customer_id, pams_customer_id, galaxy_customer_id, transaction_type, invoice_date, invoice_number, pams_order_no, galaxy_order_no, invoice_amount_exc_gst, invoice_gst_amount, invoice_amount_inc_gst, ta_reference_no, main_ta_id, create_time, update_time, commission_amount_exc_gst, commission_gst_amount, commission_amount_inc_gst, closing_balance, threshold, opening_balance, account_book_flow_id, tax_invoice_or_credit_note_no, tax_invoice_number, admin_fee, admin_fee_before_gst, admin_fee_gst_amount, relation_no, gst_rate FROM dws_ta_account_balance_detail_report_for_ewallet where ds = '100031' and nvl(source_system, 'PSFT') = 'PSFT' and transaction_date > '${start_time}' and transaction_date < '${end_time}' -- [SAP] a 侧只取 PSFT 行，显式原列清单（不含新增列）
), b as (
    SELECT 2 as flag,* FROM rws_ads_prd.dws_ta_account_balance_detail_report_for_ewallet where ds = '100031' and transaction_date > '${start_time}' and transaction_date < '${end_time}'
), count_diff as (
      SELECT (SELECT count(1) FROM a) as dw_cnt,(SELECT count(1) FROM b) as dp_cnt
), join_diff as (
    select count_if(a.flag is null) dp_nocount,count_if(b.flag is null) dw_notfound,
    count_if(a.flag is not null and b.flag is not null) joined_size
     from b full join a on
    ((a.transaction_date = b.transaction_date) or NULLIF(b.transaction_date, '') is null)
and ((a.transaction_month = b.transaction_month) or b.transaction_month is null)
and ((a.category_type = b.category_type) or b.category_type is null)
and ((a.category_name = b.category_name) or b.category_name is null)
and ((a.customer_group = b.customer_group) or b.customer_group is null)
and ((a.customer_group_name = b.customer_group_name) or b.customer_group_name is null)
and ((a.customer_name = b.customer_name) or b.customer_name is null)
and ((a.people_soft_customer_id = b.people_soft_customer_id) or b.people_soft_customer_id is null)
and ((a.pams_customer_id = b.pams_customer_id) or b.pams_customer_id is null)
and ((a.galaxy_customer_id = b.galaxy_customer_id) or b.galaxy_customer_id is null)
and ((a.transaction_type = b.transaction_type) or b.transaction_type is null)
and ((a.invoice_date = b.invoice_date) or NULLIF(b.invoice_date, '') is null)
and ((a.invoice_number = b.invoice_number) or b.invoice_number is null)
and ((a.pams_order_no = b.pams_order_no) or b.pams_order_no is null)
and ((a.galaxy_order_no = b.galaxy_order_no) or b.galaxy_order_no is null)
and (abs(a.invoice_amount_exc_gst) = abs(b.invoice_amount_exc_gst) or b.invoice_amount_exc_gst is null)
and (abs(a.invoice_gst_amount) = abs(b.invoice_gst_amount) or b.invoice_gst_amount is null)
and (abs(a.invoice_amount_inc_gst) = abs(b.invoice_amount_inc_gst) or b.invoice_amount_inc_gst is null)
and ((a.ta_reference_no = b.ta_reference_no) or b.ta_reference_no is null)
and ((a.main_ta_id = b.main_ta_id) or b.main_ta_id is null)
and (abs(a.commission_amount_exc_gst - b.commission_amount_exc_gst) < 0.000001 or b.commission_amount_exc_gst is null)
and (abs(a.commission_gst_amount - b.commission_gst_amount) < 0.000001 or b.commission_gst_amount is null)
and (abs(a.commission_amount_inc_gst - b.commission_amount_inc_gst) < 0.000001 or b.commission_amount_inc_gst is null)
and (abs(a.closing_balance - b.closing_balance) < 0.000001 or b.closing_balance is null)
and (abs(a.threshold - b.threshold) < 0.000001 or b.threshold is null)
and (abs(a.opening_balance - b.opening_balance) < 0.000001 or b.opening_balance is null)
and ((a.account_book_flow_id = b.account_book_flow_id) or b.account_book_flow_id is null)
and (abs(a.admin_fee_before_gst - b.admin_fee_before_gst) < 0.000001 or b.admin_fee_before_gst is null)
and (abs(a.admin_fee_gst_amount - b.admin_fee_gst_amount) < 0.000001 or b.admin_fee_gst_amount is null)
and (abs(a.admin_fee - b.admin_fee) < 0.000001 or b.admin_fee is null)
and ((a.order_date_special_define = b.order_date_special_define) or NULLIF(b.order_date_special_define, '') is null)
and ((a.relation_no = b.relation_no) or b.relation_no is null)
and ((a.gst_rate = b.gst_rate) or b.gst_rate is null)
 group by 1
)
select 'dws_ta_account_balance_detail_report_for_ewallet' AS table_name, if(dw_cnt=dp_cnt and dp_nocount=0 and dw_notfound=0, true, false),
'DW table has ' || dw_cnt || ' rows, DP table has ' || dp_cnt || ' rows. For provided matching criteria, there are '
|| NVL(joined_size,0) ||' rows between the two tables that match.\n DP table not match found ' || NVL(dp_nocount,0) || ' rows. DW table not match found '
|| NVL(dw_notfound,0) ||' rows.\n'
from count_diff left join join_diff"""

codeMap['dws_ta_account_balance_detail_report_for_ar_account'] = """
-- table dws_ta_account_balance_detail_report_for_ar_account checking
WITH a as (
    SELECT 1 as flag, transaction_date, transaction_month, category_type, category_name, customer_name, customer_group, customer_group_name, people_soft_customer_id, pams_customer_id, transaction_type, invoice_date, invoice_number, pams_order_no, invoice_amount_exc_gst, invoice_gst_amount, invoice_amount_inc_gst, ta_reference_no, main_ta_id, create_time, update_time, commission_amount_exc_gst, commission_gst_amount, commission_amount_inc_gst, opening_balance, payment, closing_balance, threshold, credit_limit, sales_update, account_book_flow_id, raltion_no, gst_rate FROM dws_ta_account_balance_detail_report_for_ar_account where ds = '100031' and nvl(source_system, 'PSFT') = 'PSFT' and transaction_date > '${start_time}' and transaction_date < '${end_time}' -- [SAP] a 侧只取 PSFT 行，显式原列清单（不含新增列）
), b as (
    SELECT 2 as flag,* FROM rws_ads_prd.dws_ta_account_balance_detail_report_for_ar_account where ds = '100031' and transaction_date > '${start_time}' and transaction_date < '${end_time}'
), count_diff as (
      SELECT (SELECT count(1) FROM a) as dw_cnt,(SELECT count(1) FROM b) as dp_cnt
), join_diff as (
    select count_if(a.flag is null) dp_nocount,count_if(b.flag is null) dw_notfound,
    count_if(a.flag is not null and b.flag is not null) joined_size
     from b full join a on
    ((a.transaction_date = b.transaction_date) or NULLIF(b.transaction_date, '') is null)
and ((a.transaction_month = b.transaction_month) or b.transaction_month is null)
and ((a.category_type = b.category_type) or b.category_type is null)
and ((a.category_name = b.category_name) or b.category_name is null)
and ((a.customer_group = b.customer_group) or b.customer_group is null)
and ((a.customer_group_name = b.customer_group_name) or b.customer_group_name is null)
and ((a.customer_name = b.customer_name) or b.customer_name is null)
and ((a.people_soft_customer_id = b.people_soft_customer_id) or b.people_soft_customer_id is null)
and ((a.pams_customer_id = b.pams_customer_id) or b.pams_customer_id is null)
and ((a.transaction_type = b.transaction_type) or b.transaction_type is null)
and ((a.invoice_date = b.invoice_date) or NULLIF(b.invoice_date, '') is null)
and ((a.invoice_number = b.invoice_number) or b.invoice_number is null)
and ((a.pams_order_no = b.pams_order_no) or b.pams_order_no is null)
and (abs(a.invoice_amount_exc_gst - b.invoice_amount_exc_gst) < 0.000001 or b.invoice_amount_exc_gst is null)
and (abs(a.invoice_gst_amount - b.invoice_gst_amount) < 0.000001 or b.invoice_gst_amount is null)
and (abs(a.invoice_amount_inc_gst - b.invoice_amount_inc_gst) < 0.000001 or b.invoice_amount_inc_gst is null)
and ((a.ta_reference_no = b.ta_reference_no) or b.ta_reference_no is null)
and ((a.main_ta_id = b.main_ta_id) or b.main_ta_id is null)
and (abs(a.commission_amount_exc_gst - b.commission_amount_exc_gst) < 0.000001 or b.commission_amount_exc_gst is null)
and (abs(a.commission_gst_amount - b.commission_gst_amount) < 0.000001 or b.commission_gst_amount is null)
and (abs(a.commission_amount_inc_gst - b.commission_amount_inc_gst) < 0.000001 or b.commission_amount_inc_gst is null)
and (abs(a.opening_balance - b.opening_balance) < 0.000001 or b.opening_balance is null)
and (abs(a.payment - b.payment) < 0.000001 or b.payment is null)
and (abs(a.closing_balance - b.closing_balance) < 0.000001 or b.closing_balance is null)
and (abs(a.threshold - b.threshold) < 0.000001 or b.threshold is null)
and (abs(a.credit_limit - b.credit_limit) < 0.000001 or b.credit_limit is null)
and (abs(a.sales_update - b.sales_update) < 0.000001 or b.sales_update is null)
and ((a.account_book_flow_id = b.account_book_flow_id) or b.account_book_flow_id is null)
and ((a.raltion_no = b.raltion_no) or b.raltion_no is null)
and ((a.gst_rate = b.gst_rate) or b.gst_rate is null)
 group by 1
)
select 'dws_ta_account_balance_detail_report_for_ar_account' AS table_name, if(dw_cnt=dp_cnt and dp_nocount=0 and dw_notfound=0, true, false),
'DW table has ' || dw_cnt || ' rows, DP table has ' || dp_cnt || ' rows. For provided matching criteria, there are '
|| NVL(joined_size,0) ||' rows between the two tables that match.\n DP table not match found ' || NVL(dp_nocount,0) || ' rows. DW table not match found '
|| NVL(dw_notfound,0) ||' rows.\n'
from count_diff left join join_diff"""

codeMap['dws_attendance_incentive_report_p'] = """
-- table dws_attendance_incentive_report_p checking
WITH a as (
    SELECT 1 as flag,* FROM dws_attendance_incentive_report_p where ds = '100031' and true
), b as (
    SELECT 2 as flag,* FROM rws_ads_prd.dws_attendance_incentive_report_p where ds = '100031' and true
), count_diff as (
      SELECT (SELECT count(1) FROM a) as dw_cnt,(SELECT count(1) FROM b) as dp_cnt
), join_diff as (
    select count_if(a.flag is null) dp_nocount,count_if(b.flag is null) dw_notfound,
    count_if(a.flag is not null and b.flag is not null) joined_size
     from b full join a on
    ((a.source = b.source) or b.source is null)
and ((a.country_of_residence = b.country_of_residence) or b.country_of_residence is null)
and ((a.ta_market = b.ta_market) or b.ta_market is null)
and ((a.ta_market_name = b.ta_market_name) or b.ta_market_name is null)
and ((a.category_type = b.category_type) or b.category_type is null)
and ((a.category_name = b.category_name) or b.category_name is null)
and ((a.customer_group = b.customer_group) or b.customer_group is null)
and ((a.customer_group_name = b.customer_group_name) or b.customer_group_name is null)
and ((a.customer_name = b.customer_name) or b.customer_name is null)
and ((a.customer_id = b.customer_id) or b.customer_id is null)
and ((a.galaxy_customer_id = b.galaxy_customer_id) or b.galaxy_customer_id is null)
and ((a.plu = b.plu) or b.plu is null)
and ((a.plu_description = b.plu_description) or b.plu_description is null)
and ((a.offer_code = b.offer_code) or b.offer_code is null)
and ((a.item_description = b.item_description) or b.item_description is null)
and ((a.pams_booking_id = b.pams_booking_id) or b.pams_booking_id is null)
and ((a.galaxy_order_id = b.galaxy_order_id) or b.galaxy_order_id is null)
and ((a.theme_park = b.theme_park) or b.theme_park is null)
and ((a.visit_year = b.visit_year) or b.visit_year is null)
and ((a.visit_month = b.visit_month) or b.visit_month is null)
and ((a.visit_start_date = b.visit_start_date) or NULLIF(b.visit_start_date, '') is null)
and ((a.show_time = b.show_time) or NULLIF(b.show_time, '') is null)
and ((a.order_open_year = b.order_open_year) or b.order_open_year is null)
and ((a.order_open_month = b.order_open_month) or b.order_open_month is null)
and ((a.order_int_month = b.order_int_month) or b.order_int_month is null)
and ((a.order_open_date = b.order_open_date) or NULLIF(b.order_open_date, '') is null)
and ((a.order_status = b.order_status) or b.order_status is null)
and ((a.attendance_year = b.attendance_year) or b.attendance_year is null)
and ((a.attendance_month = b.attendance_month) or b.attendance_month is null)
and ((a.attendance_date = b.attendance_date) or NULLIF(b.attendance_date, '') is null)
and ((a.age_group = b.age_group) or b.age_group is null)
and ((a.no_of_attendance = b.no_of_attendance) or b.no_of_attendance is null)
and (abs(a.ticket_price - b.ticket_price) < 0.000001 or b.ticket_price is null)
and (abs(a.admission_revenue_exc_gst - b.admission_revenue_exc_gst) < 0.000001 or b.admission_revenue_exc_gst is null)
and (abs(a.fixed_commission_amount_excl_gst - b.fixed_commission_amount_excl_gst) < 0.000001 or b.fixed_commission_amount_excl_gst is null)
and (abs(a.fixed_commission_gst - b.fixed_commission_gst) < 0.000001 or b.fixed_commission_gst is null)
and (abs(a.fixed_commission_inc_gst - b.fixed_commission_inc_gst) < 0.000001 or b.fixed_commission_inc_gst is null)
and (abs(a.net_admission_revenue - b.net_admission_revenue) < 0.000001 or b.net_admission_revenue is null)
and ((a.account_manager = b.account_manager) or b.account_manager is null)
and ((a.eligible = b.eligible) or b.eligible is null)
and ((a.main_ta_id = b.main_ta_id) or b.main_ta_id is null)
and ((a.sub_customer_name = b.sub_customer_name) or b.sub_customer_name is null)
and ((a.sub_customer_id = b.sub_customer_id) or b.sub_customer_id is null)
and ((a.offer_name = b.offer_name) or b.offer_name is null)
and ((a.incentive_scheme_name = b.incentive_scheme_name) or b.incentive_scheme_name is null)
and ((a.order_type = b.order_type) or b.order_type is null)
and ((a.theme_park_name = b.theme_park_name) or b.theme_park_name is null)
 group by 1
)
select 'dws_attendance_incentive_report_p' AS table_name, if(dw_cnt=dp_cnt and dp_nocount=0 and dw_notfound=0, true, false),
'DW table has ' || dw_cnt || ' rows, DP table has ' || dp_cnt || ' rows. For provided matching criteria, there are '
|| NVL(joined_size,0) ||' rows between the two tables that match.\n DP table not match found ' || NVL(dp_nocount,0) || ' rows. DW table not match found '
|| NVL(dw_notfound,0) ||' rows.\n'
from count_diff left join join_diff"""

codeMap['dws_buyer_created_tax_invoice_listing_report'] = """
-- table dws_buyer_created_tax_invoice_listing_report checking
WITH a as (
    SELECT 1 as flag, type, customer_name, pams_customer_id, people_soft_customer_id, galaxy_customer_id, bci_tax_invoice_date, bci_tax_invoice_month, bci_tax_invoice_number, pcc_date, pcc_number, gst_indicator, gst_code, total_amount_exc_gst, total_gst_amount, total_amount_inc_amount, main_ta_id, create_time, update_time, tax_invoice_or_credit_note_no, tax_invoice_or_credit_note_date, relation_no, gst_rate FROM dws_buyer_created_tax_invoice_listing_report where ds = '100031' and nvl(source_system, 'PSFT') = 'PSFT' and bci_tax_invoice_date > '${start_time}' and bci_tax_invoice_date < '${end_time}' -- [SAP] a 侧只取 PSFT 行，显式原列清单（不含新增列）
), b as (
    SELECT 2 as flag,* FROM rws_ads_prd.dws_buyer_created_tax_invoice_listing_report where ds = '100031' and bci_tax_invoice_date > '${start_time}' and bci_tax_invoice_date < '${end_time}'
), count_diff as (
      SELECT (SELECT count(1) FROM a) as dw_cnt,(SELECT count(1) FROM b) as dp_cnt
), join_diff as (
    select count_if(a.flag is null) dp_nocount,count_if(b.flag is null) dw_notfound,
    count_if(a.flag is not null and b.flag is not null) joined_size
     from b full join a on
    ((a.type = b.type) or b.type is null)
and ((a.customer_name = b.customer_name) or b.customer_name is null)
and ((a.pams_customer_id = b.pams_customer_id) or b.pams_customer_id is null)
and ((a.people_soft_customer_id = b.people_soft_customer_id) or b.people_soft_customer_id is null)
and ((a.galaxy_customer_id = b.galaxy_customer_id) or b.galaxy_customer_id is null)
and ((a.bci_tax_invoice_date = b.bci_tax_invoice_date) or NULLIF(b.bci_tax_invoice_date, '') is null)
and ((a.bci_tax_invoice_month = b.bci_tax_invoice_month) or b.bci_tax_invoice_month is null)
and ((a.bci_tax_invoice_number = b.bci_tax_invoice_number) or b.bci_tax_invoice_number is null)
and ((a.pcc_date = b.pcc_date) or NULLIF(b.pcc_date, '') is null)
and ((a.pcc_number = b.pcc_number) or b.pcc_number is null)
and ((a.gst_indicator = b.gst_indicator) or b.gst_indicator is null)
and ((a.gst_code = b.gst_code) or b.gst_code is null)
and (abs(a.total_amount_exc_gst - b.total_amount_exc_gst) < 0.000001 or b.total_amount_exc_gst is null)
and (abs(a.total_gst_amount - b.total_gst_amount) < 0.000001 or b.total_gst_amount is null)
and (abs(a.total_amount_inc_amount - b.total_amount_inc_amount) < 0.000001 or b.total_amount_inc_amount is null)
and ((a.main_ta_id = b.main_ta_id) or b.main_ta_id is null)
and ((a.relation_no = b.relation_no) or b.relation_no is null)
and ((a.gst_rate = b.gst_rate) or b.gst_rate is null)
 group by 1
)
select 'dws_buyer_created_tax_invoice_listing_report' AS table_name, if(dw_cnt=dp_cnt and dp_nocount=0 and dw_notfound=0, true, false),
'DW table has ' || dw_cnt || ' rows, DP table has ' || dp_cnt || ' rows. For provided matching criteria, there are '
|| NVL(joined_size,0) ||' rows between the two tables that match.\n DP table not match found ' || NVL(dp_nocount,0) || ' rows. DW table not match found '
|| NVL(dw_notfound,0) ||' rows.\n'
from count_diff left join join_diff"""

codeMap['dws_attractions_sales_report_ta'] = """
-- table dws_attractions_sales_report_ta checking
WITH a as (
    SELECT 1 as flag, order_date_special_define, source, country_of_residence, pams_booking_id, galaxy_order_id, order_status, order_date, order_year, order_month, order_week, order_day, validity_start_date, validity_start_year, validity_start_quarter, validity_start_month, validity_start_week, validity_start_day, show_time, offer_code, age_group, theme_park, day_admission, ticket_type, payment_mode, delivery_method, payment_date, trans_month, main_ta_id, create_time, update_time, order_type, sub_customer_name, sub_customer_id, offer_name, offer_quantity_ordered, offer_quantity_issued, offer_unit_price, total_offer_amount_excl_gst, total_offer_gst_amount, total_offer_amount_incl_gst, offer_commission_amount_excl_gst, offer_commission_gst_amount, offer_commission_amount_inc_gst, settlement_type, payment_reference_id, invoice_no, created_by, user_role_for_created, process_by, user_role_for_process, ta_reference_no, theme_park_name, customer_name, pams_customer_id, gst_rate FROM dws_attractions_sales_report_ta where ds = '100031' and nvl(source_system, 'PSFT') = 'PSFT' and order_date > '${start_time}' and order_date < '${end_time}' -- [SAP] a 侧只取 PSFT 行，显式原列清单（不含新增列）
), b as (
    SELECT 2 as flag,* FROM rws_ads_prd.dws_attractions_sales_report_ta where ds = '100031' and order_date > '${start_time}' and order_date < '${end_time}'
), count_diff as (
      SELECT (SELECT count(1) FROM a) as dw_cnt,(SELECT count(1) FROM b) as dp_cnt
), join_diff as (
    select count_if(a.flag is null) dp_nocount,count_if(b.flag is null) dw_notfound,
    count_if(a.flag is not null and b.flag is not null) joined_size
     from b full join a on
    ((a.source = b.source) or b.source is null)
and ((a.country_of_residence = b.country_of_residence) or b.country_of_residence is null)
and ((a.pams_booking_id = b.pams_booking_id) or b.pams_booking_id is null)
and ((a.galaxy_order_id = b.galaxy_order_id) or b.galaxy_order_id is null)
and ((a.order_status = b.order_status) or b.order_status is null)
and ((a.order_date = b.order_date) or NULLIF(b.order_date, '') is null)
and ((a.order_year = b.order_year) or b.order_year is null)
and ((a.order_month = b.order_month) or b.order_month is null)
and ((a.order_week = b.order_week) or b.order_week is null)
and ((a.order_day = b.order_day) or b.order_day is null)
and ((a.validity_start_date = b.validity_start_date) or NULLIF(b.validity_start_date, '') is null)
and ((a.validity_start_year = b.validity_start_year) or b.validity_start_year is null)
and ((a.validity_start_quarter = b.validity_start_quarter) or b.validity_start_quarter is null)
and ((a.validity_start_month = b.validity_start_month) or b.validity_start_month is null)
and ((a.validity_start_week = b.validity_start_week) or b.validity_start_week is null)
and ((a.validity_start_day = b.validity_start_day) or b.validity_start_day is null)
and ((a.show_time = b.show_time) or NULLIF(b.show_time, '') is null)
and ((a.offer_code = b.offer_code) or b.offer_code is null)
and ((a.age_group is null and b.age_group is null) or if(a.age_group='ADCH','CHAD',a.age_group)=if(b.age_group='ADCH','CHAD',b.age_group))
and (sort_array(ARRAY_DISTINCT(split(a.theme_park,','))) = sort_array(ARRAY_DISTINCT(split(b.theme_park,','))) or b.theme_park is null)
and ((a.day_admission = b.day_admission) or b.day_admission is null)
and ((a.ticket_type = b.ticket_type) or b.ticket_type is null)
and ((a.payment_mode = b.payment_mode) or b.payment_mode is null)
and ((a.delivery_method = b.delivery_method) or b.delivery_method is null)
and ((a.payment_date = b.payment_date) or NULLIF(b.payment_date, '') is null)
and ((a.trans_month = b.trans_month) or b.trans_month is null)
and ((a.main_ta_id = b.main_ta_id) or b.main_ta_id is null)
and ((a.order_type = b.order_type) or b.order_type is null)
and ((a.sub_customer_name = b.sub_customer_name) or b.sub_customer_name is null)
and ((a.sub_customer_id = b.sub_customer_id) or b.sub_customer_id is null)
and ((a.offer_name = b.offer_name) or b.offer_name is null)
and ((a.offer_quantity_ordered = b.offer_quantity_ordered) or b.offer_quantity_ordered is null)
and ((a.offer_quantity_issued = b.offer_quantity_issued) or b.offer_quantity_issued is null)
and (abs(a.offer_unit_price - b.offer_unit_price) < 0.000001 or b.offer_unit_price is null)
and (abs(a.total_offer_amount_excl_gst - b.total_offer_amount_excl_gst) < 0.000001 or b.total_offer_amount_excl_gst is null)
and (abs(a.total_offer_gst_amount - b.total_offer_gst_amount) < 0.000001 or b.total_offer_gst_amount is null)
and (abs(a.total_offer_amount_incl_gst - b.total_offer_amount_incl_gst) < 0.000001 or b.total_offer_amount_incl_gst is null)
and (abs(a.offer_commission_amount_excl_gst - b.offer_commission_amount_excl_gst) < 0.000001 or b.offer_commission_amount_excl_gst is null)
and (abs(a.offer_commission_gst_amount - b.offer_commission_gst_amount) < 0.000001 or b.offer_commission_gst_amount is null)
and (abs(a.offer_commission_amount_inc_gst - b.offer_commission_amount_inc_gst) < 0.000001 or b.offer_commission_amount_inc_gst is null)
and ((a.settlement_type = b.settlement_type) or b.settlement_type is null)
and (replace(a.payment_reference_id, 'UPC', 'UTPC') = replace(b.payment_reference_id, 'UPC', 'UTPC') or b.payment_reference_id is null)
and ((a.invoice_no = b.invoice_no) or b.invoice_no is null)
and ((a.created_by = b.created_by) or b.created_by is null)
and ((a.user_role_for_created = b.user_role_for_created) or b.user_role_for_created is null)
and ((a.process_by = b.process_by) or b.process_by is null)
and ((a.user_role_for_process = b.user_role_for_process) or b.user_role_for_process is null)
and ((a.ta_reference_no = b.ta_reference_no) or b.ta_reference_no is null)
and (sort_array(ARRAY_DISTINCT(split(a.theme_park_name,','))) = sort_array(ARRAY_DISTINCT(split(b.theme_park_name,','))) or b.theme_park_name is null)
and ((a.customer_name = b.customer_name) or b.customer_name is null)
and ((a.pams_customer_id = b.pams_customer_id) or b.pams_customer_id is null)
and ((a.order_date_special_define = b.order_date_special_define) or NULLIF(b.order_date_special_define, '') is null)
and ((a.gst_rate = b.gst_rate) or b.gst_rate is null)
 group by 1
)
select 'dws_attractions_sales_report_ta' AS table_name, if(dw_cnt=dp_cnt and dp_nocount=0 and dw_notfound=0, true, false),
'DW table has ' || dw_cnt || ' rows, DP table has ' || dp_cnt || ' rows. For provided matching criteria, there are '
|| NVL(joined_size,0) ||' rows between the two tables that match.\n DP table not match found ' || NVL(dp_nocount,0) || ' rows. DW table not match found '
|| NVL(dw_notfound,0) ||' rows.\n'
from count_diff left join join_diff"""

codeMap['dws_fixed_commission_report_rws'] = """
-- table dws_fixed_commission_report_rws checking
WITH a as (
    SELECT 1 as flag, source, transaction_date, transaction_month, country_of_residence, category_type, category_name, customer_group, customer_group_name, customer_name, people_soft_customer_id, pams_customer_id, galaxy_customer_id, sub_customer_name, sub_customer_id, gst_indicator, commissionable_ta, pams_booking_id, galaxy_order_id, order_type, order_status, attraction, confirmation_commission_no, bci_no, pcc_no, plu, plu_description, offer_code, offer_name, item_description, age_group, total_amount_excl_gst, total_gst_amount, total_amount_incl_gst, invoice_amount_excl_gst, gst_amount, invoice_amount_incl_gst, ticket_validity_start_date, ticket_quantity, offer_quantity, commission_amount_excl_gst, commission_gst_amount, commission_amount_inc_gst, offer_commission_amount_excl_gst, offer_commission_gst_amount, offer_commission_amount_inc_gst, commission_payment_date, commission_payment_id, commission_payment_type, payment_amount_by_plu, payment_mode, payment_amount, payment_amount_per_ticket, offer_price, commission_rate_per_ticket_inc_gst, commission_rate_per_offer_inc_gst, commission_type, commission_speed_type_key, gst_speed_type_key, theme_park, account_book_id, main_ta_id, create_time, update_time, theme_park_name, invoice_no, order_date_special_define, raltion_no, gst_rate FROM dws_fixed_commission_report_rws where ds = '100031' and nvl(source_system, 'PSFT') = 'PSFT' and transaction_date > '${start_time}' and transaction_date < '${end_time}' -- [SAP] a 侧只取 PSFT 行，显式原列清单（不含新增列）
), b as (
    SELECT 2 as flag,* FROM rws_ads_prd.dws_fixed_commission_report_rws where ds = '100031' and transaction_date > '${start_time}' and transaction_date < '${end_time}'
), count_diff as (
      SELECT (SELECT count(1) FROM a) as dw_cnt,(SELECT count(1) FROM b) as dp_cnt
), join_diff as (
    select count_if(a.flag is null) dp_nocount,count_if(b.flag is null) dw_notfound,
    count_if(a.flag is not null and b.flag is not null) joined_size
     from b full join a on
    ((a.source = b.source) or b.source is null)
and ((a.transaction_date = b.transaction_date) or NULLIF(b.transaction_date, '') is null)
and ((a.transaction_month = b.transaction_month) or b.transaction_month is null)
and ((a.country_of_residence = b.country_of_residence) or b.country_of_residence is null)
and ((a.category_type = b.category_type) or b.category_type is null)
and ((a.category_name = b.category_name) or b.category_name is null)
and ((a.customer_group = b.customer_group) or b.customer_group is null)
and ((a.customer_group_name = b.customer_group_name) or b.customer_group_name is null)
and ((a.customer_name = b.customer_name) or b.customer_name is null)
and ((a.people_soft_customer_id = b.people_soft_customer_id) or b.people_soft_customer_id is null)
and ((a.pams_customer_id = b.pams_customer_id) or b.pams_customer_id is null)
and ((a.galaxy_customer_id = b.galaxy_customer_id) or b.galaxy_customer_id is null)
and ((a.gst_indicator = b.gst_indicator) or b.gst_indicator is null)
and ((a.commissionable_ta = b.commissionable_ta) or b.commissionable_ta is null)
and ((a.pams_booking_id = b.pams_booking_id) or b.pams_booking_id is null)
and ((a.galaxy_order_id = b.galaxy_order_id) or b.galaxy_order_id is null)
and ((a.attraction = b.attraction) or b.attraction is null)
and ((a.confirmation_commission_no = b.confirmation_commission_no) or b.confirmation_commission_no is null)
and ((a.bci_no = b.bci_no) or b.bci_no is null)
and ((a.pcc_no = b.pcc_no) or b.pcc_no is null)
and ((a.plu = b.plu) or b.plu is null)
and ((a.plu_description = b.plu_description) or b.plu_description is null)
and ((a.offer_code = b.offer_code) or b.offer_code is null)
and ((a.item_description = b.item_description) or b.item_description is null)
and ((a.age_group = b.age_group) or b.age_group is null)
and (abs(a.invoice_amount_excl_gst - b.invoice_amount_excl_gst) < 0.000001 or b.invoice_amount_excl_gst is null)
and (abs(a.gst_amount - b.gst_amount) < 0.000001 or b.gst_amount is null)
and (abs(a.invoice_amount_incl_gst - b.invoice_amount_incl_gst) < 0.000001 or b.invoice_amount_incl_gst is null)
and ((a.ticket_validity_start_date = b.ticket_validity_start_date) or NULLIF(b.ticket_validity_start_date, '') is null)
and ((a.ticket_quantity = b.ticket_quantity) or b.ticket_quantity is null)
and (abs(a.commission_amount_excl_gst - b.commission_amount_excl_gst) < 0.000001 or b.commission_amount_excl_gst is null)
and (abs(a.commission_gst_amount - b.commission_gst_amount) < 0.000001 or b.commission_gst_amount is null)
and (abs(a.commission_amount_inc_gst - b.commission_amount_inc_gst) < 0.000001 or b.commission_amount_inc_gst is null)
and ((a.commission_payment_date = b.commission_payment_date) or NULLIF(b.commission_payment_date, '') is null)
and ((a.commission_payment_id = b.commission_payment_id) or b.commission_payment_id is null)
and ((a.commission_payment_type = b.commission_payment_type) or b.commission_payment_type is null)
and ((a.payment_mode = b.payment_mode) or b.payment_mode is null)
and (abs(a.payment_amount - b.payment_amount) < 0.000001 or b.payment_amount is null)
and (abs(a.payment_amount_per_ticket - b.payment_amount_per_ticket) < 0.000001 or b.payment_amount_per_ticket is null)
and (abs(a.commission_rate_per_ticket_inc_gst - b.commission_rate_per_ticket_inc_gst) < 0.000001 or b.commission_rate_per_ticket_inc_gst is null)
and ((a.commission_type = b.commission_type) or b.commission_type is null)
and ((a.commission_speed_type_key = b.commission_speed_type_key) or b.commission_speed_type_key is null)
and ((a.gst_speed_type_key = b.gst_speed_type_key) or b.gst_speed_type_key is null)
and ((a.theme_park = b.theme_park) or b.theme_park is null)
and ((a.account_book_id = b.account_book_id) or b.account_book_id is null)
and ((a.main_ta_id = b.main_ta_id) or b.main_ta_id is null)
and ((a.sub_customer_name = b.sub_customer_name) or b.sub_customer_name is null)
and ((a.sub_customer_id = b.sub_customer_id) or b.sub_customer_id is null)
and ((a.offer_name = b.offer_name) or b.offer_name is null)
and (abs(a.total_amount_excl_gst - b.total_amount_excl_gst) < 0.000001 or b.total_amount_excl_gst is null)
and (abs(a.total_gst_amount - b.total_gst_amount) < 0.000001 or b.total_gst_amount is null)
and (abs(a.total_amount_incl_gst - b.total_amount_incl_gst) < 0.000001 or b.total_amount_incl_gst is null)
and ((a.order_type = b.order_type) or b.order_type is null)
and ((a.order_status = b.order_status) or b.order_status is null)
and ((a.offer_quantity = b.offer_quantity) or b.offer_quantity is null)
and (abs(a.offer_commission_amount_excl_gst - b.offer_commission_amount_excl_gst) < 0.000001 or b.offer_commission_amount_excl_gst is null)
and (abs(a.offer_commission_gst_amount - b.offer_commission_gst_amount) < 0.000001 or b.offer_commission_gst_amount is null)
and (abs(a.offer_commission_amount_inc_gst - b.offer_commission_amount_inc_gst) < 0.000001 or b.offer_commission_amount_inc_gst is null)
and (abs(a.payment_amount_by_plu - b.payment_amount_by_plu) < 0.000001 or b.payment_amount_by_plu is null)
and (abs(a.offer_price - b.offer_price) < 0.000001 or b.offer_price is null)
and (abs(a.commission_rate_per_offer_inc_gst - b.commission_rate_per_offer_inc_gst) < 0.000001 or b.commission_rate_per_offer_inc_gst is null)
and ((a.theme_park_name = b.theme_park_name) or b.theme_park_name is null)
and ((a.order_date_special_define = b.order_date_special_define) or NULLIF(b.order_date_special_define, '') is null)
and ((a.invoice_no = b.invoice_no) or b.invoice_no is null)
and ((a.raltion_no = b.raltion_no) or b.raltion_no is null)
and ((a.gst_rate = b.gst_rate) or b.gst_rate is null)
 group by 1
)
select 'dws_fixed_commission_report_rws' AS table_name, if(dw_cnt=dp_cnt and dp_nocount=0 and dw_notfound=0, true, false),
'DW table has ' || dw_cnt || ' rows, DP table has ' || dp_cnt || ' rows. For provided matching criteria, there are '
|| NVL(joined_size,0) ||' rows between the two tables that match.\n DP table not match found ' || NVL(dp_nocount,0) || ' rows. DW table not match found '
|| NVL(dw_notfound,0) ||' rows.\n'
from count_diff left join join_diff"""

codeMap['dws_ta_account_balance_summary_report_for_ewallet'] = """
-- table dws_ta_account_balance_summary_report_for_ewallet checking
WITH a as (
    SELECT 1 as flag, transaction_date, transaction_month, customer_name, customer_group, customer_group_name, category_type, category_name, people_soft_customer_id, pams_customer_id, opening_balance, payment, utilized_amount, closing_balance, threshold, main_ta_id, create_time, update_time FROM dws_ta_account_balance_summary_report_for_ewallet where ds = '100031' and nvl(source_system, 'PSFT') = 'PSFT' and transaction_date > '${start_time}' and transaction_date < '${end_time}' -- [SAP] a 侧只取 PSFT 行，显式原列清单（不含新增列）
), b as (
    SELECT 2 as flag,* FROM rws_ads_prd.dws_ta_account_balance_summary_report_for_ewallet where ds = '100031' and transaction_date > '${start_time}' and transaction_date < '${end_time}'
), count_diff as (
      SELECT (SELECT count(1) FROM a) as dw_cnt,(SELECT count(1) FROM b) as dp_cnt
), join_diff as (
    select count_if(a.flag is null) dp_nocount,count_if(b.flag is null) dw_notfound,
    count_if(a.flag is not null and b.flag is not null) joined_size
     from b full join a on
    ((a.transaction_date = b.transaction_date) or NULLIF(b.transaction_date, '') is null)
and ((a.transaction_month = b.transaction_month) or b.transaction_month is null)
and ((a.category_type = b.category_type) or b.category_type is null)
and ((a.category_name = b.category_name) or b.category_name is null)
and ((a.customer_group = b.customer_group) or b.customer_group is null)
and ((a.customer_group_name = b.customer_group_name) or b.customer_group_name is null)
and ((a.customer_name = b.customer_name) or b.customer_name is null)
and ((a.people_soft_customer_id = b.people_soft_customer_id) or b.people_soft_customer_id is null)
and ((a.pams_customer_id = b.pams_customer_id) or b.pams_customer_id is null)
and (abs(a.opening_balance - b.opening_balance) < 0.000001 or b.opening_balance is null)
and (abs(a.payment - b.payment) < 0.000001 or b.payment is null)
and (abs(a.utilized_amount - b.utilized_amount) < 0.000001 or b.utilized_amount is null)
and (abs(a.closing_balance - b.closing_balance) < 0.000001 or b.closing_balance is null)
and (abs(a.threshold - b.threshold) < 0.000001 or b.threshold is null)
and ((a.main_ta_id = b.main_ta_id) or b.main_ta_id is null)
 group by 1
)
select 'dws_ta_account_balance_summary_report_for_ewallet' AS table_name, if(dw_cnt=dp_cnt and dp_nocount=0 and dw_notfound=0, true, false),
'DW table has ' || dw_cnt || ' rows, DP table has ' || dp_cnt || ' rows. For provided matching criteria, there are '
|| NVL(joined_size,0) ||' rows between the two tables that match.\n DP table not match found ' || NVL(dp_nocount,0) || ' rows. DW table not match found '
|| NVL(dw_notfound,0) ||' rows.\n'
from count_diff left join join_diff"""

codeMap['dws_ta_account_balance_summary_report_for_araccount_ta'] = """
-- table dws_ta_account_balance_summary_report_for_araccount_ta checking
WITH a as (
    SELECT 1 as flag, transaction_date, transaction_month, opening_balance, payment, utilized_amount, closing_balance, credit_limit, main_ta_id, create_time, update_time, customer_name, pams_customer_id, sales_update FROM dws_ta_account_balance_summary_report_for_araccount_ta where ds = '100031' and nvl(source_system, 'PSFT') = 'PSFT' and transaction_date > '${start_time}' and transaction_date < '${end_time}' -- [SAP] a 侧只取 PSFT 行，显式原列清单（不含新增列）
), b as (
    SELECT 2 as flag,* FROM rws_ads_prd.dws_ta_account_balance_summary_report_for_araccount_ta where ds = '100031' and transaction_date > '${start_time}' and transaction_date < '${end_time}'
), count_diff as (
      SELECT (SELECT count(1) FROM a) as dw_cnt,(SELECT count(1) FROM b) as dp_cnt
), join_diff as (
    select count_if(a.flag is null) dp_nocount,count_if(b.flag is null) dw_notfound,
    count_if(a.flag is not null and b.flag is not null) joined_size
     from b full join a on
    ((a.transaction_date = b.transaction_date) or b.transaction_date is null)
and ((a.transaction_month = b.transaction_month) or b.transaction_month is null)
and ((a.opening_balance = b.opening_balance) or b.opening_balance is null)
and ((a.payment = b.payment) or b.payment is null)
and ((a.utilized_amount = b.utilized_amount) or b.utilized_amount is null)
and ((a.closing_balance = b.closing_balance) or b.closing_balance is null)
and ((a.credit_limit = b.credit_limit) or b.credit_limit is null)
and ((a.main_ta_id = b.main_ta_id) or b.main_ta_id is null)
and ((a.customer_name = b.customer_name) or b.customer_name is null)
and ((a.pams_customer_id = b.pams_customer_id) or b.pams_customer_id is null)
and (abs(a.sales_update - b.sales_update) < 0.000001 or b.sales_update is null)
 group by 1
)
select 'dws_ta_account_balance_summary_report_for_araccount_ta' AS table_name, if(dw_cnt=dp_cnt and dp_nocount=0 and dw_notfound=0, true, false),
'DW table has ' || dw_cnt || ' rows, DP table has ' || dp_cnt || ' rows. For provided matching criteria, there are '
|| NVL(joined_size,0) ||' rows between the two tables that match.\n DP table not match found ' || NVL(dp_nocount,0) || ' rows. DW table not match found '
|| NVL(dw_notfound,0) ||' rows.\n'
from count_diff left join join_diff"""

codeMap['dws_tax_invoice_listing_report_ta'] = """
-- table dws_tax_invoice_listing_report_ta checking
WITH a as (
    SELECT 1 as flag, invoice_date, invoice_number, invoice_amount_exc_gst, gst_amount, invoice_amount_inc_gst, payment_date, payment_month, payment_type, payment_id, payment_reference_id, main_ta_id, create_time, update_time, type, customer_name, pams_customer_id, item_description, gst_code, incentive_amount_exc_gst, incentive_gst_amount, incentive_amount_inc_gst, account_book_flow_id FROM dws_tax_invoice_listing_report_ta where ds = '100031' and nvl(source_system, 'PSFT') = 'PSFT' and invoice_date > '${start_time}' and invoice_date < '${end_time}' -- [SAP] a 侧只取 PSFT 行，显式原列清单（不含新增列）
), b as (
    SELECT 2 as flag,* FROM rws_ads_prd.dws_tax_invoice_listing_report_ta where ds = '100031' and invoice_date > '${start_time}' and invoice_date < '${end_time}'
), count_diff as (
      SELECT (SELECT count(1) FROM a) as dw_cnt,(SELECT count(1) FROM b) as dp_cnt
), join_diff as (
    select count_if(a.flag is null) dp_nocount,count_if(b.flag is null) dw_notfound,
    count_if(a.flag is not null and b.flag is not null) joined_size
     from b full join a on
    ((a.invoice_date = b.invoice_date) or NULLIF(b.invoice_date, '') is null)
and ((a.invoice_number = b.invoice_number) or b.invoice_number is null)
and (abs(a.invoice_amount_exc_gst - b.invoice_amount_exc_gst) < 0.000001 or b.invoice_amount_exc_gst is null)
and (abs(a.gst_amount - b.gst_amount) < 0.000001 or b.gst_amount is null)
and (abs(a.invoice_amount_inc_gst - b.invoice_amount_inc_gst) < 0.000001 or b.invoice_amount_inc_gst is null)
and ((a.payment_date = b.payment_date) or NULLIF(b.payment_date, '') is null)
and ((a.payment_month = b.payment_month) or b.payment_month is null)
and ((a.payment_type = b.payment_type) or b.payment_type is null)
and ((a.payment_id = b.payment_id) or b.payment_id is null)
and (replace(a.payment_reference_id, 'UPC', 'UTPC') = replace(b.payment_reference_id, 'UPC', 'UTPC') or b.payment_reference_id is null)
and ((a.main_ta_id = b.main_ta_id) or b.main_ta_id is null)
and ((a.customer_name = b.customer_name) or b.customer_name is null)
and ((a.pams_customer_id = b.pams_customer_id) or b.pams_customer_id is null)
and ((a.type = b.type) or b.type is null)
and ((a.item_description = b.item_description) or b.item_description is null)
and (abs(a.incentive_amount_exc_gst - b.incentive_amount_exc_gst) < 0.000001 or b.incentive_amount_exc_gst is null)
and (abs(a.incentive_gst_amount - b.incentive_gst_amount) < 0.000001 or b.incentive_gst_amount is null)
and (abs(a.incentive_amount_inc_gst - b.incentive_amount_inc_gst) < 0.000001 or b.incentive_amount_inc_gst is null)
and ((a.account_book_flow_id = b.account_book_flow_id) or b.account_book_flow_id is null)
and ((a.gst_code = b.gst_code) or b.gst_code is null)
 group by 1
)
select 'dws_tax_invoice_listing_report_ta' AS table_name, if(dw_cnt=dp_cnt and dp_nocount=0 and dw_notfound=0, true, false),
'DW table has ' || dw_cnt || ' rows, DP table has ' || dp_cnt || ' rows. For provided matching criteria, there are '
|| NVL(joined_size,0) ||' rows between the two tables that match.\n DP table not match found ' || NVL(dp_nocount,0) || ' rows. DW table not match found '
|| NVL(dw_notfound,0) ||' rows.\n'
from count_diff left join join_diff"""

codeMap['dws_attraction_transaction_report'] = """
-- table dws_attraction_transaction_report checking
WITH a as (
    SELECT 1 as flag,* FROM dws_attraction_transaction_report where ds = '100031' and transaction_date > '${start_time}' and transaction_date < '${end_time}'
), b as (
    SELECT 2 as flag,* FROM rws_ads_prd.dws_attraction_transaction_report where ds = '100031' and transaction_date > '${start_time}' and transaction_date < '${end_time}'
), count_diff as (
      SELECT (SELECT count(1) FROM a) as dw_cnt,(SELECT count(1) FROM b) as dp_cnt
), join_diff as (
    select count_if(a.flag is null) dp_nocount,count_if(b.flag is null) dw_notfound,
    count_if(a.flag is not null and b.flag is not null) joined_size
     from b full join a on
    ((a.source = b.source) or b.source is null)
and ((a.sales_channel = b.sales_channel) or b.sales_channel is null)
and ((a.transaction_date = b.transaction_date) or NULLIF(b.transaction_date, '') is null)
and ((a.transaction_month = b.transaction_month) or b.transaction_month is null)
and ((a.category_type = b.category_type) or b.category_type is null)
and ((a.category_name = b.category_name) or b.category_name is null)
and ((a.customer_group = b.customer_group) or b.customer_group is null)
and ((a.customer_group_name = b.customer_group_name) or b.customer_group_name is null)
and ((a.customer_name = b.customer_name) or b.customer_name is null)
and ((a.pams_customer_id = b.pams_customer_id) or b.pams_customer_id is null)
and ((a.people_soft_customer_id = b.people_soft_customer_id) or b.people_soft_customer_id is null)
and ((a.theme_park = b.theme_park) or b.theme_park is null)
and ((a.plu_code = b.plu_code) or b.plu_code is null)
and ((a.plu_description = b.plu_description) or b.plu_description is null)
and ((a.offer_code = b.offer_code) or b.offer_code is null)
and ((a.offer_description = b.offer_description) or b.offer_description is null)
and ((a.ticket_type = b.ticket_type) or b.ticket_type is null)
and ((a.age_group = b.age_group) or b.age_group is null)
and ((a.pams_order_no = b.pams_order_no) or b.pams_order_no is null)
and ((a.galaxy_order_no = b.galaxy_order_no) or b.galaxy_order_no is null)
and ((a.ta_reference_no = b.ta_reference_no) or b.ta_reference_no is null)
and ((a.payment_type = b.payment_type) or b.payment_type is null)
and (abs(a.ticket_price_inc_gst - b.ticket_price_inc_gst) < 0.000001 or b.ticket_price_inc_gst is null)
and (abs(a.ticket_price_exc_gst - b.ticket_price_exc_gst) < 0.000001 or b.ticket_price_exc_gst is null)
and (abs(a.gst_amount - b.gst_amount) < 0.000001 or b.gst_amount is null)
and ((a.gst_rate = b.gst_rate) or b.gst_rate is null)
and (abs(a.fixed_comm_inc_gst - b.fixed_comm_inc_gst) < 0.000001 or b.fixed_comm_inc_gst is null)
and (abs(a.fixed_comm_exc_gst - b.fixed_comm_exc_gst) < 0.000001 or b.fixed_comm_exc_gst is null)
and ((a.ticket_vid = b.ticket_vid) or b.ticket_vid is null)
and ((a.quantity = b.quantity) or b.quantity is null)
and ((a.ticket_end_date = b.ticket_end_date) or NULLIF(b.ticket_end_date, '') is null)
and ((a.show_time = b.show_time) or NULLIF(b.show_time, '') is null)
and ((a.ticket_usage = b.ticket_usage) or NULLIF(b.ticket_usage, '') is null)
and ((a.transaction_type = b.transaction_type) or b.transaction_type is null)
and ((a.main_ta_id = b.main_ta_id) or b.main_ta_id is null)
and ((a.package_plu_code = b.package_plu_code) or b.package_plu_code is null)
and ((a.package_plu_description = b.package_plu_description) or b.package_plu_description is null)
and ((a.settlement_type = b.settlement_type) or b.settlement_type is null)
and ((a.transaction_status = b.transaction_status) or b.transaction_status is null)
and ((a.order_status = b.order_status) or b.order_status is null)
and ((a.ticket_start_date = b.ticket_start_date) or NULLIF(b.ticket_start_date, '') is null)
and (abs(a.offer_price - b.offer_price) < 0.000001 or b.offer_price is null)
and ((a.theme_park_name = b.theme_park_name) or b.theme_park_name is null)
and ((a.pkg_vid = b.pkg_vid) or b.pkg_vid is null)
 group by 1
)
select 'dws_attraction_transaction_report' AS table_name, if(dw_cnt=dp_cnt and dp_nocount=0 and dw_notfound=0, true, false),
'DW table has ' || dw_cnt || ' rows, DP table has ' || dp_cnt || ' rows. For provided matching criteria, there are '
|| NVL(joined_size,0) ||' rows between the two tables that match.\n DP table not match found ' || NVL(dp_nocount,0) || ' rows. DW table not match found '
|| NVL(dw_notfound,0) ||' rows.\n'
from count_diff left join join_diff"""

codeMap['dws_fixed_commission_report_ta'] = """
-- table dws_fixed_commission_report_ta checking
WITH a as (
    SELECT 1 as flag, source, transaction_date, transaction_month, pams_booking_id, galaxy_order_id, attraction, confirmation_commission_no, bci_no, pcc_no, offer_code, age_group, invoice_amount_excl_gst, gst_amount, invoice_amount_incl_gst, ticket_validity_start_date, commission_payment_date, commission_payment_id, commission_payment_type, payment_mode, payment_amount, commission_type, commission_speed_type_key, gst_speed_type_key, theme_park, account_book_id, main_ta_id, create_time, update_time, offer_name, order_type, order_status, offer_quantity, offer_commission_amount_excl_gst, offer_commission_gst_amount, offer_commission_amount_inc_gst, offer_price, commission_rate_per_offer_inc_gst, theme_park_name, customer_name, pams_customer_id, order_date_special_define, raltion_no, gst_rate FROM dws_fixed_commission_report_ta where ds = '100031' and nvl(source_system, 'PSFT') = 'PSFT' and transaction_date > '${start_time}' and transaction_date < '${end_time}' -- [SAP] a 侧只取 PSFT 行，显式原列清单（不含新增列）
), b as (
    SELECT 2 as flag,* FROM rws_ads_prd.dws_fixed_commission_report_ta where ds = '100031' and transaction_date > '${start_time}' and transaction_date < '${end_time}'
), count_diff as (
      SELECT (SELECT count(1) FROM a) as dw_cnt,(SELECT count(1) FROM b) as dp_cnt
), join_diff as (
    select count_if(a.flag is null) dp_nocount,count_if(b.flag is null) dw_notfound,
    count_if(a.flag is not null and b.flag is not null) joined_size
     from b full join a on
    ((a.source = b.source) or b.source is null)
and ((a.transaction_date = b.transaction_date) or NULLIF(b.transaction_date, '') is null)
and ((a.transaction_month = b.transaction_month) or b.transaction_month is null)
and ((a.pams_booking_id = b.pams_booking_id) or b.pams_booking_id is null)
and ((a.galaxy_order_id = b.galaxy_order_id) or b.galaxy_order_id is null)
and ((a.attraction = b.attraction) or b.attraction is null)
and ((a.confirmation_commission_no = b.confirmation_commission_no) or b.confirmation_commission_no is null)
and ((a.bci_no = b.bci_no) or b.bci_no is null)
and ((a.pcc_no = b.pcc_no) or b.pcc_no is null)
and ((a.offer_code = b.offer_code) or b.offer_code is null)
and ((a.age_group = b.age_group) or b.age_group is null)
and (abs(a.invoice_amount_excl_gst - b.invoice_amount_excl_gst) < 0.000001 or b.invoice_amount_excl_gst is null)
and (abs(a.gst_amount - b.gst_amount) < 0.000001 or b.gst_amount is null)
and (abs(a.invoice_amount_incl_gst - b.invoice_amount_incl_gst) < 0.000001 or b.invoice_amount_incl_gst is null)
and ((a.ticket_validity_start_date = b.ticket_validity_start_date) or NULLIF(b.ticket_validity_start_date, '') is null)
and ((a.commission_payment_date = b.commission_payment_date) or NULLIF(b.commission_payment_date, '') is null)
and ((a.commission_payment_id = b.commission_payment_id) or b.commission_payment_id is null)
and ((a.commission_payment_type = b.commission_payment_type) or b.commission_payment_type is null)
and ((a.payment_mode = b.payment_mode) or b.payment_mode is null)
and (abs(a.payment_amount - b.payment_amount) < 0.000001 or b.payment_amount is null)
and ((a.commission_type = b.commission_type) or b.commission_type is null)
and ((a.commission_speed_type_key = b.commission_speed_type_key) or b.commission_speed_type_key is null)
and ((a.gst_speed_type_key = b.gst_speed_type_key) or b.gst_speed_type_key is null)
and ((a.theme_park = b.theme_park) or b.theme_park is null)
and ((a.account_book_id = b.account_book_id) or b.account_book_id is null)
and ((a.main_ta_id = b.main_ta_id) or b.main_ta_id is null)
and ((a.offer_name = b.offer_name) or b.offer_name is null)
and ((a.order_type = b.order_type) or b.order_type is null)
and ((a.order_status = b.order_status) or b.order_status is null)
and ((a.offer_quantity = b.offer_quantity) or b.offer_quantity is null)
and (abs(a.offer_commission_amount_excl_gst - b.offer_commission_amount_excl_gst) < 0.000001 or b.offer_commission_amount_excl_gst is null)
and (abs(a.offer_commission_gst_amount - b.offer_commission_gst_amount) < 0.000001 or b.offer_commission_gst_amount is null)
and (abs(a.offer_commission_amount_inc_gst - b.offer_commission_amount_inc_gst) < 0.000001 or b.offer_commission_amount_inc_gst is null)
and (abs(a.offer_price - b.offer_price) < 0.000001 or b.offer_price is null)
and (abs(a.commission_rate_per_offer_inc_gst - b.commission_rate_per_offer_inc_gst) < 0.000001 or b.commission_rate_per_offer_inc_gst is null)
and ((a.theme_park_name = b.theme_park_name) or b.theme_park_name is null)
and ((a.customer_name = b.customer_name) or b.customer_name is null)
and ((a.pams_customer_id = b.pams_customer_id) or b.pams_customer_id is null)
and ((a.order_date_special_define = b.order_date_special_define) or NULLIF(b.order_date_special_define, '') is null)
and ((a.raltion_no = b.raltion_no) or b.raltion_no is null)
and ((a.gst_rate = b.gst_rate) or b.gst_rate is null)
 group by 1
)
select 'dws_fixed_commission_report_ta' AS table_name, if(dw_cnt=dp_cnt and dp_nocount=0 and dw_notfound=0, true, false),
'DW table has ' || dw_cnt || ' rows, DP table has ' || dp_cnt || ' rows. For provided matching criteria, there are '
|| NVL(joined_size,0) ||' rows between the two tables that match.\n DP table not match found ' || NVL(dp_nocount,0) || ' rows. DW table not match found '
|| NVL(dw_notfound,0) ||' rows.\n'
from count_diff left join join_diff"""

if __name__ == "__main__":
    do_main()