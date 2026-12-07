-- ---------------------------------------------------------------------------
-- key      : S011
-- job      : pams_generate_ticket_pre_tables_2.1.2
-- layer    : silver
-- variant  : new
-- target(s): parms.silver_job_sit_dws_fixed_commission_rws_tmp7, parms.silver_job_sit_dws_fixed_commission_rws_tmp8, parms.silver_job_sit_dws_sales_incentive_report_tmp, parms.silver_job_sit_dws_sales_incentive_report_tmp2, parms.silver_job_sit_dws_sales_incentive_report_tmp3, parms.silver_job_sit_dws_sales_incentive_report_tmp_ta, parms.silver_job_sit_dws_attendance_incentive_report_p_tmp, parms.silver_job_sit_dws_attendance_incentive_report_p_tmp2, parms.silver_job_sit_dws_attendance_incentive_report_p_tmp_ta
-- baseline : dataworks-new/_parse/code/pams_generate_ticket_pre_tables_2.1.2.txt
-- ds       : removed  (原 ds='100031' 分区过滤已全部剥离)
-- rewrites : {'dropped_ddl': 9, 'pipes': 2, 'decode': 4, 'decode_left': 0, 'wm_concat': 4, 'decimal': 0, 'hints': 0, 'nvl': 4, 'datefunc': 0, 'trunc': 0, 'star': 0}
-- ---------------------------------------------------------------------------
-- 列名对齐 : silver_job_sit_dws_fixed_commission_rws_tmp7: 5 列 1:1; silver_job_sit_dws_fixed_commission_rws_tmp8: 7 列 1:1; silver_job_sit_dws_sales_incentive_report_tmp: 61 列 1:1; silver_job_sit_dws_sales_incentive_report_tmp2: 38 列 1:1; silver_job_sit_dws_sales_incentive_report_tmp3: 38 列 1:1; silver_job_sit_dws_sales_incentive_report_tmp_ta: 27 列 1:1
CREATE OR REPLACE TABLE parms.silver_job_sit_dws_fixed_commission_rws_tmp7 USING DELTA AS
select
  tt.order_no AS `order_no`,
  tt.offer_no AS `offer_no`,
  tt.fee_id AS `fee_id`,
  tt.offer_price AS `offer_price`,
  sum(offer_qty) AS `sum_offer_qty`
from    (
            select  t.order_no
                    ,t.fee_id
                    ,t.offer_no
                    ,t.offer_id
                    ,t.offer_qty
                    ,sum(t.fee_net_amount) as offer_price
                    
            from    parms.silver_job_sit_dws_fixed_commission_rws_tmp t
            group by
                    t.order_no
                    ,t.fee_id
                    ,t.offer_no
                    ,t.offer_id
                    ,t.offer_qty
                    
        ) tt
group by
        tt.order_no
        ,tt.fee_id
        ,tt.offer_no
        ,tt.offer_price
        ;

CREATE OR REPLACE TABLE parms.silver_job_sit_dws_fixed_commission_rws_tmp8 USING DELTA AS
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
                
        from    parms.silver_job_sit_dws_fixed_commission_rws_tmp3 t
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

CREATE OR REPLACE TABLE parms.silver_job_sit_dws_sales_incentive_report_tmp USING DELTA AS
select
  a.order_no AS `order_no`,
  a.offer_no AS `offer_no`,
  a.VisualId AS `visualid`,
  a.product_basic_price AS `product_basic_price`,
  a.product_qty AS `product_qty`,
  substr(a.inure_time,1,10) AS `inure_time`,
  a.trans_type AS `trans_type`,
  a.trans_channel AS `trans_channel`,
  a.trans_status AS `trans_status`,
  a.comments AS `comments`,
  a.trans_time AS `trans_time`,
  a.trans_fee AS `trans_fee`,
  a.payment_mode AS `payment_mode`,
  a.trans_order_customer_ta_id AS `trans_order_customer_ta_id`,
  a.ta_name AS `ta_name`,
  a.main_ta_id AS `main_ta_id`,
  a.country AS `country`,
  a.offer_name AS `offer_name`,
  a.peoplesoft_ar_account_id AS `peoplesoft_ar_account_id`,
  a.agent_ta_mapping_ta_id AS `agent_ta_mapping_ta_id`,
  a.ta_id AS `ta_id`,
  a.market AS `market`,
  a.sales_person AS `sales_person`,
  a.company_name AS `company_name`,
  a.customer_group AS `customer_group`,
  a.category AS `category`,
  a.galaxy_customer_id AS `galaxy_customer_id`,
  a.plucode AS `plucode`,
  a.rwsreferenceno AS `rwsreferenceno`,
  a.pludescription AS `pludescription`,
  a.park AS `park`,
  a.ParkName AS `parkname`,
  a.sessiontime AS `sessiontime`,
  a.ValidFrom AS `validfrom`,
  CASE WHEN a.agegroup = 'Child' THEN 'CH' WHEN a.agegroup = 'Adult' THEN 'AD' WHEN a.agegroup = 'Senior' THEN 'SN' ELSE a.agegroup END AS `agegroup`,
  a.offer_identifier AS `offer_identifier`,
  a.offer_description AS `offer_description`,
  a.DICT_NAME_category_name AS `dict_name_category_name`,
  a.DICT_NAME_customer_group_name AS `dict_name_customer_group_name`,
  a.DICT_NAME_ta_market_name AS `dict_name_ta_market_name`,
  a.ORDER_SOURCE_CHANNEL AS `order_source_channel`,
  a.transaction_id AS `transaction_id`,
  a.account_book_type AS `account_book_type`,
  a.account_book_id AS `account_book_id`,
  a.filename AS `filename`,
  a.gst_reg_no AS `gst_reg_no`,
  a.fee_net_amount AS `fee_net_amount`,
  a.tax_amount AS `tax_amount`,
  a.offer_qty AS `offer_qty`,
  a.TicketType AS `tickettype`,
  a.VoucherOnly AS `voucheronly`,
  a.NumOfPaxReal AS `numofpaxreal`,
  a.AttractionGroupType AS `attractiongrouptype`,
  a.offer_price AS `offer_price`,
  b.fee_id AS `fee_id`,
  b.commission_fee_amount AS `commission_fee_amount`,
  b.commission_tax_amount AS `commission_tax_amount`,
  b.commission_type AS `commission_type`,
  b.commission_status AS `commission_status`,
  b.commission_status_time AS `commission_status_time`,
  c.commission_name AS `commission_name`
