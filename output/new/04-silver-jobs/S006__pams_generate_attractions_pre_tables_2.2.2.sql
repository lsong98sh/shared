-- ---------------------------------------------------------------------------
-- key      : S006
-- job      : pams_generate_attractions_pre_tables_2.2.2
-- layer    : silver
-- variant  : new
-- target(s): parms.silver_job_sit_dws_attractions_sales_report_rws_tmp6, parms.silver_job_sit_dws_attractions_sales_sum_tmp4, parms.silver_job_sit_dws_attractions_sales_sum_tmp5, parms.silver_job_sit_dws_attractions_sales_sum_tmp6, parms.silver_job_sit_dws_attractions_sales_sum_tmp8, parms.silver_job_sit_dws_attractions_sales_report_ta_tmp
-- baseline : dataworks-new/_parse/code/pams_generate_attractions_pre_tables_2.2.2.txt
-- ds       : removed  (原 ds='100031' 分区过滤已全部剥离)
-- rewrites : {'dropped_ddl': 6, 'pipes': 0, 'decode': 0, 'decode_left': 0, 'wm_concat': 2, 'decimal': 0, 'hints': 0, 'nvl': 0, 'datefunc': 0, 'trunc': 0, 'star': 0}
-- ---------------------------------------------------------------------------
-- 列名对齐 : silver_job_sit_dws_attractions_sales_report_rws_tmp6: 81 列 1:1; silver_job_sit_dws_attractions_sales_sum_tmp4: 7 列 1:1; silver_job_sit_dws_attractions_sales_sum_tmp5: 4 列 1:1; silver_job_sit_dws_attractions_sales_sum_tmp6: 7 列 1:1; silver_job_sit_dws_attractions_sales_sum_tmp8: 7 列 1:1; silver_job_sit_dws_attractions_sales_report_ta_tmp: 48 列 1:1
CREATE OR REPLACE TABLE parms.silver_job_sit_dws_attractions_sales_report_rws_tmp6 USING DELTA AS
select
  a.order_no AS `order_no`,
  a.offer_no AS `offer_no`,
  a.product_basic_price AS `product_basic_price`,
  a.fee_id AS `fee_id`,
  a.inure_time AS `inure_time`,
  a.trans_type AS `trans_type`,
  a.trans_channel AS `trans_channel`,
  a.trans_status AS `trans_status`,
  a.comments AS `comments`,
  a.trans_time AS `trans_time`,
  a.payment_mode AS `payment_mode`,
  a.payment_time AS `payment_time`,
  a.create_by AS `create_by`,
  a.approve_by AS `approve_by`,
  a.trans_order_customer_ta_id AS `trans_order_customer_ta_id`,
  a.ta_name AS `ta_name`,
  a.main_ta_id AS `main_ta_id`,
  a.main_ta_name AS `main_ta_name`,
  a.country AS `country`,
  a.offer_name AS `offer_name`,
  a.calcu_offer_qty AS `calcu_offer_qty`,
  a.calcu_offer_unit_price AS `calcu_offer_unit_price`,
  a.sum_product_qty AS `sum_product_qty`,
  cast(a.ticket_price as double) AS `ticket_price`,
  a.peoplesoft_ar_account_id AS `peoplesoft_ar_account_id`,
  a.agent_ta_mapping_ta_id AS `agent_ta_mapping_ta_id`,
  a.ta_id AS `ta_id`,
  a.market AS `market`,
  a.sales_person AS `sales_person`,
  a.company_name AS `company_name`,
  a.customer_group AS `customer_group`,
  a.category AS `category`,
  a.commission_model AS `commission_model`,
  a.galaxy_customer_id AS `galaxy_customer_id`,
  a.gst_indicator AS `gst_indicator`,
  a.plucode AS `plucode`,
  a.rwsreferenceno AS `rwsreferenceno`,
  a.pludescription AS `pludescription`,
  a.Package_Flag AS `package_flag`,
  a.sum_plu_benefit_voucher_amount AS `sum_plu_benefit_voucher_amount`,
  a.sum_plu_benefit_voucher_tax AS `sum_plu_benefit_voucher_tax`,
  a.park AS `park`,
  a.ParkName AS `parkname`,
  a.sessiontime AS `sessiontime`,
  a.ValidFrom AS `validfrom`,
  a.agegroup AS `agegroup`,
  a.Day_Admission AS `day_admission`,
  a.TicketType AS `tickettype`,
  a.pkg_TicketType AS `pkg_tickettype`,
  a.offer_identifier AS `offer_identifier`,
  a.offer_description AS `offer_description`,
  a.DICT_NAME_category_name AS `dict_name_category_name`,
  a.DICT_NAME_customer_group_name AS `dict_name_customer_group_name`,
  a.DICT_NAME_ta_market_name AS `dict_name_ta_market_name`,
  a.ORDER_SOURCE_CHANNEL AS `order_source_channel`,
  a.AttractionGroupType AS `attractiongrouptype`,
  a.VoucherOnly AS `voucheronly`,
  a.BundleName AS `bundlename`,
  a.ta_reference_no AS `ta_reference_no`,
  a.content_value AS `content_value`,
  a.delivery_mode AS `delivery_mode`,
  a.create_by_role_name_list AS `create_by_role_name_list`,
  a.approve_by_role_name_list AS `approve_by_role_name_list`,
  a.payment_reference_id AS `payment_reference_id`,
  a.invoice_no AS `invoice_no`,
  a.commission_type AS `commission_type`,
  a.commission_status_time AS `commission_status_time`,
  a.card_type AS `card_type`,
  a.offer_price AS `offer_price`,
  a.offer_fee_net_amount AS `offer_fee_net_amount`,
  a.offer_tax_amount AS `offer_tax_amount`,
  a.offer_commission_fee_amount AS `offer_commission_fee_amount`,
  a.offer_commission_tax_amount AS `offer_commission_tax_amount`,
  a.sum_fee_net_amount AS `sum_fee_net_amount`,
  a.sum_tax_amount AS `sum_tax_amount`,
  a.sum_commission_fee_amount AS `sum_commission_fee_amount`,
  a.sum_commission_tax_amount AS `sum_commission_tax_amount`,
  a.ticket_quantity AS `ticket_quantity`,
  a.sum_NumOfPaxReal AS `sum_numofpaxreal`,
  a.sum_quantity_used AS `sum_quantity_used`,
  a.product_No AS `product_no`
