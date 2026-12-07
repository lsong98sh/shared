-- ---------------------------------------------------------------------------
-- key      : S009
-- job      : pams_generate_ticket_fct_tables_1.1.2
-- layer    : silver
-- variant  : new
-- target(s): parms.silver_job_sit_fct_trans_sub_order_product_tmp2, parms.silver_job_sit_fct_trans_sub_order_product_di, parms.silver_job_sit_fct_agent_commission_fee_commodity_di, parms.silver_job_sit_fct_trans_order_offer_di, parms.silver_job_sit_fct_trans_sub_order_product_fee_di, parms.silver_job_sit_dws_boca_fee_tmp, parms.silver_job_sit_dws_boca_fee_tmp2, parms.silver_job_sit_dws_calculate_offer_qty_price_tmp, parms.silver_job_sit_dws_calculate_offer_qty_price_tmp2, parms.silver_job_sit_dws_calculate_offer_qty_price_tmp3
-- baseline : dataworks-new/_parse/code/pams_generate_ticket_fct_tables_1.1.2.txt
-- ds       : removed  (原 ds='100031' 分区过滤已全部剥离)
-- rewrites : {'dropped_ddl': 10, 'pipes': 0, 'decode': 0, 'decode_left': 0, 'wm_concat': 0, 'decimal': 1, 'hints': 0, 'nvl': 0, 'datefunc': 0, 'trunc': 0, 'star': 1}
-- ---------------------------------------------------------------------------
-- 列名对齐 : silver_job_sit_fct_trans_sub_order_product_tmp2: 3 列 1:1; silver_job_sit_fct_trans_sub_order_product_di: 111 列 1:1; silver_job_sit_fct_agent_commission_fee_commodity_di: 18 列 1:1; silver_job_sit_fct_trans_order_offer_di: 7 列 1:1; silver_job_sit_fct_trans_sub_order_product_fee_di: 6 列 1:1; silver_job_sit_dws_boca_fee_tmp: 47 列 1:1
CREATE OR REPLACE TABLE parms.silver_job_sit_fct_trans_sub_order_product_tmp2 USING DELTA AS
select
  a.order_no AS `order_no`,
  a.vidrefundgroup AS `vidrefundgroup`,
  sum(cast(a.product_basic_price as decimal(38,10)) * 10 / 10) AS `offer_price`
from parms.silver_job_sit_fct_trans_sub_order_product_tmp a

group by a.order_no
       , a.vidrefundgroup
       ;