from    parms.silver_job_sit_fct_trans_sub_order_product_di a
inner join
        (
            select  fee_id
                    ,order_no
                    ,commodity_inst_id
                    ,commodity_spec_id
                    ,commission_type
                    ,commission_status
                    ,commission_status_time
                    ,commission_fee_amount
                    ,commission_tax_amount
            from    parms.silver_job_sit_fct_agent_commission_fee_commodity_di
            where   commission_type = 'Tiered'
            and     commission_status = 'Tiered_Complete' ) b
on      a.order_no = b.order_no
and     a.VisualId = b.commodity_inst_id
and     a.plucode = b.commodity_spec_id
left outer join
        (
        select  a.order_no
                ,a.commodity_inst_id
                ,e.commission_name
        from    parms.bronze_raw_agent_agent_commission_order_commodity a
        inner join
                parms.bronze_raw_agent_agent_commission_order_commodity_catalog b
        on      a.order_no = b.order_no inner join
                parms.bronze_raw_agent_agent_commission_commodity_catalog c
        on      b.commodity_path = c.commodity_path inner join
                parms.bronze_raw_agent_agent_commission_commodity_binding d                
        on      c.commodity_catalog_id = d.commodity_catalog_id inner join
                parms.bronze_raw_agent_agent_commission_template e
        on      d.tpl_id = e.tpl_id group by
                a.order_no
                ,a.commodity_inst_id
                ,e.commission_name
        ) c
on      case when a.trans_type = 'booking'
               then a.order_no
             when a.trans_type in ('refund','revalidation')
               then a.relation_order_no
             end   = c.order_no  
and     a.VisualId = c.commodity_inst_id  

where   a.trans_status in ('Confirmed','Complete')
and     a.trans_channel = 'Pams' union all
select
  a.order_no AS `order_no`,
  a.offer_no AS `offer_no`,
  a.VisualId AS `visualid`,
  a.product_basic_price AS `product_basic_price`,
  a.product_qty AS `product_qty`,
  substr(a.inure_time,1,10) AS `inure_time`,
  a.trans_type AS `trans_type`,
  a.trans_channel AS `trans_channel`,
  a.trans_status AS `trans_status`,
  a.comments AS `comments`,
  a.trans_time AS `trans_time`,
  a.trans_fee AS `trans_fee`,
  a.payment_mode AS `payment_mode`,
  a.trans_order_customer_ta_id AS `trans_order_customer_ta_id`,
  a.ta_name AS `ta_name`,
  a.main_ta_id AS `main_ta_id`,
  a.country AS `country`,
  a.offer_name AS `offer_name`,
  a.peoplesoft_ar_account_id AS `peoplesoft_ar_account_id`,
  a.agent_ta_mapping_ta_id AS `agent_ta_mapping_ta_id`,
  a.ta_id AS `ta_id`,
  a.market AS `market`,
  a.sales_person AS `sales_person`,
  a.company_name AS `company_name`,
  a.customer_group AS `customer_group`,
  a.category AS `category`,
  a.galaxy_customer_id AS `galaxy_customer_id`,
  a.plucode AS `plucode`,
  a.rwsreferenceno AS `rwsreferenceno`,
  a.pludescription AS `pludescription`,
  a.park AS `park`,
  a.ParkName AS `parkname`,
  a.sessiontime AS `sessiontime`,
  a.ValidFrom AS `validfrom`,
  CASE WHEN a.agegroup = 'Child' THEN 'CH' WHEN a.agegroup = 'Adult' THEN 'AD' WHEN a.agegroup = 'Senior' THEN 'SN' ELSE a.agegroup END AS `agegroup`,
  a.offer_identifier AS `offer_identifier`,
  a.offer_description AS `offer_description`,
  a.DICT_NAME_category_name AS `dict_name_category_name`,
  a.DICT_NAME_customer_group_name AS `dict_name_customer_group_name`,
  a.DICT_NAME_ta_market_name AS `dict_name_ta_market_name`,
  a.ORDER_SOURCE_CHANNEL AS `order_source_channel`,
  a.transaction_id AS `transaction_id`,
  a.account_book_type AS `account_book_type`,
  a.account_book_id AS `account_book_id`,
  a.filename AS `filename`,
  a.gst_reg_no AS `gst_reg_no`,
  a.fee_net_amount AS `fee_net_amount`,
  a.tax_amount AS `tax_amount`,
  a.offer_qty AS `offer_qty`,
  a.TicketType AS `tickettype`,
  a.VoucherOnly AS `voucheronly`,
  a.NumOfPaxReal AS `numofpaxreal`,
  a.AttractionGroupType AS `attractiongrouptype`,
  a.offer_price AS `offer_price`,
  b.fee_id AS `fee_id`,
  b.commission_fee_amount AS `commission_fee_amount`,
  b.commission_tax_amount AS `commission_tax_amount`,
  b.commission_type AS `commission_type`,
  b.commission_status AS `commission_status`,
  b.commission_status_time AS `commission_status_time`,
  c.commission_name AS `commission_name`