from    parms.silver_job_sit_dws_attractions_sales_report_rws_tmp5 a

where   (a.sum_NumOfPaxReal = 0 or a.sum_NumOfPaxReal is null) union all
select
  a.order_no AS `order_no`,
  a.offer_no AS `offer_no`,
  a.product_basic_price AS `product_basic_price`,
  a.fee_id AS `fee_id`,
  a.inure_time AS `inure_time`,
  a.trans_type AS `trans_type`,
  a.trans_channel AS `trans_channel`,
  a.trans_status AS `trans_status`,
  a.comments AS `comments`,
  a.trans_time AS `trans_time`,
  a.payment_mode AS `payment_mode`,
  a.payment_time AS `payment_time`,
  a.create_by AS `create_by`,
  a.approve_by AS `approve_by`,
  a.trans_order_customer_ta_id AS `trans_order_customer_ta_id`,
  a.ta_name AS `ta_name`,
  a.main_ta_id AS `main_ta_id`,
  a.main_ta_name AS `main_ta_name`,
  a.country AS `country`,
  a.offer_name AS `offer_name`,
  a.calcu_offer_qty AS `calcu_offer_qty`,
  a.calcu_offer_unit_price AS `calcu_offer_unit_price`,
  sum(a.sum_product_qty) AS `sum_product_qty`,
  sum(a.ticket_price) AS `ticket_price`,
  a.peoplesoft_ar_account_id AS `peoplesoft_ar_account_id`,
  a.agent_ta_mapping_ta_id AS `agent_ta_mapping_ta_id`,
  a.ta_id AS `ta_id`,
  a.market AS `market`,
  a.sales_person AS `sales_person`,
  a.company_name AS `company_name`,
  a.customer_group AS `customer_group`,
  a.category AS `category`,
  a.commission_model AS `commission_model`,
  a.galaxy_customer_id AS `galaxy_customer_id`,
  a.gst_indicator AS `gst_indicator`,
  a.plucode AS `plucode`,
  a.rwsreferenceno AS `rwsreferenceno`,
  a.pludescription AS `pludescription`,
  a.Package_Flag AS `package_flag`,
  sum(a.sum_plu_benefit_voucher_amount) AS `sum_plu_benefit_voucher_amount`,
  sum(a.sum_plu_benefit_voucher_tax) AS `sum_plu_benefit_voucher_tax`,
  a.park AS `park`,
  a.ParkName AS `parkname`,
  a.sessiontime AS `sessiontime`,
  a.ValidFrom AS `validfrom`,
  a.agegroup AS `agegroup`,
  a.Day_Admission AS `day_admission`,
  a.TicketType AS `tickettype`,
  a.pkg_TicketType AS `pkg_tickettype`,
  a.offer_identifier AS `offer_identifier`,
  a.offer_description AS `offer_description`,
  a.DICT_NAME_category_name AS `dict_name_category_name`,
  a.DICT_NAME_customer_group_name AS `dict_name_customer_group_name`,
  a.DICT_NAME_ta_market_name AS `dict_name_ta_market_name`,
  a.ORDER_SOURCE_CHANNEL AS `order_source_channel`,
  a.AttractionGroupType AS `attractiongrouptype`,
  a.VoucherOnly AS `voucheronly`,
  a.BundleName AS `bundlename`,
  a.ta_reference_no AS `ta_reference_no`,
  a.content_value AS `content_value`,
  a.delivery_mode AS `delivery_mode`,
  a.create_by_role_name_list AS `create_by_role_name_list`,
  a.approve_by_role_name_list AS `approve_by_role_name_list`,
  a.payment_reference_id AS `payment_reference_id`,
  a.invoice_no AS `invoice_no`,
  a.commission_type AS `commission_type`,
  a.commission_status_time AS `commission_status_time`,
  a.card_type AS `card_type`,
  a.offer_price AS `offer_price`,
  a.offer_fee_net_amount AS `offer_fee_net_amount`,
  a.offer_tax_amount AS `offer_tax_amount`,
  a.offer_commission_fee_amount AS `offer_commission_fee_amount`,
  a.offer_commission_tax_amount AS `offer_commission_tax_amount`,
  sum(a.sum_fee_net_amount) AS `sum_fee_net_amount`,
  sum(a.sum_tax_amount) AS `sum_tax_amount`,
  sum(a.sum_commission_fee_amount) AS `sum_commission_fee_amount`,
  sum(a.sum_commission_tax_amount) AS `sum_commission_tax_amount`,
  sum(a.ticket_quantity) AS `ticket_quantity`,
  sum(a.sum_NumOfPaxReal) AS `sum_numofpaxreal`,
  sum(a.sum_quantity_used) AS `sum_quantity_used`,
  a.product_No AS `product_no`