CREATE OR REPLACE TABLE parms.silver_job_sit_fct_trans_sub_order_product_di USING DELTA AS
select
  a.`sub_order_prod_id` AS `sub_order_prod_id`,
  a.`offer_id` AS `offer_id`,
  a.`order_no` AS `order_no`,
  a.`offer_no` AS `offer_no`,
  a.`product_basic_price` AS `product_basic_price`,
  a.`origin_price` AS `origin_price`,
  a.`inure_time` AS `inure_time`,
  a.`product_type` AS `product_type`,
  a.`product_qty` AS `product_qty`,
  a.`tax_rate` AS `tax_rate`,
  a.`fee_net_amount` AS `fee_net_amount`,
  a.`tax_amount` AS `tax_amount`,
  a.`trans_type` AS `trans_type`,
  a.`trans_channel` AS `trans_channel`,
  a.`trans_status` AS `trans_status`,
  a.`trans_time` AS `trans_time`,
  a.`trans_fee` AS `trans_fee`,
  a.`trans_net_fee` AS `trans_net_fee`,
  a.`payment_mode` AS `payment_mode`,
  a.`payment_time` AS `payment_time`,
  a.`create_by` AS `create_by`,
  a.`approve_by` AS `approve_by`,
  a.`relation_order_no` AS `relation_order_no`,
  a.`external_order_no` AS `external_order_no`,
  a.`comments` AS `comments`,
  a.`trans_order_customer_ta_id` AS `trans_order_customer_ta_id`,
  a.`ta_name` AS `ta_name`,
  a.`main_ta_id` AS `main_ta_id`,
  a.`main_ta_name` AS `main_ta_name`,
  a.`country_code` AS `country_code`,
  a.`offer_name` AS `offer_name`,
  a.`offer_qty` AS `offer_qty`,
  a.`offer_basic_price` AS `offer_basic_price`,
  a.`peoplesoft_ar_account_id` AS `peoplesoft_ar_account_id`,
  a.`peoplesoft_ewallet_id` AS `peoplesoft_ewallet_id`,
  a.`agent_ta_mapping_ta_id` AS `agent_ta_mapping_ta_id`,
  a.`ta_id` AS `ta_id`,
  a.`market` AS `market`,
  a.`sales_person` AS `sales_person`,
  a.`company_name` AS `company_name`,
  a.`customer_group` AS `customer_group`,
  a.`category` AS `category`,
  a.`galaxy_customer_id` AS `galaxy_customer_id`,
  a.`gst_reg_no` AS `gst_reg_no`,
  a.`plucode` AS `plucode`,
  a.`rwsreferenceno` AS `rwsreferenceno`,
  a.`pludescription` AS `pludescription`,
  a.`park` AS `park`,
  a.`sessiontime` AS `sessiontime`,
  a.`agegroup` AS `agegroup`,
  a.`visualid` AS `visualid`,
  a.`visitdate` AS `visitdate`,
  a.`admission` AS `admission`,
  a.`tickettype` AS `tickettype`,
  a.`packagespec` AS `packagespec`,
  a.`parkname` AS `parkname`,
  a.`numofpax` AS `numofpax`,
  a.`numofpaxreal` AS `numofpaxreal`,
  a.`quantity` AS `quantity`,
  a.`vidrefundgroup` AS `vidrefundgroup`,
  a.`benefit_voucher_amount` AS `benefit_voucher_amount`,
  a.`benefit_voucher_tax` AS `benefit_voucher_tax`,
  a.`validfrom` AS `validfrom`,
  a.`validto` AS `validto`,
  a.`offer_identifier` AS `offer_identifier`,
  a.`offer_description` AS `offer_description`,
  a.`transaction_id` AS `transaction_id`,
  a.`account_book_type` AS `account_book_type`,
  a.`account_book_id` AS `account_book_id`,
  a.`ta_reference_no` AS `ta_reference_no`,
  a.`tran_type` AS `tran_type`,
  a.`filename` AS `filename`,
  a.`invoice_no` AS `invoice_no`,
  a.`fee_id` AS `fee_id`,
  a.`agent_commission_fee_commission_type` AS `agent_commission_fee_commission_type`,
  a.`commission_status_time` AS `commission_status_time`,
  a.`dict_name_category_name` AS `dict_name_category_name`,
  a.`dict_name_customer_group_name` AS `dict_name_customer_group_name`,
  a.`dict_name_ta_market_name` AS `dict_name_ta_market_name`,
  a.`content_value` AS `content_value`,
  a.`delivery_mode` AS `delivery_mode`,
  a.`reference_no` AS `reference_no`,
  a.`country` AS `country`,
  a.`coba_plu` AS `coba_plu`,
  a.`delivery_unit_amount` AS `delivery_unit_amount`,
  a.`delivery_count` AS `delivery_count`,
  a.`delivery_total_amount` AS `delivery_total_amount`,
  a.`create_by_role_name_list` AS `create_by_role_name_list`,
  a.`approve_by_role_name_list` AS `approve_by_role_name_list`,
  a.`order_source_channel` AS `order_source_channel`,
  a.`partnersinvoiceno` AS `partnersinvoiceno`,
  a.`redressbcinpcc` AS `redressbcinpcc`,
  a.`mpgs_order_id` AS `mpgs_order_id`,
  a.`topup_mpgs_order_id` AS `topup_mpgs_order_id`,
  a.`payment_reference_id` AS `payment_reference_id`,
  a.`item` AS `item`,
  a.`item_name` AS `item_name`,
  a.`attractiongrouptype` AS `attractiongrouptype`,
  a.`voucheronly` AS `voucheronly`,
  a.`bundlename` AS `bundlename`,
  a.`fixed_com_flag` AS `fixed_com_flag`,
  a.`commission_flag` AS `commission_flag`,
  a.`product_no` AS `product_no`,
  a.`has_psft` AS `has_psft`,
  a.`has_sap` AS `has_sap`,
  a.`fin_system_rule` AS `fin_system_rule`,
  a.`sap_ar_account_id` AS `sap_ar_account_id`,
  a.`sap_ewallet_id` AS `sap_ewallet_id`,
  a.`sap_commission_invoice_no` AS `sap_commission_invoice_no`,
  a.`sap_fliptopup_invoice_no` AS `sap_fliptopup_invoice_no`,
  case
           when a.attractiongrouptype = 'Fixed' 
               then a.offer_basic_price
           when a.attractiongrouptype in ('Multiple', 'Single') 
               and (a.NumOfPaxReal is null or a.NumOfPaxReal = '0')
               and a.tickettype <> 'Voucher'
               then b.offer_price
           when a.attractiongrouptype in ('Multiple', 'Single') 
               and (a.NumOfPaxReal is null or a.NumOfPaxReal = '0')
               and a.tickettype = 'Voucher'
               then a.product_basic_price
           when a.NumOfPaxReal is not null and a.NumOfPaxReal > 0 
               then a.product_basic_price
           else a.product_basic_price
    end AS `offer_price`