from    parms.silver_job_sit_fct_trans_sub_order_product_di a
inner join
        (
            select  fee_id
                    ,order_no
                    ,commodity_inst_id
                    ,commodity_spec_id
                    ,commission_type
                    ,commission_status
                    ,commission_status_time
                    ,commission_fee_amount
                    ,commission_tax_amount
            from    parms.silver_job_sit_fct_agent_commission_fee_commodity_di
            where   commission_type = 'Tiered'
            and     commission_status = 'Tiered_Refund' ) b
on      a.relation_order_no = b.order_no    
and     a.VisualId = b.commodity_inst_id
and     a.plucode = b.commodity_spec_id
left outer join
        (
        select  a.order_no
                ,a.commodity_inst_id
                ,e.commission_name
        from    parms.bronze_raw_agent_agent_commission_order_commodity a
        inner join
                parms.bronze_raw_agent_agent_commission_order_commodity_catalog b
        on      a.order_no = b.order_no inner join
                parms.bronze_raw_agent_agent_commission_commodity_catalog c
        on      b.commodity_path = c.commodity_path inner join
                parms.bronze_raw_agent_agent_commission_commodity_binding d                
        on      c.commodity_catalog_id = d.commodity_catalog_id inner join
                parms.bronze_raw_agent_agent_commission_template e
        on      d.tpl_id = e.tpl_id group by
                a.order_no
                ,a.commodity_inst_id
                ,e.commission_name
        ) c
on      case when a.trans_type = 'booking'
               then a.order_no
             when a.trans_type in ('refund','revalidation')
               then a.relation_order_no
             end   = c.order_no  
and     a.VisualId = c.commodity_inst_id

where   a.trans_status in ('Confirmed','Complete')
and     a.trans_channel = 'Pams' ;

CREATE OR REPLACE TABLE parms.silver_job_sit_dws_sales_incentive_report_tmp2 USING DELTA AS
select
  a.order_no AS `order_no`,
  a.product_basic_price AS `product_basic_price`,
  a.product_qty AS `product_qty`,
  substr(a.inure_time,1,10) AS `inure_time`,
  a.trans_type AS `trans_type`,
  a.trans_channel AS `trans_channel`,
  a.trans_status AS `trans_status`,
  a.comments AS `comments`,
  a.trans_time AS `trans_time`,
  a.trans_order_customer_ta_id AS `trans_order_customer_ta_id`,
  a.ta_name AS `ta_name`,
  a.main_ta_id AS `main_ta_id`,
  a.country AS `country`,
  a.offer_name AS `offer_name`,
  a.ta_id AS `ta_id`,
  a.market AS `market`,
  a.DICT_NAME_ta_market_name AS `dict_name_ta_market_name`,
  a.ORDER_SOURCE_CHANNEL AS `order_source_channel`,
  a.sales_person AS `sales_person`,
  a.company_name AS `company_name`,
  a.galaxy_customer_id AS `galaxy_customer_id`,
  a.plucode AS `plucode`,
  a.rwsreferenceno AS `rwsreferenceno`,
  a.pludescription AS `pludescription`,
  a.park AS `park`,
  a.ParkName AS `parkname`,
  a.sessiontime AS `sessiontime`,
  a.ValidFrom AS `validfrom`,
  a.agegroup AS `agegroup`,
  a.offer_identifier AS `offer_identifier`,
  a.offer_description AS `offer_description`,
  a.TicketType AS `tickettype`,
  a.VoucherOnly AS `voucheronly`,
  a.NumOfPaxReal AS `numofpaxreal`,
  a.commission_type AS `commission_type`,
  case when a.TicketType in ('Voucher','Others') and a.VoucherOnly = 'No'
                then null
              when coalesce(a.NumOfPaxReal,0) > 0
                then d.calcu_offer_qty
              when a.AttractionGroupType in ('Multiple','Single') and a.NumOfPaxReal is null
                then c.calcu_offer_qty
              else b.calcu_offer_qty
              end AS `calcu_offer_qty`,
  case when a.TicketType in ('Voucher','Others') and a.VoucherOnly = 'No'
                then null
              else a.offer_price
              end AS `calcu_offer_unit_price`,
  a.commission_name AS `commission_name`
from    parms.silver_job_sit_dws_sales_incentive_report_tmp a
left outer join
        parms.silver_job_sit_dws_calculate_offer_qty_price_tmp b
on      a.order_no = b.order_no
and     a.offer_no = b.offer_no left outer join
        parms.silver_job_sit_dws_calculate_offer_qty_price_tmp2 c