from    parms.silver_job_sit_dws_attractions_sales_report_rws_tmp5 a

where   a.sum_NumOfPaxReal > 0 group by
        a.order_no
        ,a.offer_no
        ,a.product_basic_price
        ,a.fee_id
        ,a.inure_time
        ,a.trans_type
        ,a.trans_channel
        ,a.trans_status
        ,a.comments
        ,a.trans_time
        ,a.payment_mode
        ,a.payment_time
        ,a.create_by
        ,a.approve_by         
        ,a.trans_order_customer_ta_id
        ,a.ta_name
        ,a.main_ta_id
        ,a.main_ta_name
        ,a.country
        ,a.offer_name
        ,a.calcu_offer_qty
        ,a.calcu_offer_unit_price
        
        ,a.peoplesoft_ar_account_id
        ,a.agent_ta_mapping_ta_id
        ,a.ta_id
        ,a.market
        ,a.sales_person
        ,a.company_name
        ,a.customer_group
        ,a.category
        ,a.commission_model
        ,a.galaxy_customer_id
        ,a.gst_indicator
        ,a.plucode
        ,a.rwsreferenceno
        ,a.pludescription
        ,a.Package_Flag
        ,a.park
        ,a.ParkName        
        ,a.sessiontime
        ,a.ValidFrom
        ,a.agegroup
        ,a.Day_Admission
        ,a.TicketType
        ,a.pkg_TicketType        
        ,a.offer_identifier
        ,a.offer_description
        ,a.DICT_NAME_category_name
        ,a.DICT_NAME_customer_group_name
        ,a.DICT_NAME_ta_market_name
        ,a.ORDER_SOURCE_CHANNEL
        ,a.AttractionGroupType
        ,a.VoucherOnly
        ,a.BundleName
        ,a.ta_reference_no
        ,a.content_value
        ,a.delivery_mode
        ,a.create_by_role_name_list
        ,a.approve_by_role_name_list
        ,a.payment_reference_id
        ,a.invoice_no      
        ,a.commission_type
        ,a.commission_status_time
        ,a.card_type        
        ,a.offer_price
        ,a.offer_fee_net_amount 
        ,a.offer_tax_amount 
        ,a.offer_commission_fee_amount 
        ,a.offer_commission_tax_amount 
        ,a.product_No
        ;