from parms.silver_job_sit_fct_trans_sub_order_product_tmp a
         left join
     parms.silver_job_sit_fct_trans_sub_order_product_tmp2 b
     on a.order_no = b.order_no
         and a.vidrefundgroup = b.vidrefundgroup ;

CREATE OR REPLACE TABLE parms.silver_job_sit_fct_agent_commission_fee_commodity_di USING DELTA AS
select
  a.fee_id AS `fee_id`,
  a.order_no AS `order_no`,
  a.commodity_inst_id AS `commodity_inst_id`,
  a.commodity_spec_id AS `commodity_spec_id`,
  a.commission_fee_amount AS `commission_fee_amount`,
  a.commission_gst_amount AS `commission_tax_amount`,
  case
           when c.commodity_status = 'Isuse'
               then c.attendance_number
           else 0
    end AS `attendance_number`,
  b.status AS `status`,
  b.commission_type AS `commission_type`,
  b.commission_status AS `commission_status`,
  b.commission_status_time AS `commission_status_time`,
  c.commodity_status AS `commodity_status`,
  c.commodity_status_time AS `commodity_status_time`,
  d.attr_value AS `fixedgstspeedtypekey`,
  e.attr_value AS `fixedspeedtypekey`,
  get_json_object(coa.v, '$.glAccount') AS `sap_gl_account`,
  get_json_object(coa.v, '$.profitCenter') AS `sap_profit_center`,
  get_json_object(coa.v, '$.costCenter') AS `sap_cost_center`
from parms.bronze_raw_agent_agent_commission_fee_commodity a
         inner join
     parms.silver_job_sit_dtp_pams_agent_agent_commission_fee b

     on a.fee_id = b.fee_id inner join
     parms.bronze_raw_agent_agent_commission_order_commodity c
     on a.order_no = c.order_no
         and a.commodity_inst_id = c.commodity_inst_id left outer join
     (select order_commodity_id
           , attr_value
      from parms.bronze_raw_agent_agent_commission_order_commodity_attribute
      where attr_name = 'FixedGstSpeedTypeKey' ) d
     on c.order_commodity_id = d.order_commodity_id
         left outer join
     (select order_commodity_id
           , attr_value
      from parms.bronze_raw_agent_agent_commission_order_commodity_attribute
      where attr_name = 'FixedSpeedTypeKey' ) e
     on c.order_commodity_id = e.order_commodity_id
         left outer join 
     (select order_commodity_id
           , max(nullif(attr_value, '')) as v
      from parms.bronze_raw_agent_agent_commission_order_commodity_attribute
      where attr_name = 'FixedSAPCoaValues' group by order_commodity_id) coa
     on c.order_commodity_id = coa.order_commodity_id
         left outer join
     (select distinct order_no
                    , ta_id
                    , ta_name
                    , main_ta_id
                    , main_ta_name
                    , country_code
      from bme.bronze_raw_transaction_trans_order_customer
      where sub_order_product_id = 0 ) f
     on a.order_no = f.order_no
         left outer join
     parms.bronze_raw_agent_agent_ta_company_info g
     on f.main_ta_id = g.ta_id ;

CREATE OR REPLACE TABLE parms.silver_job_sit_fct_trans_order_offer_di USING DELTA AS
select
  a.order_no AS `order_no`,
  a.offer_id AS `offer_id`,
  a.offer_no AS `offer_no`,
  a.offer_qty AS `offer_qty`,
  a.offer_basic_price AS `offer_basic_price`,
  b.spec_value AS `attractiongrouptype`,
  c.spec_value AS `numofpax`