on      a.order_no = c.order_no
and     a.offer_no = c.offer_no
and     a.plucode = c.plucode left outer join
        parms.silver_job_sit_dws_calculate_offer_qty_price_tmp3 d
on      a.order_no = d.order_no
and     a.offer_no = d.offer_no
and     a.plucode = d.plucode
and     a.visualid = d.visualid ;

CREATE OR REPLACE TABLE parms.silver_job_sit_dws_sales_incentive_report_tmp3 USING DELTA AS
select
  a.order_no AS `order_no`,
  a.product_basic_price AS `product_basic_price`,
  sum(a.product_qty) AS `sum_product_qty`,
  case when sum(coalesce(a.NumOfPaxReal,0)) > 0
                then a.calcu_offer_qty
              else sum(a.product_qty)
              end AS `ticket_qty`,
  a.inure_time AS `inure_time`,
  a.trans_type AS `trans_type`,
  a.trans_channel AS `trans_channel`,
  a.trans_status AS `trans_status`,
  a.comments AS `comments`,
  a.trans_time AS `trans_time`,
  a.trans_order_customer_ta_id AS `trans_order_customer_ta_id`,
  a.ta_name AS `ta_name`,
  a.main_ta_id AS `main_ta_id`,
  a.country AS `country`,
  a.offer_name AS `offer_name`,
  a.ta_id AS `ta_id`,
  a.market AS `market`,
  a.DICT_NAME_ta_market_name AS `dict_name_ta_market_name`,
  a.ORDER_SOURCE_CHANNEL AS `order_source_channel`,
  a.sales_person AS `sales_person`,
  a.company_name AS `company_name`,
  a.galaxy_customer_id AS `galaxy_customer_id`,
  a.plucode AS `plucode`,
  a.rwsreferenceno AS `rwsreferenceno`,
  a.pludescription AS `pludescription`,
  a.park AS `park`,
  a.ParkName AS `parkname`,
  a.sessiontime AS `sessiontime`,
  a.ValidFrom AS `validfrom`,
  a.agegroup AS `agegroup`,
  a.offer_identifier AS `offer_identifier`,
  a.offer_description AS `offer_description`,
  a.TicketType AS `tickettype`,
  a.VoucherOnly AS `voucheronly`,
  a.commission_type AS `commission_type`,
  a.calcu_offer_qty AS `calcu_offer_qty`,
  a.calcu_offer_unit_price AS `calcu_offer_unit_price`,
  a.commission_name AS `commission_name`
from    parms.silver_job_sit_dws_sales_incentive_report_tmp2 a
group by
        a.order_no
        ,a.product_basic_price
        ,a.inure_time
        ,a.trans_type
        ,a.trans_channel
        ,a.trans_status
        ,a.comments
        ,a.trans_time
        ,a.trans_order_customer_ta_id
        ,a.ta_name
        ,a.main_ta_id
        ,a.country
        ,a.offer_name
        ,a.ta_id
        ,a.market
        ,a.DICT_NAME_ta_market_name
        ,a.ORDER_SOURCE_CHANNEL
        ,a.sales_person
        ,a.company_name
        ,a.galaxy_customer_id
        ,a.plucode
        ,a.rwsreferenceno
        ,a.pludescription
        ,a.park
        ,a.ParkName        
        ,a.sessiontime
        ,a.ValidFrom
        ,a.agegroup
        ,a.offer_identifier
        ,a.offer_description
        ,a.TicketType
        ,a.VoucherOnly
        ,a.commission_type
        ,a.calcu_offer_qty
        ,a.calcu_offer_unit_price
        ,a.commission_name
        ;

CREATE OR REPLACE TABLE parms.silver_job_sit_dws_sales_incentive_report_tmp_ta USING DELTA AS
select
  a.order_no AS `order_no`,
  a.product_basic_price AS `product_basic_price`,
  sum(a.sum_product_qty) AS `sum_product_qty`,
  a.inure_time AS `inure_time`,
  a.trans_type AS `trans_type`,
  a.trans_channel AS `trans_channel`,
  a.trans_status AS `trans_status`,
  a.comments AS `comments`,
  a.trans_time AS `trans_time`,
  a.main_ta_id AS `main_ta_id`,
  a.country AS `country`,
  a.company_name AS `company_name`,
  a.ta_id AS `ta_id`,
  a.offer_name AS `offer_name`,
  a.ORDER_SOURCE_CHANNEL AS `order_source_channel`,
  a.galaxy_customer_id AS `galaxy_customer_id`,
  a.rwsreferenceno AS `rwsreferenceno`,
  concat_ws(',',sort_array(split(concat_ws(',', sort_array(collect_list(a.park))),';'))) AS `park`,
  concat_ws(',',sort_array(split(concat_ws(',', sort_array(collect_list(a.ParkName))),';'))) AS `parkname`,
  a.sessiontime AS `sessiontime`,
  a.ValidFrom AS `validfrom`,
  a.agegroup AS `agegroup`,
  a.offer_identifier AS `offer_identifier`,
  a.commission_type AS `commission_type`,
  a.commission_name AS `commission_name`,
  a.calcu_offer_qty AS `calcu_offer_qty`,
  a.calcu_offer_unit_price AS `calcu_offer_unit_price`