CREATE OR REPLACE TABLE parms.silver_job_sit_dws_attractions_sales_sum_tmp4 USING DELTA AS
select
  t.order_no AS `order_no`,
  t.offer_no AS `offer_no`,
  t.fee_id AS `fee_id`,
  sum(t.sum_fee_net_amount) AS `sum_fee_net_amount`,
  sum(t.sum_tax_amount) AS `sum_tax_amount`,
  sum(t.sum_commission_fee_amount) AS `sum_commission_fee_amount`,
  sum(t.sum_commission_tax_amount) AS `sum_commission_tax_amount`
from    (
         select  order_no
                 ,offer_no
                 ,fee_id
                 ,sum_fee_net_amount
                 ,sum_tax_amount
                 ,sum_commission_fee_amount
                 ,sum_commission_tax_amount
                 
         from    parms.silver_job_sit_dws_attractions_sales_report_rws_tmp6
         ) t
group by
        t.order_no
        ,t.offer_no
        ,t.fee_id
        ;

CREATE OR REPLACE TABLE parms.silver_job_sit_dws_attractions_sales_sum_tmp5 USING DELTA AS
select
  t.order_no AS `order_no`,
  t.fee_id AS `fee_id`,
  sum(t.sum_fee_net_amount) AS `sum_fee_net_amount`,
  sum(t.sum_tax_amount) AS `sum_tax_amount`
from    parms.silver_job_sit_dws_attractions_sales_report_rws_tmp6 t
group by
        t.order_no
        ,t.fee_id
        ;

CREATE OR REPLACE TABLE parms.silver_job_sit_dws_attractions_sales_sum_tmp6 USING DELTA AS
select
  t.order_no AS `order_no`,
  t.plucode AS `plucode`,
  t.ticket_price AS `ticket_price`,
  t.fee_id AS `fee_id`,
  sum(t.sum_fee_net_amount) AS `sum_fee_net_amount`,
  sum(t.sum_tax_amount) AS `sum_tax_amount`,
  sum(t.sum_fee_net_amount_exclude_voucher) AS `sum_fee_net_amount_exclude_voucher`
from    (
        select  t.order_no
                ,t.plucode
                ,t.ticket_price
                ,t.fee_id
                
                
                ,case when t.AttractionGroupType = 'Multiple' 
                            and (t.sum_NumOfPaxReal = 0 or t.sum_NumOfPaxReal is null)
                            and t.tickettype <> 'Voucher'
                        then sum(t.sum_fee_net_amount + t.sum_plu_benefit_voucher_amount)
                    else sum(t.sum_fee_net_amount)
                    end as sum_fee_net_amount
                ,case when t.AttractionGroupType = 'Multiple' and (t.sum_NumOfPaxReal = 0 or t.sum_NumOfPaxReal is null)
                            and t.tickettype <> 'Voucher'
                        then sum(t.sum_tax_amount + t.sum_plu_benefit_voucher_tax)
                    else sum(t.sum_tax_amount)
                    end as sum_tax_amount 
                
                ,sum(t.sum_fee_net_amount) as sum_fee_net_amount_exclude_voucher
                
        from    parms.silver_job_sit_dws_attractions_sales_report_rws_tmp6 t
        group by
                t.order_no
                ,t.plucode
                ,t.ticket_price
                ,t.fee_id
                ,t.AttractionGroupType
                ,t.sum_NumOfPaxReal
                ,t.tickettype
                
        ) t
group by
        t.order_no
        ,t.plucode
        ,t.ticket_price
        ,t.fee_id
        ;

CREATE OR REPLACE TABLE parms.silver_job_sit_dws_attractions_sales_sum_tmp8 USING DELTA AS
select
  t.order_no AS `order_no`,
  t.offer_no AS `offer_no`,
  t.agegroup AS `agegroup`,
  t.park AS `park`,
  t.fee_id AS `fee_id`,
  sum(t.sum_fee_net_amount) AS `sum_fee_net_amount`,
  sum(t.sum_tax_amount) AS `sum_tax_amount`