from bme.bronze_raw_transaction_trans_order_offer a
         left outer join
     (select order_no
           , offer_id
           , spec_name
           , spec_value
      from bme.bronze_raw_transaction_trans_order_offer_spec
      where spec_name = 'AttractionGroupType' ) b
     on a.order_no = b.order_no
         and a.offer_id = b.offer_id
         left outer join
     (select order_no
           , offer_id
           , spec_name
           , spec_value
      from bme.bronze_raw_transaction_trans_order_offer_spec
      where spec_name = 'NumOfPax' ) c
     on a.order_no = c.order_no
         and a.offer_id = c.offer_id

;

CREATE OR REPLACE TABLE parms.silver_job_sit_fct_trans_sub_order_product_fee_di USING DELTA AS
select
  order_no AS `order_no`,
  sub_order_prod_id AS `sub_order_prod_id`,
  offer_id AS `offer_id`,
  tax_rate AS `tax_rate`,
  fee_net_amount AS `fee_net_amount`,
  tax_amount AS `tax_amount`
from bme.bronze_raw_transaction_trans_sub_order_product_fee
;

CREATE OR REPLACE TABLE parms.silver_job_sit_dws_boca_fee_tmp USING DELTA AS
select
  distinct a.order_no AS `order_no`,
  a.offer_id AS `offer_id`,
  a.offer_no AS `offer_no`,
  a.delivery_mode AS `delivery_mode`,
  a.reference_no AS `reference_no`,
  a.country AS `country`,
  a.coba_plu AS `coba_plu`,
  a.delivery_unit_amount AS `delivery_unit_amount`,
  a.delivery_count AS `delivery_count`,
  a.delivery_total_amount AS `delivery_total_amount`,
  a.ORDER_SOURCE_CHANNEL AS `order_source_channel`,
  a.partnersInvoiceNo AS `partnersinvoiceno`,
  a.trans_time AS `trans_time`,
  a.trans_channel AS `trans_channel`,
  a.offer_name AS `offer_name`,
  a.category AS `category`,
  a.DICT_NAME_category_name AS `dict_name_category_name`,
  a.customer_group AS `customer_group`,
  a.dict_name_customer_group_name AS `dict_name_customer_group_name`,
  a.company_name AS `company_name`,
  a.account_book_type AS `account_book_type`,
  a.agent_ta_mapping_ta_id AS `agent_ta_mapping_ta_id`,
  a.galaxy_customer_id AS `galaxy_customer_id`,
  a.ta_id AS `ta_id`,
  a.ta_name AS `ta_name`,
  a.comments AS `comments`,
  a.rwsreferenceno AS `rwsreferenceno`,
  a.trans_order_customer_ta_id AS `trans_order_customer_ta_id`,
  case
                    when a.gst_reg_no is null or a.gst_reg_no = ''
                        then 'N'
                    else 'Y'
    end AS `gst_indicator`,
  case
                    when a.category in ('10', '30', '20')
                        then 'Y'
                    else 'N'
    end AS `commissionable_ta`,
  a.trans_type AS `trans_type`,
  a.trans_status AS `trans_status`,
  a.fee_id AS `fee_id`,
  a.payment_mode AS `payment_mode`,
  a.payment_time AS `payment_time`,
  a.account_book_id AS `account_book_id`,
  a.peoplesoft_ar_account_id AS `peoplesoft_ar_account_id`,
  a.peoplesoft_ewallet_id AS `peoplesoft_ewallet_id`,
  a.sales_person AS `sales_person`,
  a.market AS `market`,
  a.DICT_NAME_ta_market_name AS `dict_name_ta_market_name`,
  c.card_type AS `card_type`,
  a.payment_reference_id AS `payment_reference_id`,
  a.main_ta_id AS `main_ta_id`,
  a.fixed_com_flag AS `fixed_com_flag`,
  a.commission_flag AS `commission_flag`,
  case
                    when b.plu_desc is null
                        then b_vgs.plu_desc
                    else b.plu_desc
    end AS `plu_desc`