from    parms.silver_job_sit_dws_sales_incentive_report_tmp3 a
where   
        a.TicketType not in ('Voucher','Others','MP MARKER') 
and     a.VoucherOnly = 'No' group by
        a.order_no
        ,a.product_basic_price
        ,a.inure_time
        ,a.trans_type
        ,a.trans_channel
        ,a.trans_status
        ,a.comments
        ,a.trans_time
        ,a.main_ta_id
        ,a.country
        ,a.company_name
        ,a.ta_id
        ,a.offer_name
        ,a.ORDER_SOURCE_CHANNEL
        ,a.galaxy_customer_id
        ,a.rwsreferenceno      
        ,a.sessiontime
        ,a.ValidFrom
        ,a.agegroup
        ,a.offer_identifier
        ,a.commission_type
        ,a.commission_name
        ,a.calcu_offer_qty
        ,a.calcu_offer_unit_price
        
union all

select
  a.order_no AS `order_no`,
  a.product_basic_price AS `product_basic_price`,
  sum(a.sum_product_qty) AS `sum_product_qty`,
  a.inure_time AS `inure_time`,
  a.trans_type AS `trans_type`,
  a.trans_channel AS `trans_channel`,
  a.trans_status AS `trans_status`,
  a.comments AS `comments`,
  a.trans_time AS `trans_time`,
  a.main_ta_id AS `main_ta_id`,
  a.country AS `country`,
  a.company_name AS `company_name`,
  a.ta_id AS `ta_id`,
  a.offer_name AS `offer_name`,
  a.ORDER_SOURCE_CHANNEL AS `order_source_channel`,
  a.galaxy_customer_id AS `galaxy_customer_id`,
  a.rwsreferenceno AS `rwsreferenceno`,
  a.park AS `park`,
  a.ParkName AS `parkname`,
  a.sessiontime AS `sessiontime`,
  a.ValidFrom AS `validfrom`,
  a.agegroup AS `agegroup`,
  a.offer_identifier AS `offer_identifier`,
  a.commission_type AS `commission_type`,
  a.commission_name AS `commission_name`,
  a.calcu_offer_qty AS `calcu_offer_qty`,
  a.calcu_offer_unit_price AS `calcu_offer_unit_price`
from    parms.silver_job_sit_dws_sales_incentive_report_tmp3 a
where   
        a.VoucherOnly = 'Yes' group by
        a.order_no
        ,a.product_basic_price
        ,a.inure_time
        ,a.trans_type
        ,a.trans_channel
        ,a.trans_status
        ,a.comments
        ,a.trans_time
        ,a.main_ta_id
        ,a.country
        ,a.company_name
        ,a.ta_id
        ,a.offer_name
        ,a.ORDER_SOURCE_CHANNEL
        ,a.galaxy_customer_id
        ,a.rwsreferenceno
        ,a.park
        ,a.ParkName        
        ,a.sessiontime
        ,a.ValidFrom
        ,a.agegroup
        ,a.offer_identifier
        ,a.commission_type
        ,a.commission_name
        ,a.calcu_offer_qty
        ,a.calcu_offer_unit_price
        ;

CREATE OR REPLACE TABLE parms.silver_job_sit_dws_attendance_incentive_report_p_tmp USING DELTA AS
select
  a.order_no AS `order_no`,
  a.product_basic_price AS `product_basic_price`,
  substr(a.inure_time,1,10) AS `inure_time`,
  a.trans_type AS `trans_type`,
  a.trans_channel AS `trans_channel`,
  a.trans_status AS `trans_status`,
  a.comments AS `comments`,
  a.trans_time AS `trans_time`,
  a.trans_order_customer_ta_id AS `trans_order_customer_ta_id`,
  a.ta_name AS `ta_name`,
  a.main_ta_id AS `main_ta_id`,
  a.country AS `country`,
  a.offer_name AS `offer_name`,
  a.ta_id AS `ta_id`,
  a.market AS `market`,
  a.sales_person AS `sales_person`,
  a.company_name AS `company_name`,
  a.customer_group AS `customer_group`,
  a.category AS `category`,
  a.galaxy_customer_id AS `galaxy_customer_id`,
  a.plucode AS `plucode`,
  a.rwsreferenceno AS `rwsreferenceno`,
  a.pludescription AS `pludescription`,
  a.park AS `park`,
  a.ParkName AS `parkname`,
  a.sessiontime AS `sessiontime`,
  a.ValidFrom AS `validfrom`,
  a.VisitDate AS `visitdate`,
  CASE WHEN a.agegroup = 'Child' THEN 'CH' WHEN a.agegroup = 'Adult' THEN 'AD' WHEN a.agegroup = 'Senior' THEN 'SN' ELSE a.agegroup END AS `agegroup`,
  a.offer_identifier AS `offer_identifier`,
  a.offer_description AS `offer_description`,
  a.TicketType AS `tickettype`,
  a.VoucherOnly AS `voucheronly`,
  a.DICT_NAME_category_name AS `dict_name_category_name`,
  a.DICT_NAME_customer_group_name AS `dict_name_customer_group_name`,
  a.DICT_NAME_ta_market_name AS `dict_name_ta_market_name`,
  a.ORDER_SOURCE_CHANNEL AS `order_source_channel`,
  a.fee_net_amount AS `fee_net_amount`,
  a.tax_amount AS `tax_amount`,
  a.NumOfPaxReal AS `numofpaxreal`,
  case when a.NumOfPaxReal > 0
                then 'Y'
              else 'N'
              end AS `golden_ticket_flag`,
  b.commission_fee_amount AS `commission_fee_amount`,
  b.commission_tax_amount AS `commission_tax_amount`,
  b.attendance_number AS `attendance_number`,
  case when b.commission_type = 'Attendance'
                then 'Y'
        	  else 'N'
        	  end AS `eligible`,
  b.commission_type AS `commission_type`,
  b.commodity_status AS `commodity_status`,
  concat(substr(b.commodity_status_time,1,10), ' 00:00:00') AS `commodity_status_time`,
  c.commission_name AS `commission_name`