from    (
        select  t.order_no
                ,t.offer_no
                ,t.agegroup
                ,t.park
                ,t.fee_id
                
                
                ,case when t.AttractionGroupType = 'Multiple' 
                            and (t.sum_NumOfPaxReal = 0 or t.sum_NumOfPaxReal is null)
                            and t.tickettype <> 'Voucher'
                        then sum(t.sum_fee_net_amount + t.sum_plu_benefit_voucher_amount)
                    else sum(t.sum_fee_net_amount)
                    end as sum_fee_net_amount
                ,case when t.AttractionGroupType = 'Multiple' and (t.sum_NumOfPaxReal = 0 or t.sum_NumOfPaxReal is null)
                            and t.tickettype <> 'Voucher'
                        then sum(t.sum_tax_amount + t.sum_plu_benefit_voucher_tax)
                    else sum(t.sum_tax_amount)
                    end as sum_tax_amount 
                
        from    parms.silver_job_sit_dws_attractions_sales_report_rws_tmp6 t
        group by
                t.order_no
                ,t.offer_no
                ,t.agegroup
                ,t.park
                ,t.fee_id
                ,t.AttractionGroupType
                ,t.sum_NumOfPaxReal
                ,t.tickettype
                
        ) t
group by
        t.order_no
        ,t.offer_no
        ,t.agegroup
        ,t.park
        ,t.fee_id
        ;

CREATE OR REPLACE TABLE parms.silver_job_sit_dws_attractions_sales_report_ta_tmp USING DELTA AS
select
  a.order_no AS `order_no`,
  a.offer_no AS `offer_no`,
  a.fee_id AS `fee_id`,
  a.trans_type AS `trans_type`,
  a.trans_channel AS `trans_channel`,
  a.trans_status AS `trans_status`,
  a.comments AS `comments`,
  a.trans_time AS `trans_time`,
  a.payment_mode AS `payment_mode`,
  a.payment_time AS `payment_time`,
  a.create_by AS `create_by`,
  a.approve_by AS `approve_by`,
  a.ta_id AS `ta_id`,
  a.company_name AS `company_name`,
  a.trans_order_customer_ta_id AS `trans_order_customer_ta_id`,
  a.ta_name AS `ta_name`,
  a.main_ta_id AS `main_ta_id`,
  a.country AS `country`,
  a.offer_name AS `offer_name`,
  a.calcu_offer_qty AS `calcu_offer_qty`,
  a.calcu_offer_unit_price AS `calcu_offer_unit_price`,
  a.sum_NumOfPaxReal AS `sum_numofpaxreal`,
  sum(a.sum_product_qty) AS `sum_product_qty`,
  a.gst_indicator AS `gst_indicator`,
  a.rwsreferenceno AS `rwsreferenceno`,
  a.Package_Flag AS `package_flag`,
  concat_ws(',',sort_array(split(concat_ws(',', sort_array(collect_list(a.park))),';'))) AS `park`,
  concat_ws(',',sort_array(split(concat_ws(',', sort_array(collect_list(a.ParkName))),';'))) AS `parkname`,
  a.sessiontime AS `sessiontime`,
  a.ValidFrom AS `validfrom`,
  a.agegroup AS `agegroup`,
  a.offer_identifier AS `offer_identifier`,
  a.ta_reference_no AS `ta_reference_no`,
  a.delivery_mode AS `delivery_mode`,
  a.create_by_role_name_list AS `create_by_role_name_list`,
  a.approve_by_role_name_list AS `approve_by_role_name_list`,
  a.payment_reference_id AS `payment_reference_id`,
  a.ORDER_SOURCE_CHANNEL AS `order_source_channel`,
  a.AttractionGroupType AS `attractiongrouptype`,
  a.voucheronly AS `voucheronly`,
  a.BundleName AS `bundlename`,
  a.invoice_no AS `invoice_no`,
  a.card_type AS `card_type`,
  a.offer_fee_net_amount AS `offer_fee_net_amount`,
  a.offer_tax_amount AS `offer_tax_amount`,
  sum(a.sum_commission_fee_amount) AS `sum_commission_fee_amount`,
  sum(a.sum_commission_tax_amount) AS `sum_commission_tax_amount`,
  a.product_No AS `product_no`