from parms.silver_job_sit_fct_trans_sub_order_product_di a
         left outer join
     bme.bronze_raw_product_prod_galaxy_plu_basic b
     on a.coba_plu = b.plu_code left outer join bme.bronze_raw_product_ticket_product_detail b_vgs
     on a.coba_plu = b_vgs.plu_code
         left outer join
     (select distinct a.external_order_no
                    , c.card_type
      from bme.bronze_raw_payment_payment_order a
               inner join
           bme.bronze_raw_payment_payment_sub_order b
           on a.id = b.payment_order_id inner join
           bme.bronze_raw_payment_payment_gateway_config c
           on b.payment_gateway_id = c.id ) c
     on a.order_no = c.external_order_no

where a.delivery_mode = 'BOCA' ;

CREATE OR REPLACE TABLE parms.silver_job_sit_dws_boca_fee_tmp2 USING DELTA AS
select
  a.order_no AS `order_no`,
  a.offer_id AS `offer_id`,
  sum(delivery_count) AS `sum_order_delivery_count`,
  sum(delivery_total_amount) AS `sum_order_delivery_total_amount`
from parms.silver_job_sit_dws_boca_fee_tmp a
group by a.order_no
       , a.offer_id
       ;

CREATE OR REPLACE TABLE parms.silver_job_sit_dws_calculate_offer_qty_price_tmp USING DELTA AS
select
  t.order_no AS `order_no`,
  t.offer_no AS `offer_no`,
  sum(t.calcu_offer_qty) AS `calcu_offer_qty`,
  t.offer_basic_price AS `calcu_offer_unit_price`
from (select a.order_no,
             a.offer_no,
             a.calcu_offer_qty,
             b.offer_basic_price
      from (select a.order_no,
                   a.offer_no,
                   sum(a.offer_qty) as calcu_offer_qty
            from parms.silver_job_sit_fct_trans_order_offer_di a
            where AttractionGroupType = 'Fixed'
              and NumOfPax is null group by a.order_no,
                     a.offer_no) a
               inner join (select distinct a.order_no,
                                           a.offer_no,
                                           a.offer_basic_price
                           from parms.silver_job_sit_fct_trans_order_offer_di a
                           where AttractionGroupType = 'Fixed'
                             and NumOfPax is null ) b on a.order_no = b.order_no
          and a.offer_no = b.offer_no) t
group by t.order_no,
         t.offer_no,
         t.offer_basic_price;

CREATE OR REPLACE TABLE parms.silver_job_sit_dws_calculate_offer_qty_price_tmp2 USING DELTA AS
select
  a.order_no AS `order_no`,
  a.offer_no AS `offer_no`,
  a.plucode AS `plucode`,
  a.offer_price AS `offer_price`,
  a.validfrom AS `validfrom`,
  sum(a.product_qty) / a.Quantity AS `calcu_offer_qty`,
  sum(a.fee_net_amount) AS `calcu_offer_unit_price`
from (select a.order_no
           , a.offer_no
           , a.offer_id
           , a.plucode
           , a.product_qty
           , a.Quantity
           , a.fee_net_amount
           , a.offer_price
           , a.validfrom
           
      from parms.silver_job_sit_fct_trans_sub_order_product_di a
      where a.AttractionGroupType in ('Multiple', 'Single')
        and a.NumOfPax is null
        and (a.VoucherOnly = 'Yes' or (a.tickettype not in ('Voucher', 'Others') and a.VoucherOnly = 'No'))
        and (a.fee_net_amount <> 0 or (a.fee_net_amount = 0 and a.tickettype = 'MPM')) ) a
group by a.order_no
       , a.offer_no
       , a.plucode
       , a.Quantity
       , a.offer_price
       , a.validfrom
       ;

CREATE OR REPLACE TABLE parms.silver_job_sit_dws_calculate_offer_qty_price_tmp3 USING DELTA AS
select
  a.order_no AS `order_no`,
  a.offer_no AS `offer_no`,
  a.plucode AS `plucode`,
  a.visualid AS `visualid`,
  cast(a.numOfPax as bigint) AS `calcu_offer_qty`,
  a.product_basic_price AS `calcu_offer_unit_price`
from (select distinct a.order_no
                    , a.offer_no
                    , a.offer_id
                    , a.plucode
                    , a.visualid
                    , a.product_basic_price
                    , a.numOfPax
                    
      from parms.silver_job_sit_fct_trans_sub_order_product_di a
      where a.numOfPax is not null
        and a.fee_net_amount <> 0 ) a
group by a.order_no
       , a.offer_no
       , a.plucode
       , a.visualid
       , a.numOfPax
       , a.product_basic_price
       ;