from    parms.silver_job_sit_fct_trans_sub_order_product_di a
inner join
        (
            select  fee_id
                    ,order_no
                    ,commodity_inst_id
                    ,commodity_spec_id
                    ,commission_type
                    ,commodity_status
                    ,commodity_status_time
                    ,commission_fee_amount
                    ,commission_tax_amount
                    ,attendance_number
            from    parms.silver_job_sit_fct_agent_commission_fee_commodity_di
            where   commission_type = 'Attendance'
            and     commission_status = 'Attendance_Complete'
        ) b
on      a.order_no = b.order_no
and     a.VisualId = b.commodity_inst_id
and     a.plucode = b.commodity_spec_id
left outer join
        (
        select  a.order_no
                ,a.commodity_inst_id
                ,e.commission_name
        from    parms.bronze_raw_agent_agent_commission_order_commodity a
        inner join
                parms.bronze_raw_agent_agent_commission_order_commodity_catalog b
        on      a.order_no = b.order_no inner join
                parms.bronze_raw_agent_agent_commission_commodity_catalog c
        on      b.commodity_path = c.commodity_path inner join
                parms.bronze_raw_agent_agent_commission_commodity_binding d                
        on      c.commodity_catalog_id = d.commodity_catalog_id inner join
                parms.bronze_raw_agent_agent_commission_template e
        on      d.tpl_id = e.tpl_id group by
                a.order_no
                ,a.commodity_inst_id
                ,e.commission_name
        ) c
on      case when a.trans_type = 'booking'
               then a.order_no
             when a.trans_type in ('refund','revalidation')
               then a.relation_order_no
             end   = c.order_no  
and     a.VisualId = c.commodity_inst_id		

where   a.trans_status in ('Confirmed','Complete')
and     a.trans_channel = 'Pams' union all
select
  a.order_no AS `order_no`,
  a.product_basic_price AS `product_basic_price`,
  substr(a.inure_time,1,10) AS `inure_time`,
  a.trans_type AS `trans_type`,
  a.trans_channel AS `trans_channel`,
  a.trans_status AS `trans_status`,
  a.comments AS `comments`,
  a.trans_time AS `trans_time`,
  a.trans_order_customer_ta_id AS `trans_order_customer_ta_id`,
  a.ta_name AS `ta_name`,
  a.main_ta_id AS `main_ta_id`,
  a.country AS `country`,
  a.offer_name AS `offer_name`,
  a.ta_id AS `ta_id`,
  a.market AS `market`,
  a.sales_person AS `sales_person`,
  a.company_name AS `company_name`,
  a.customer_group AS `customer_group`,
  a.category AS `category`,
  a.galaxy_customer_id AS `galaxy_customer_id`,
  a.plucode AS `plucode`,
  a.rwsreferenceno AS `rwsreferenceno`,
  a.pludescription AS `pludescription`,
  a.park AS `park`,
  a.ParkName AS `parkname`,
  a.sessiontime AS `sessiontime`,
  a.ValidFrom AS `validfrom`,
  a.VisitDate AS `visitdate`,
  CASE WHEN a.agegroup = 'Child' THEN 'CH' WHEN a.agegroup = 'Adult' THEN 'AD' WHEN a.agegroup = 'Senior' THEN 'SN' ELSE a.agegroup END AS `agegroup`,
  a.offer_identifier AS `offer_identifier`,
  a.offer_description AS `offer_description`,
  a.TicketType AS `tickettype`,
  a.VoucherOnly AS `voucheronly`,
  a.DICT_NAME_category_name AS `dict_name_category_name`,
  a.DICT_NAME_customer_group_name AS `dict_name_customer_group_name`,
  a.DICT_NAME_ta_market_name AS `dict_name_ta_market_name`,
  a.ORDER_SOURCE_CHANNEL AS `order_source_channel`,
  a.fee_net_amount AS `fee_net_amount`,
  a.tax_amount AS `tax_amount`,
  a.NumOfPaxReal AS `numofpaxreal`,
  case when a.NumOfPaxReal > 0
                then 'Y'
              else 'N'
              end AS `golden_ticket_flag`,
  b.commission_fee_amount AS `commission_fee_amount`,
  b.commission_tax_amount AS `commission_tax_amount`,
  b.attendance_number AS `attendance_number`,
  case when b.commission_type = 'Attendance'
                then 'Y'
        	  else 'N'
        	  end AS `eligible`,
  b.commission_type AS `commission_type`,
  b.commodity_status AS `commodity_status`,
  concat(substr(b.commodity_status_time,1,10), ' 00:00:00') AS `commodity_status_time`,
  c.commission_name AS `commission_name`