from    (
        select  
                a.order_no
                ,a.offer_no
                ,a.fee_id
                
                ,a.trans_type
                ,a.trans_channel
                ,a.trans_status
                ,a.comments
                ,a.trans_time
                ,a.payment_mode
                ,a.payment_time
                ,a.create_by
                ,a.approve_by
                ,a.ta_id
                ,a.company_name         
                ,a.trans_order_customer_ta_id
                ,a.ta_name
                ,a.main_ta_id
                ,a.country
                ,a.offer_name
                ,a.calcu_offer_qty calcu_offer_qty
                ,a.calcu_offer_unit_price
                ,a.sum_NumOfPaxReal
                ,sum(a.sum_product_qty) as sum_product_qty
                ,a.gst_indicator
                ,a.rwsreferenceno
                ,a.Package_Flag
                ,a.park     
                ,a.ParkName
                ,a.sessiontime
                ,a.ValidFrom
                ,a.agegroup
                
                
                ,a.offer_identifier
                ,a.ta_reference_no
                ,a.delivery_mode
                ,a.create_by_role_name_list
                ,a.approve_by_role_name_list
                ,a.payment_reference_id
                ,a.ORDER_SOURCE_CHANNEL
                ,a.AttractionGroupType
                ,a.voucheronly
                ,a.BundleName
                ,a.invoice_no   
                
                ,a.card_type        
                
                
                ,a.offer_fee_net_amount 
                ,a.offer_tax_amount 
                ,sum(a.sum_commission_fee_amount) as sum_commission_fee_amount 
                ,sum(a.sum_commission_tax_amount) as sum_commission_tax_amount 
                ,a.product_No
                
        from    parms.silver_job_sit_dws_attractions_sales_report_rws_tmp6 a
        where   
                a.TicketType not in ('Voucher','Others','MP MARKER')
        and     a.plucode not in ('SEABTPPTABSRVA00ED01') 
        and     a.VoucherOnly = 'No' group by
                a.order_no
                ,a.offer_no
                ,a.fee_id
                
                ,a.trans_type
                ,a.trans_channel
                ,a.trans_status
                ,a.comments
                ,a.trans_time
                ,a.payment_mode
                ,a.payment_time
                ,a.create_by
                ,a.approve_by         
                ,a.ta_id
                ,a.company_name
                ,a.trans_order_customer_ta_id
                ,a.ta_name
                ,a.main_ta_id
                ,a.country
                ,a.offer_name
                ,a.calcu_offer_qty
                ,a.calcu_offer_unit_price
                ,a.sum_NumOfPaxReal
                ,a.gst_indicator
                ,a.rwsreferenceno
                ,a.Package_Flag
                ,a.park     
                ,a.ParkName           
                ,a.sessiontime
                ,a.ValidFrom
                ,a.agegroup
                
                
                ,a.offer_identifier
                ,a.ta_reference_no
                ,a.delivery_mode
                ,a.create_by_role_name_list
                ,a.approve_by_role_name_list
                ,a.payment_reference_id
                ,a.ORDER_SOURCE_CHANNEL
                ,a.AttractionGroupType
                ,a.voucheronly
                ,a.BundleName
                ,a.invoice_no     
                
                ,a.card_type        
                ,a.offer_fee_net_amount 
                ,a.offer_tax_amount 
                ,a.product_No
                
        ) a
group by
        a.order_no
        ,a.offer_no
        ,a.fee_id
        
        ,a.trans_type
        ,a.trans_channel
        ,a.trans_status
        ,a.comments
        ,a.trans_time
        ,a.payment_mode
        ,a.payment_time
        ,a.create_by
        ,a.approve_by         
        ,a.ta_id
        ,a.company_name
        ,a.trans_order_customer_ta_id
        ,a.ta_name
        ,a.main_ta_id
        ,a.country
        ,a.offer_name
        ,a.calcu_offer_qty
        ,a.calcu_offer_unit_price
        ,a.sum_NumOfPaxReal
        ,a.gst_indicator
        ,a.rwsreferenceno
        ,a.Package_Flag          
        ,a.sessiontime
        ,a.ValidFrom
        ,a.agegroup       
        ,a.offer_identifier
        ,a.ta_reference_no
        ,a.delivery_mode
        ,a.create_by_role_name_list
        ,a.approve_by_role_name_list
        ,a.payment_reference_id
        ,a.ORDER_SOURCE_CHANNEL
        ,a.AttractionGroupType
        ,a.voucheronly
        ,a.BundleName
        ,a.invoice_no      
        
        ,a.card_type        
        ,a.offer_fee_net_amount
        ,a.offer_tax_amount
        ,a.product_No
                