from    parms.silver_job_sit_fct_trans_sub_order_product_di a
inner join
        (
            select  fee_id
                    ,order_no
                    ,commodity_inst_id
                    ,commodity_spec_id
                    ,commission_type
                    ,commodity_status
                    ,commodity_status_time
                    ,commission_fee_amount
                    ,commission_tax_amount
                    ,attendance_number
            from    parms.silver_job_sit_fct_agent_commission_fee_commodity_di
            where   commission_type = 'Attendance'
            and     commission_status = 'Attendance_Refund'
        ) b
on      a.relation_order_no = b.order_no
and     a.VisualId = b.commodity_inst_id
and     a.plucode = b.commodity_spec_id
left outer join
        (
        select  a.order_no
                ,a.commodity_inst_id
                ,e.commission_name
        from    parms.bronze_raw_agent_agent_commission_order_commodity a
        inner join
                parms.bronze_raw_agent_agent_commission_order_commodity_catalog b
        on      a.order_no = b.order_no inner join
                parms.bronze_raw_agent_agent_commission_commodity_catalog c
        on      b.commodity_path = c.commodity_path inner join
                parms.bronze_raw_agent_agent_commission_commodity_binding d                
        on      c.commodity_catalog_id = d.commodity_catalog_id inner join
                parms.bronze_raw_agent_agent_commission_template e
        on      d.tpl_id = e.tpl_id group by
                a.order_no
                ,a.commodity_inst_id
                ,e.commission_name
        ) c
on      case when a.trans_type = 'booking'
               then a.order_no
             when a.trans_type in ('refund','revalidation')
               then a.relation_order_no
             end   = c.order_no  
and     a.VisualId = c.commodity_inst_id			

where   a.trans_status in ('Confirmed','Complete')
and     a.trans_channel = 'Pams' ;

CREATE OR REPLACE TABLE parms.silver_job_sit_dws_attendance_incentive_report_p_tmp2 USING DELTA AS
select
  a.order_no AS `order_no`,
  a.product_basic_price AS `product_basic_price`,
  substr(a.inure_time,1,10) AS `inure_time`,
  a.trans_type AS `trans_type`,
  a.trans_channel AS `trans_channel`,
  a.trans_status AS `trans_status`,
  a.comments AS `comments`,
  a.trans_time AS `trans_time`,
  a.trans_order_customer_ta_id AS `trans_order_customer_ta_id`,
  a.ta_name AS `ta_name`,
  a.main_ta_id AS `main_ta_id`,
  a.country AS `country`,
  a.offer_name AS `offer_name`,
  a.ta_id AS `ta_id`,
  a.market AS `market`,
  a.sales_person AS `sales_person`,
  a.company_name AS `company_name`,
  a.customer_group AS `customer_group`,
  a.category AS `category`,
  a.galaxy_customer_id AS `galaxy_customer_id`,
  a.plucode AS `plucode`,
  a.rwsreferenceno AS `rwsreferenceno`,
  a.pludescription AS `pludescription`,
  a.park AS `park`,
  a.ParkName AS `parkname`,
  a.sessiontime AS `sessiontime`,
  a.ValidFrom AS `validfrom`,
  a.agegroup AS `agegroup`,
  a.VisitDate AS `visitdate`,
  a.offer_identifier AS `offer_identifier`,
  a.offer_description AS `offer_description`,
  a.TicketType AS `tickettype`,
  a.VoucherOnly AS `voucheronly`,
  a.DICT_NAME_category_name AS `dict_name_category_name`,
  a.DICT_NAME_customer_group_name AS `dict_name_customer_group_name`,
  a.DICT_NAME_ta_market_name AS `dict_name_ta_market_name`,
  a.ORDER_SOURCE_CHANNEL AS `order_source_channel`,
  a.Golden_ticket_Flag AS `golden_ticket_flag`,
  a.commodity_status_time AS `commodity_status_time`,
  sum(a.fee_net_amount) AS `sum_fee_net_amount`,
  sum(a.tax_amount) AS `sum_tax_amount`,
  sum(a.commission_fee_amount) AS `sum_commission_fee_amount`,
  sum(a.commission_tax_amount) AS `sum_commission_tax_amount`,
  case when sum(coalesce(a.NumOfPaxReal,0)) > 0 and sum(a.attendance_number) > 0
                then sum(coalesce(a.NumOfPaxReal,0))
              else sum(a.attendance_number)
              end AS `sum_attendance_number`,
  a.eligible AS `eligible`,
  a.commission_type AS `commission_type`,
  a.commission_name AS `commission_name`
from    parms.silver_job_sit_dws_attendance_incentive_report_p_tmp a
group by
        a.order_no
        ,a.product_basic_price
        ,inure_time
        ,a.trans_type
        ,a.trans_channel
        ,a.trans_status
        ,a.comments
        ,a.trans_time
        ,a.trans_order_customer_ta_id
        ,a.ta_name
        ,a.main_ta_id
        ,a.country
        ,a.offer_name
        ,a.ta_id
        ,a.market
        ,a.sales_person
        ,a.company_name
        ,a.customer_group
        ,a.category
        ,a.galaxy_customer_id
        ,a.plucode
        ,a.rwsreferenceno
        ,a.pludescription
        ,a.park
        ,a.ParkName        
        ,a.sessiontime
        ,a.ValidFrom
        ,a.agegroup
        ,a.VisitDate
        ,a.offer_identifier
        ,a.offer_description
        ,a.TicketType
        ,a.VoucherOnly
        ,a.DICT_NAME_category_name
        ,a.DICT_NAME_customer_group_name
        ,a.DICT_NAME_ta_market_name 
        ,a.ORDER_SOURCE_CHANNEL
        ,a.Golden_ticket_Flag 
        ,a.commodity_status_time           
        ,a.eligible
        ,a.commission_type
        ,a.commission_name
        ;

CREATE OR REPLACE TABLE parms.silver_job_sit_dws_attendance_incentive_report_p_tmp_ta USING DELTA AS
select
  a.order_no AS `order_no`,
  a.inure_time AS `inure_time`,
  a.trans_type AS `trans_type`,
  a.trans_channel AS `trans_channel`,
  a.trans_status AS `trans_status`,
  a.comments AS `comments`,
  a.trans_time AS `trans_time`,
  a.main_ta_id AS `main_ta_id`,
  a.country AS `country`,
  a.company_name AS `company_name`,
  a.ta_id AS `ta_id`,
  a.offer_name AS `offer_name`,
  a.rwsreferenceno AS `rwsreferenceno`,
  concat_ws(',',sort_array(split(concat_ws(',', sort_array(collect_list(a.park))),';'))) AS `park`,
  concat_ws(',',sort_array(split(concat_ws(',', sort_array(collect_list(a.ParkName))),';'))) AS `parkname`,
  a.sessiontime AS `sessiontime`,
  a.ValidFrom AS `validfrom`,
  a.agegroup AS `agegroup`,
  a.VisitDate AS `visitdate`,
  a.offer_identifier AS `offer_identifier`,
  a.ORDER_SOURCE_CHANNEL AS `order_source_channel`,
  a.commodity_status_time AS `commodity_status_time`,
  case when a.Golden_ticket_Flag = 'Y'
                then 
                     sum(a.sum_attendance_number)/count(1)
              else sum(a.sum_attendance_number) 
              end AS `sum_attendance_number`,
  a.eligible AS `eligible`,
  a.commission_type AS `commission_type`,
  a.commission_name AS `commission_name`
from    parms.silver_job_sit_dws_attendance_incentive_report_p_tmp2 a
where   
        a.TicketType not in ('Voucher','Others','MP MARKER') 
and     a.VoucherOnly = 'No' group by
        a.order_no
        ,a.inure_time
        ,a.trans_type
        ,a.trans_channel
        ,a.trans_status
        ,a.comments
        ,a.trans_time
        ,a.main_ta_id
        ,a.country
        ,a.company_name
        ,a.ta_id
        ,a.offer_name
        ,a.rwsreferenceno     
        ,a.sessiontime
        ,a.ValidFrom
        ,a.agegroup
        ,a.VisitDate
        ,a.offer_identifier
        ,a.ORDER_SOURCE_CHANNEL   
        ,a.Golden_ticket_Flag     
        ,a.commodity_status_time     
        ,a.eligible
        ,a.commission_type
        ,a.commission_name
        
union all

select
  a.order_no AS `order_no`,
  a.inure_time AS `inure_time`,
  a.trans_type AS `trans_type`,
  a.trans_channel AS `trans_channel`,
  a.trans_status AS `trans_status`,
  a.comments AS `comments`,
  a.trans_time AS `trans_time`,
  a.main_ta_id AS `main_ta_id`,
  a.country AS `country`,
  a.company_name AS `company_name`,
  a.ta_id AS `ta_id`,
  a.offer_name AS `offer_name`,
  a.rwsreferenceno AS `rwsreferenceno`,
  a.park AS `park`,
  a.ParkName AS `parkname`,
  a.sessiontime AS `sessiontime`,
  a.ValidFrom AS `validfrom`,
  a.agegroup AS `agegroup`,
  a.VisitDate AS `visitdate`,
  a.offer_identifier AS `offer_identifier`,
  a.ORDER_SOURCE_CHANNEL AS `order_source_channel`,
  a.commodity_status_time AS `commodity_status_time`,
  case when a.Golden_ticket_Flag = 'Y'
                then 
                     sum(a.sum_attendance_number)/count(1)
              else sum(a.sum_attendance_number) 
              end AS `sum_attendance_number`,
  a.eligible AS `eligible`,
  a.commission_type AS `commission_type`,
  a.commission_name AS `commission_name`
from    parms.silver_job_sit_dws_attendance_incentive_report_p_tmp2 a
where   
        a.VoucherOnly = 'Yes' group by
        a.order_no
        ,a.inure_time
        ,a.trans_type
        ,a.trans_channel
        ,a.trans_status
        ,a.comments
        ,a.trans_time
        ,a.main_ta_id
        ,a.country
        ,a.company_name
        ,a.ta_id
        ,a.offer_name
        ,a.rwsreferenceno
        ,a.park
        ,a.ParkName        
        ,a.sessiontime
        ,a.ValidFrom
        ,a.agegroup
        ,a.VisitDate
        ,a.offer_identifier
        ,a.ORDER_SOURCE_CHANNEL   
        ,a.Golden_ticket_Flag     
        ,a.commodity_status_time     
        ,a.eligible
        ,a.commission_type
        ,a.commission_name
        ;