union all

select
  a.order_no AS `order_no`,
  a.offer_no AS `offer_no`,
  a.fee_id AS `fee_id`,
  a.trans_type AS `trans_type`,
  a.trans_channel AS `trans_channel`,
  a.trans_status AS `trans_status`,
  a.comments AS `comments`,
  a.trans_time AS `trans_time`,
  a.payment_mode AS `payment_mode`,
  a.payment_time AS `payment_time`,
  a.create_by AS `create_by`,
  a.approve_by AS `approve_by`,
  a.ta_id AS `ta_id`,
  a.company_name AS `company_name`,
  a.trans_order_customer_ta_id AS `trans_order_customer_ta_id`,
  a.ta_name AS `ta_name`,
  a.main_ta_id AS `main_ta_id`,
  a.country AS `country`,
  a.offer_name AS `offer_name`,
  a.calcu_offer_qty AS `calcu_offer_qty`,
  a.calcu_offer_unit_price AS `calcu_offer_unit_price`,
  a.sum_NumOfPaxReal AS `sum_numofpaxreal`,
  sum(a.sum_product_qty) AS `sum_product_qty`,
  a.gst_indicator AS `gst_indicator`,
  a.rwsreferenceno AS `rwsreferenceno`,
  a.Package_Flag AS `package_flag`,
  a.park AS `park`,
  a.ParkName AS `parkname`,
  a.sessiontime AS `sessiontime`,
  a.ValidFrom AS `validfrom`,
  a.agegroup AS `agegroup`,
  a.offer_identifier AS `offer_identifier`,
  a.ta_reference_no AS `ta_reference_no`,
  a.delivery_mode AS `delivery_mode`,
  a.create_by_role_name_list AS `create_by_role_name_list`,
  a.approve_by_role_name_list AS `approve_by_role_name_list`,
  a.payment_reference_id AS `payment_reference_id`,
  a.ORDER_SOURCE_CHANNEL AS `order_source_channel`,
  a.AttractionGroupType AS `attractiongrouptype`,
  a.voucheronly AS `voucheronly`,
  a.BundleName AS `bundlename`,
  a.invoice_no AS `invoice_no`,
  a.card_type AS `card_type`,
  a.offer_fee_net_amount AS `offer_fee_net_amount`,
  a.offer_tax_amount AS `offer_tax_amount`,
  sum(a.sum_commission_fee_amount) AS `sum_commission_fee_amount`,
  sum(a.sum_commission_tax_amount) AS `sum_commission_tax_amount`,
  a.product_No AS `product_no`
from    parms.silver_job_sit_dws_attractions_sales_report_rws_tmp6 a
where   
        
        a.VoucherOnly = 'Yes' group by
        a.order_no
        ,a.offer_no
        ,a.fee_id
        
        ,a.trans_type
        ,a.trans_channel
        ,a.trans_status
        ,a.comments
        ,a.trans_time
        ,a.payment_mode
        ,a.payment_time
        ,a.create_by
        ,a.approve_by         
        ,a.ta_id
        ,a.company_name
        ,a.trans_order_customer_ta_id
        ,a.ta_name
        ,a.main_ta_id
        ,a.country
        ,a.offer_name
        ,a.calcu_offer_qty
        ,a.calcu_offer_unit_price
        ,a.sum_NumOfPaxReal
        ,a.gst_indicator
        ,a.rwsreferenceno
        ,a.Package_Flag
        ,a.park     
        ,a.ParkName           
        ,a.sessiontime
        ,a.ValidFrom
        ,a.agegroup       
        ,a.offer_identifier
        ,a.ta_reference_no
        ,a.delivery_mode
        ,a.create_by_role_name_list
        ,a.approve_by_role_name_list
        ,a.payment_reference_id
        ,a.ORDER_SOURCE_CHANNEL
        ,a.AttractionGroupType
        ,a.voucheronly
        ,a.BundleName
        ,a.invoice_no      
        ,a.card_type        
        
        
        ,a.offer_fee_net_amount 
        ,a.offer_tax_amount 
        ,a.product_No
        ;
