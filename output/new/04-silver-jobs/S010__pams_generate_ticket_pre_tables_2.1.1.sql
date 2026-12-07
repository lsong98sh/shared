-- ---------------------------------------------------------------------------
-- key      : S010
-- job      : pams_generate_ticket_pre_tables_2.1.1
-- layer    : silver
-- variant  : new
-- target(s): parms.silver_job_sit_dws_fixed_commission_rws_tmp0, parms.silver_job_sit_dws_fixed_commission_rws_tmp, parms.silver_job_sit_dws_fixed_commission_rws_tmp2, parms.silver_job_sit_dws_fixed_commission_rws_tmp3, parms.silver_job_sit_dws_fixed_commission_rws_tmp3_1, parms.silver_job_sit_dws_fixed_commission_rws_tmp4, parms.silver_job_sit_dws_fixed_commission_rws_tmp5, parms.silver_job_sit_dws_fixed_commission_rws_tmp6
-- baseline : dataworks-new/_parse/code/pams_generate_ticket_pre_tables_2.1.1.txt
-- ds       : removed  (原 ds='100031' 分区过滤已全部剥离)
-- rewrites : {'dropped_ddl': 8, 'pipes': 0, 'decode': 3, 'decode_left': 0, 'wm_concat': 2, 'decimal': 0, 'hints': 0, 'nvl': 5, 'datefunc': 0, 'trunc': 0, 'star': 1}
-- ---------------------------------------------------------------------------
-- 列名对齐 : silver_job_sit_dws_fixed_commission_rws_tmp0: 83 列 1:1; silver_job_sit_dws_fixed_commission_rws_tmp: 84 列 1:1; silver_job_sit_dws_fixed_commission_rws_tmp2: 83 列 1:1; silver_job_sit_dws_fixed_commission_rws_tmp3: 83 列 1:1; silver_job_sit_dws_fixed_commission_rws_tmp3_1: 52 列 1:1; silver_job_sit_dws_fixed_commission_rws_tmp4: 7 列 1:1
CREATE OR REPLACE TABLE parms.silver_job_sit_dws_fixed_commission_rws_tmp0 USING DELTA AS
select
  a.order_no AS `order_no`,
  a.sub_order_prod_id AS `sub_order_prod_id`,
  a.offer_id AS `offer_id`,
  a.offer_no AS `offer_no`,
  a.offer_price AS `offer_price`,
  a.relation_order_no AS `relation_order_no`,
  a.VisualId AS `visualid`,
  a.product_basic_price AS `product_basic_price`,
  a.product_qty AS `product_qty`,
  a.benefit_voucher_amount AS `benefit_voucher_amount`,
  a.benefit_voucher_tax AS `benefit_voucher_tax`,
  substr(a.inure_time, 1, 10) AS `inure_time`,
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
  a.peoplesoft_ewallet_id AS `peoplesoft_ewallet_id`,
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
  a.redressBCInPCC AS `redressbcinpcc`,
  a.pludescription AS `pludescription`,
  case
           when a.PackageSpec is not null
               then 'Y'
           else 'N'
    end AS `package_flag`,
  a.TicketType AS `tickettype`,
  a.park AS `park`,
  a.ParkName AS `parkname`,
  a.sessiontime AS `sessiontime`,
  a.ValidFrom AS `validfrom`,
  CASE WHEN a.agegroup = 'Child' THEN 'CH' WHEN a.agegroup = 'Adult' THEN 'AD' WHEN a.agegroup = 'Senior' THEN 'SN' ELSE a.agegroup END AS `agegroup`,
  a.NumOfPaxReal AS `numofpaxreal`,
  a.offer_identifier AS `offer_identifier`,
  a.offer_description AS `offer_description`,
  a.DICT_NAME_category_name AS `dict_name_category_name`,
  a.DICT_NAME_customer_group_name AS `dict_name_customer_group_name`,
  a.transaction_id AS `transaction_id`,
  a.account_book_type AS `account_book_type`,
  a.account_book_id AS `account_book_id`,
  a.filename AS `filename`,
  a.invoice_no AS `invoice_no`,
  a.gst_reg_no AS `gst_reg_no`,
  a.fee_net_amount AS `fee_net_amount`,
  a.tax_amount AS `tax_amount`,
  a.offer_qty AS `offer_qty`,
  a.content_value AS `content_value`,
  a.ORDER_SOURCE_CHANNEL AS `order_source_channel`,
  a.partnersInvoiceNo AS `partnersinvoiceno`,
  a.AttractionGroupType AS `attractiongrouptype`,
  a.VoucherOnly AS `voucheronly`,
  a.BundleName AS `bundlename`,
  b.fee_id AS `fee_id`,
  b.commission_fee_amount AS `commission_fee_amount`,
  b.commission_tax_amount AS `commission_tax_amount`,
  b.commission_type AS `commission_type`,
  b.commission_status AS `commission_status`,
  b.commission_status_time AS `commission_status_time`,
  b.FixedGstSpeedTypeKey AS `attr_fixedgstspeedtypekey`,
  b.FixedSpeedTypeKey AS `attr_fixedspeedtypekey`,
  a.has_psft AS `has_psft`,
  a.has_sap AS `has_sap`,
  a.fin_system_rule AS `fin_system_rule`,
  a.sap_ar_account_id AS `sap_ar_account_id`,
  a.sap_ewallet_id AS `sap_ewallet_id`,
  a.sap_commission_invoice_no AS `sap_commission_invoice_no`,
  a.sap_fliptopup_invoice_no AS `sap_fliptopup_invoice_no`,
  case when a.has_sap = 'Y' then b.sap_gl_account end AS `sap_gl_account`,
  case when a.has_sap = 'Y' then b.sap_profit_center end AS `sap_profit_center`,
  case when a.has_sap = 'Y' then b.sap_cost_center end AS `sap_cost_center`
from parms.silver_job_sit_fct_trans_sub_order_product_di a
         inner join
     (select fee_id
           , order_no
           , commodity_inst_id
           , commodity_spec_id
           , commission_type
           , commission_status
           , commission_status_time
           , commission_fee_amount
           , commission_tax_amount
           , FixedGstSpeedTypeKey
           , Fixedspeedtypekey
           
           , sap_gl_account
           , sap_profit_center
           , sap_cost_center
      from parms.silver_job_sit_fct_agent_commission_fee_commodity_di
      where commission_type = 'Fixed'
        and commission_status = 'Fixed_Complete' ) b
     on a.order_no = b.order_no
         and a.VisualId = b.commodity_inst_id
         and a.plucode = b.commodity_spec_id
where a.trans_type = 'booking'
  and a.trans_status in ('Confirmed', 'Complete')
  and a.trans_channel = 'Pams'
  and a.Fixed_com_flag = 'Y' union all
select
  a.order_no AS `order_no`,
  a.sub_order_prod_id AS `sub_order_prod_id`,
  a.offer_id AS `offer_id`,
  a.offer_no AS `offer_no`,
  a.offer_price AS `offer_price`,
  a.relation_order_no AS `relation_order_no`,
  a.VisualId AS `visualid`,
  a.product_basic_price AS `product_basic_price`,
  a.product_qty AS `product_qty`,
  a.benefit_voucher_amount AS `benefit_voucher_amount`,
  a.benefit_voucher_tax AS `benefit_voucher_tax`,
  substr(a.inure_time, 1, 10) AS `inure_time`,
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
  a.peoplesoft_ewallet_id AS `peoplesoft_ewallet_id`,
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
  a.redressBCInPCC AS `redressbcinpcc`,
  a.pludescription AS `pludescription`,
  case
           when a.PackageSpec is not null
               then 'Y'
           else 'N'
    end AS `package_flag`,
  a.TicketType AS `tickettype`,
  a.park AS `park`,
  a.ParkName AS `parkname`,
  a.sessiontime AS `sessiontime`,
  a.ValidFrom AS `validfrom`,
  CASE WHEN a.agegroup = 'Child' THEN 'CH' WHEN a.agegroup = 'Adult' THEN 'AD' WHEN a.agegroup = 'Senior' THEN 'SN' ELSE a.agegroup END AS `agegroup`,
  a.NumOfPaxReal AS `numofpaxreal`,
  a.offer_identifier AS `offer_identifier`,
  a.offer_description AS `offer_description`,
  a.DICT_NAME_category_name AS `dict_name_category_name`,
  a.DICT_NAME_customer_group_name AS `dict_name_customer_group_name`,
  a.transaction_id AS `transaction_id`,
  a.account_book_type AS `account_book_type`,
  a.account_book_id AS `account_book_id`,
  a.filename AS `filename`,
  a.invoice_no AS `invoice_no`,
  a.gst_reg_no AS `gst_reg_no`,
  a.fee_net_amount AS `fee_net_amount`,
  a.tax_amount AS `tax_amount`,
  a.offer_qty AS `offer_qty`,
  a.content_value AS `content_value`,
  a.ORDER_SOURCE_CHANNEL AS `order_source_channel`,
  a.partnersInvoiceNo AS `partnersinvoiceno`,
  a.AttractionGroupType AS `attractiongrouptype`,
  a.VoucherOnly AS `voucheronly`,
  a.BundleName AS `bundlename`,
  b.fee_id AS `fee_id`,
  b.commission_fee_amount AS `commission_fee_amount`,
  b.commission_tax_amount AS `commission_tax_amount`,
  b.commission_type AS `commission_type`,
  b.commission_status AS `commission_status`,
  b.commission_status_time AS `commission_status_time`,
  b.FixedGstSpeedTypeKey AS `attr_fixedgstspeedtypekey`,
  b.FixedSpeedTypeKey AS `attr_fixedspeedtypekey`,
  a.has_psft AS `has_psft`,
  a.has_sap AS `has_sap`,
  a.fin_system_rule AS `fin_system_rule`,
  a.sap_ar_account_id AS `sap_ar_account_id`,
  a.sap_ewallet_id AS `sap_ewallet_id`,
  a.sap_commission_invoice_no AS `sap_commission_invoice_no`,
  a.sap_fliptopup_invoice_no AS `sap_fliptopup_invoice_no`,
  case when a.has_sap = 'Y' then b.sap_gl_account end AS `sap_gl_account`,
  case when a.has_sap = 'Y' then b.sap_profit_center end AS `sap_profit_center`,
  case when a.has_sap = 'Y' then b.sap_cost_center end AS `sap_cost_center`
from parms.silver_job_sit_fct_trans_sub_order_product_di a
         inner join
     (select fee_id
           , order_no
           , commodity_inst_id
           , commodity_spec_id
           , commission_type
           , commission_status
           , commission_status_time
           , commission_fee_amount
           , commission_tax_amount
           , FixedGstSpeedTypeKey
           , Fixedspeedtypekey
           
           , sap_gl_account
           , sap_profit_center
           , sap_cost_center
      from parms.silver_job_sit_fct_agent_commission_fee_commodity_di
      where commission_type = 'Fixed'
        and commission_status = 'Fixed_Refund' ) b
     on a.relation_order_no = b.order_no
         and a.VisualId = b.commodity_inst_id
         and a.plucode = b.commodity_spec_id

where a.trans_type = 'refund'
  and a.trans_status in ('Confirmed', 'Complete')
  and a.trans_channel = 'Pams'
  and a.Fixed_com_flag = 'Y' ;

CREATE OR REPLACE TABLE parms.silver_job_sit_dws_fixed_commission_rws_tmp USING DELTA AS
SELECT
  a1.order_no AS `order_no`,
  a1.sub_order_prod_id AS `sub_order_prod_id`,
  a1.offer_id AS `offer_id`,
  a1.offer_no AS `offer_no`,
  a1.offer_price AS `offer_price`,
  a1.VisualId AS `visualid`,
  a1.product_basic_price AS `product_basic_price`,
  a1.product_qty AS `product_qty`,
  a1.benefit_voucher_amount AS `benefit_voucher_amount`,
  a1.benefit_voucher_tax AS `benefit_voucher_tax`,
  a1.inure_time AS `inure_time`,
  a1.trans_type AS `trans_type`,
  a1.trans_channel AS `trans_channel`,
  a1.trans_status AS `trans_status`,
  a1.comments AS `comments`,
  a1.trans_time AS `trans_time`,
  a1.trans_fee AS `trans_fee`,
  a1.payment_mode AS `payment_mode`,
  a1.trans_order_customer_ta_id AS `trans_order_customer_ta_id`,
  a1.ta_name AS `ta_name`,
  a1.main_ta_id AS `main_ta_id`,
  a1.country AS `country`,
  a1.offer_name AS `offer_name`,
  a1.peoplesoft_ar_account_id AS `peoplesoft_ar_account_id`,
  a1.peoplesoft_ewallet_id AS `peoplesoft_ewallet_id`,
  a1.agent_ta_mapping_ta_id AS `agent_ta_mapping_ta_id`,
  a1.ta_id AS `ta_id`,
  a1.market AS `market`,
  a1.sales_person AS `sales_person`,
  a1.company_name AS `company_name`,
  a1.customer_group AS `customer_group`,
  a1.category AS `category`,
  a1.galaxy_customer_id AS `galaxy_customer_id`,
  a1.plucode AS `plucode`,
  a1.rwsreferenceno AS `rwsreferenceno`,
  a1.redressBCInPCC AS `redressbcinpcc`,
  a1.pludescription AS `pludescription`,
  a1.Package_Flag AS `package_flag`,
  a1.TicketType AS `tickettype`,
  case
           WHEN a1.TicketType IN ('Voucher', 'Others') AND a1.VoucherOnly = 'No' THEN NULL
           WHEN coalesce(a1.NumOfPaxReal, 0) > 0 THEN g.calcu_offer_qty
           WHEN a1.AttractionGroupType IN ('Multiple', 'Single') AND a1.NumOfPaxReal IS NULL THEN d.calcu_offer_qty
           ELSE a1.calcu_offer_qty
    END AS `calcu_offer_qty`,
  case
           WHEN a1.TicketType IN ('Voucher', 'Others') AND a1.VoucherOnly = 'No' THEN NULL
           ELSE a1.offer_price
    END AS `calcu_offer_unit_price`,
  a1.park AS `park`,
  a1.ParkName AS `parkname`,
  a1.sessiontime AS `sessiontime`,
  a1.ValidFrom AS `validfrom`,
  a1.agegroup AS `agegroup`,
  a1.NumOfPaxReal AS `numofpaxreal`,
  a1.offer_identifier AS `offer_identifier`,
  a1.offer_description AS `offer_description`,
  a1.DICT_NAME_category_name AS `dict_name_category_name`,
  a1.DICT_NAME_customer_group_name AS `dict_name_customer_group_name`,
  a1.ORDER_SOURCE_CHANNEL AS `order_source_channel`,
  a1.partnersInvoiceNo AS `partnersinvoiceno`,
  a1.AttractionGroupType AS `attractiongrouptype`,
  a1.VoucherOnly AS `voucheronly`,
  a1.BundleName AS `bundlename`,
  a1.transaction_id AS `transaction_id`,
  a1.account_book_type AS `account_book_type`,
  a1.account_book_id AS `account_book_id`,
  a1.filename AS `filename`,
  a1.invoice_no AS `invoice_no`,
  a1.gst_reg_no AS `gst_reg_no`,
  a1.fee_net_amount AS `fee_net_amount`,
  a1.tax_amount AS `tax_amount`,
  a1.offer_qty AS `offer_qty`,
  a1.content_value AS `content_value`,
  a1.fee_id AS `fee_id`,
  a1.commission_fee_amount AS `commission_fee_amount`,
  a1.commission_tax_amount AS `commission_tax_amount`,
  a1.commission_type AS `commission_type`,
  a1.commission_status AS `commission_status`,
  a1.commission_status_time AS `commission_status_time`,
  a1.attr_FixedGstSpeedTypeKey AS `attr_fixedgstspeedtypekey`,
  a1.attr_FixedSpeedTypeKey AS `attr_fixedspeedtypekey`,
  a1.has_psft AS `has_psft`,
  a1.has_sap AS `has_sap`,
  a1.fin_system_rule AS `fin_system_rule`,
  a1.sap_ar_account_id AS `sap_ar_account_id`,
  a1.sap_ewallet_id AS `sap_ewallet_id`,
  a1.sap_commission_invoice_no AS `sap_commission_invoice_no`,
  a1.sap_fliptopup_invoice_no AS `sap_fliptopup_invoice_no`,
  a1.sap_gl_account AS `sap_gl_account`,
  a1.sap_profit_center AS `sap_profit_center`,
  a1.sap_cost_center AS `sap_cost_center`
FROM (SELECT DISTINCT a.order_no
                    , a.sub_order_prod_id
                    , a.offer_id
                    , a.offer_no
                    , a.offer_price
                    , a.VisualId
                    , a.product_basic_price
                    , a.product_qty
                    , a.benefit_voucher_amount 
                    , a.benefit_voucher_tax    
                    , a.inure_time
                    , a.trans_type
                    , a.trans_channel
                    , a.trans_status
                    , a.comments
                    , a.trans_time
                    , a.trans_fee
                    , a.payment_mode
                    , a.trans_order_customer_ta_id
                    , a.ta_name
                    , a.main_ta_id
                    , a.country
                    , a.offer_name
                    , a.peoplesoft_ar_account_id
                    , a.peoplesoft_ewallet_id
                    , a.agent_ta_mapping_ta_id
                    , a.ta_id
                    , a.market
                    , a.sales_person
                    , a.company_name
                    , a.customer_group
                    , a.category
                    , a.galaxy_customer_id
                    , a.plucode
                    , a.rwsreferenceno
                    , a.redressBCInPCC
                    , a.pludescription
                    , a.Package_Flag
                    , a.TicketType
                    , a.park
                    , a.ParkName
                    , a.sessiontime
                    , a.ValidFrom
                    , a.agegroup
                    , a.NumOfPaxReal
                    , a.offer_identifier
                    , a.offer_description
                    , a.DICT_NAME_category_name
                    , a.DICT_NAME_customer_group_name
                    , a.ORDER_SOURCE_CHANNEL
                    , a.partnersInvoiceNo
                    , a.AttractionGroupType
                    , a.VoucherOnly
                    , a.BundleName
                    , a.transaction_id
                    , a.account_book_type
                    , a.account_book_id
                    , a.filename
                    , a.invoice_no
                    , a.gst_reg_no
                    , a.fee_net_amount
                    , a.tax_amount
                    , a.offer_qty
                    , a.content_value
                    , a.fee_id
                    , a.commission_fee_amount
                    , a.commission_tax_amount
                    , a.commission_type
                    , a.commission_status
                    , a.commission_status_time
                    , a.attr_FixedGstSpeedTypeKey
                    , a.attr_FixedSpeedTypeKey
                    
                    , a.has_psft
                    , a.has_sap
                    , a.fin_system_rule
                    , a.sap_ar_account_id
                    , a.sap_ewallet_id
                    , a.sap_commission_invoice_no
                    , a.sap_fliptopup_invoice_no
                    , a.sap_gl_account
                    , a.sap_profit_center
                    , a.sap_cost_center
                    , c.calcu_offer_qty
                    
      FROM (select `order_no`, `sub_order_prod_id`, `offer_id`, `offer_no`, `offer_price`, `relation_order_no`, `visualid`, `product_basic_price`, `product_qty`, `benefit_voucher_amount`, `benefit_voucher_tax`, `inure_time`, `trans_type`, `trans_channel`, `trans_status`, `comments`, `trans_time`, `trans_fee`, `payment_mode`, `trans_order_customer_ta_id`, `ta_name`, `main_ta_id`, `country`, `offer_name`, `peoplesoft_ar_account_id`, `peoplesoft_ewallet_id`, `agent_ta_mapping_ta_id`, `ta_id`, `market`, `sales_person`, `company_name`, `customer_group`, `category`, `galaxy_customer_id`, `plucode`, `rwsreferenceno`, `redressbcinpcc`, `pludescription`, `package_flag`, `tickettype`, `park`, `parkname`, `sessiontime`, `validfrom`, `agegroup`, `numofpaxreal`, `offer_identifier`, `offer_description`, `dict_name_category_name`, `dict_name_customer_group_name`, `transaction_id`, `account_book_type`, `account_book_id`, `filename`, `invoice_no`, `gst_reg_no`, `fee_net_amount`, `tax_amount`, `offer_qty`, `content_value`, `order_source_channel`, `partnersinvoiceno`, `attractiongrouptype`, `voucheronly`, `bundlename`, `fee_id`, `commission_fee_amount`, `commission_tax_amount`, `commission_type`, `commission_status`, `commission_status_time`, `attr_fixedgstspeedtypekey`, `attr_fixedspeedtypekey`, `has_psft`, `has_sap`, `fin_system_rule`, `sap_ar_account_id`, `sap_ewallet_id`, `sap_commission_invoice_no`, `sap_fliptopup_invoice_no`, `sap_gl_account`, `sap_profit_center`, `sap_cost_center` FROM parms.silver_job_sit_dws_fixed_commission_rws_tmp0
               
           ) a
               LEFT OUTER JOIN parms.silver_job_sit_dws_calculate_offer_qty_price_tmp c
                               ON a.order_no = c.order_no
                                   AND a.offer_no = c.offer_no ) a1
         LEFT OUTER JOIN
     (select order_no, offer_No, plucode, sum(coalesce(calcu_offer_qty, 0)) calcu_offer_qty
      from parms.silver_job_sit_dws_calculate_offer_qty_price_tmp2
      group by order_no, offer_No, plucode) d
     ON a1.order_no = d.order_no
         AND a1.offer_no = d.offer_no
         AND a1.plucode = d.plucode LEFT OUTER JOIN parms.silver_job_sit_dws_calculate_offer_qty_price_tmp3 g
                         ON a1.order_no = g.order_no
                             AND a1.offer_no = g.offer_no
                             AND a1.plucode = g.plucode
                             AND a1.visualid = g.visualid ;

CREATE OR REPLACE TABLE parms.silver_job_sit_dws_fixed_commission_rws_tmp2 USING DELTA AS
select
  a.order_no AS `order_no`,
  a.offer_no AS `offer_no`,
  a.product_basic_price AS `product_basic_price`,
  sum(a.product_qty) AS `sum_product_qty`,
  substr(a.inure_time, 1, 10) AS `inure_time`,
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
  a.calcu_offer_qty AS `calcu_offer_qty`,
  a.calcu_offer_unit_price AS `calcu_offer_unit_price`,
  a.fee_net_amount AS `ticket_price`,
  a.peoplesoft_ar_account_id AS `peoplesoft_ar_account_id`,
  a.peoplesoft_ewallet_id AS `peoplesoft_ewallet_id`,
  a.sap_ar_account_id AS `sap_ar_account_id`,
  a.sap_ewallet_id AS `sap_ewallet_id`,
  a.agent_ta_mapping_ta_id AS `agent_ta_mapping_ta_id`,
  a.ta_id AS `ta_id`,
  a.market AS `market`,
  a.sales_person AS `sales_person`,
  a.company_name AS `company_name`,
  a.customer_group AS `customer_group`,
  a.category AS `category`,
  case
           when a.category in ('10', '30', '20')
               then 'Y'
           else 'N'
    end AS `commissionable_ta`,
  a.galaxy_customer_id AS `galaxy_customer_id`,
  a.plucode AS `plucode`,
  a.rwsreferenceno AS `rwsreferenceno`,
  a.redressBCInPCC AS `redressbcinpcc`,
  a.pludescription AS `pludescription`,
  a.Package_Flag AS `package_flag`,
  sum(coalesce(a.benefit_voucher_amount, 0)) AS `sum_plu_benefit_voucher_amount`,
  sum(coalesce(a.benefit_voucher_tax, 0)) AS `sum_plu_benefit_voucher_tax`,
  a.TicketType AS `tickettype`,
  a.park AS `park`,
  a.ParkName AS `parkname`,
  a.sessiontime AS `sessiontime`,
  a.ValidFrom AS `validfrom`,
  CASE WHEN a.agegroup = 'Child' THEN 'CH' WHEN a.agegroup = 'Adult' THEN 'AD' WHEN a.agegroup = 'Senior' THEN 'SN' ELSE a.agegroup END AS `agegroup`,
  a.offer_identifier AS `offer_identifier`,
  a.offer_description AS `offer_description`,
  a.DICT_NAME_category_name AS `dict_name_category_name`,
  a.DICT_NAME_customer_group_name AS `dict_name_customer_group_name`,
  a.ORDER_SOURCE_CHANNEL AS `order_source_channel`,
  a.partnersInvoiceNo AS `partnersinvoiceno`,
  a.AttractionGroupType AS `attractiongrouptype`,
  a.transaction_id AS `transaction_id`,
  a.account_book_type AS `account_book_type`,
  a.account_book_id AS `account_book_id`,
  a.content_value AS `content_value`,
  a.fee_id AS `fee_id`,
  a.commission_type AS `commission_type`,
  a.commission_status AS `commission_status`,
  a.commission_status_time AS `commission_status_time`,
  a.attr_fixedgstspeedtypekey AS `attr_fixedgstspeedtypekey`,
  a.attr_fixedspeedtypekey AS `attr_fixedspeedtypekey`,
  a.sap_gl_account AS `sap_gl_account`,
  a.sap_profit_center AS `sap_profit_center`,
  a.sap_cost_center AS `sap_cost_center`,
  a.has_psft AS `has_psft`,
  a.has_sap AS `has_sap`,
  a.fin_system_rule AS `fin_system_rule`,
  a.sap_commission_invoice_no AS `sap_commission_invoice_no`,
  a.sap_fliptopup_invoice_no AS `sap_fliptopup_invoice_no`,
  a.voucheronly AS `voucheronly`,
  a.BundleName AS `bundlename`,
  case
           when a.filename like 'PFC%'
               then a.filename
           else ''
    end AS `bci_no`,
  case
           when a.filename like 'PCC%'
               then a.filename
           else ''
    end AS `pcc_no`,
  a.invoice_no AS `invoice_no`,
  case
           when a.gst_reg_no is null or a.gst_reg_no = ''
               then 'N'
           else 'Y'
    end AS `gst_indicator`,
  sum(fee_net_amount) AS `sum_fee_net_amount`,
  sum(tax_amount) AS `sum_tax_amount`,
  coalesce(sum(a.NumOfPaxReal), count(*)) AS `ticket_quantity`,
  sum(a.NumOfPaxReal) AS `sum_numofpaxreal`,
  sum(commission_fee_amount) AS `sum_commission_fee_amount`,
  sum(commission_tax_amount) AS `sum_commission_tax_amount`
from parms.silver_job_sit_dws_fixed_commission_rws_tmp a
group by a.order_no
       , a.offer_no
       , a.product_basic_price
       , substr(a.inure_time, 1, 10)
       , a.trans_type
       , a.trans_channel
       , a.trans_status
       , a.comments
       , a.trans_time
       , a.trans_fee
       , a.payment_mode
       , a.trans_order_customer_ta_id
       , a.ta_name
       , a.main_ta_id
       , a.country
       , a.offer_name
       , a.calcu_offer_qty
       , a.calcu_offer_unit_price
       , a.fee_net_amount
       , a.peoplesoft_ar_account_id
       , a.peoplesoft_ewallet_id
       
       , a.sap_ar_account_id
       , a.sap_ewallet_id
       , a.agent_ta_mapping_ta_id
       , a.ta_id
       , a.market
       , a.sales_person
       , a.company_name
       , a.customer_group
       , a.category
       , a.galaxy_customer_id
       , a.gst_reg_no
       , a.plucode
       , a.rwsreferenceno
       , a.redressBCInPCC
       , a.pludescription
       , a.Package_Flag
       , a.TicketType
       , a.park
       , a.ParkName
       , a.sessiontime
       , a.ValidFrom
       , a.agegroup
       , a.offer_identifier
       , a.offer_description
       , a.DICT_NAME_category_name
       , a.DICT_NAME_customer_group_name
       , a.ORDER_SOURCE_CHANNEL
       , a.partnersInvoiceNo
       , a.AttractionGroupType
       , a.transaction_id
       , a.account_book_type
       , a.account_book_id
       , a.content_value
       , a.filename
       , a.invoice_no
       , a.fee_id
       , a.commission_type
       , a.commission_status
       , a.commission_status_time
       , a.attr_fixedgstspeedtypekey
       , a.attr_fixedspeedtypekey
       
       , a.sap_gl_account
       , a.sap_profit_center
       , a.sap_cost_center
       , a.has_psft
       , a.has_sap
       , a.fin_system_rule
       , a.sap_commission_invoice_no
       , a.sap_fliptopup_invoice_no
       , a.voucheronly
       , a.BundleName
       ;

CREATE OR REPLACE TABLE parms.silver_job_sit_dws_fixed_commission_rws_tmp3 USING DELTA AS
select
  a.order_no AS `order_no`,
  a.offer_no AS `offer_no`,
  a.product_basic_price AS `product_basic_price`,
  a.sum_product_qty AS `sum_product_qty`,
  a.inure_time AS `inure_time`,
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
  a.calcu_offer_qty AS `calcu_offer_qty`,
  a.calcu_offer_unit_price AS `calcu_offer_unit_price`,
  cast(a.ticket_price as double) AS `ticket_price`,
  a.peoplesoft_ar_account_id AS `peoplesoft_ar_account_id`,
  a.peoplesoft_ewallet_id AS `peoplesoft_ewallet_id`,
  a.sap_ar_account_id AS `sap_ar_account_id`,
  a.sap_ewallet_id AS `sap_ewallet_id`,
  a.agent_ta_mapping_ta_id AS `agent_ta_mapping_ta_id`,
  a.ta_id AS `ta_id`,
  a.market AS `market`,
  a.sales_person AS `sales_person`,
  a.company_name AS `company_name`,
  a.customer_group AS `customer_group`,
  a.category AS `category`,
  a.commissionable_TA AS `commissionable_ta`,
  a.galaxy_customer_id AS `galaxy_customer_id`,
  a.plucode AS `plucode`,
  a.rwsreferenceno AS `rwsreferenceno`,
  a.redressBCInPCC AS `redressbcinpcc`,
  a.pludescription AS `pludescription`,
  a.Package_Flag AS `package_flag`,
  a.sum_plu_benefit_voucher_amount AS `sum_plu_benefit_voucher_amount`,
  a.sum_plu_benefit_voucher_tax AS `sum_plu_benefit_voucher_tax`,
  a.TicketType AS `tickettype`,
  a.park AS `park`,
  a.ParkName AS `parkname`,
  a.sessiontime AS `sessiontime`,
  a.ValidFrom AS `validfrom`,
  a.agegroup AS `agegroup`,
  a.offer_identifier AS `offer_identifier`,
  a.offer_description AS `offer_description`,
  a.DICT_NAME_category_name AS `dict_name_category_name`,
  a.DICT_NAME_customer_group_name AS `dict_name_customer_group_name`,
  a.ORDER_SOURCE_CHANNEL AS `order_source_channel`,
  a.partnersInvoiceNo AS `partnersinvoiceno`,
  a.AttractionGroupType AS `attractiongrouptype`,
  a.transaction_id AS `transaction_id`,
  a.account_book_type AS `account_book_type`,
  a.account_book_id AS `account_book_id`,
  a.content_value AS `content_value`,
  a.bci_no AS `bci_no`,
  a.pcc_no AS `pcc_no`,
  a.invoice_no AS `invoice_no`,
  a.gst_indicator AS `gst_indicator`,
  a.sum_fee_net_amount AS `sum_fee_net_amount`,
  a.sum_tax_amount AS `sum_tax_amount`,
  a.ticket_quantity AS `ticket_quantity`,
  a.sum_NumOfPaxReal AS `sum_numofpaxreal`,
  a.fee_id AS `fee_id`,
  a.commission_type AS `commission_type`,
  a.commission_status AS `commission_status`,
  a.commission_status_time AS `commission_status_time`,
  a.attr_fixedgstspeedtypekey AS `attr_fixedgstspeedtypekey`,
  a.attr_fixedspeedtypekey AS `attr_fixedspeedtypekey`,
  a.sap_gl_account AS `sap_gl_account`,
  a.sap_profit_center AS `sap_profit_center`,
  a.sap_cost_center AS `sap_cost_center`,
  a.has_psft AS `has_psft`,
  a.has_sap AS `has_sap`,
  a.fin_system_rule AS `fin_system_rule`,
  a.sap_commission_invoice_no AS `sap_commission_invoice_no`,
  a.sap_fliptopup_invoice_no AS `sap_fliptopup_invoice_no`,
  a.voucheronly AS `voucheronly`,
  a.BundleName AS `bundlename`,
  a.sum_commission_fee_amount AS `sum_commission_fee_amount`,
  a.sum_commission_tax_amount AS `sum_commission_tax_amount`
from parms.silver_job_sit_dws_fixed_commission_rws_tmp2 a

where (a.sum_NumOfPaxReal = 0 or a.sum_NumOfPaxReal is null) union all
select
  a.order_no AS `order_no`,
  a.offer_no AS `offer_no`,
  a.product_basic_price AS `product_basic_price`,
  sum(a.sum_product_qty) AS `sum_product_qty`,
  a.inure_time AS `inure_time`,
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
  a.calcu_offer_qty AS `calcu_offer_qty`,
  a.calcu_offer_unit_price AS `calcu_offer_unit_price`,
  sum(a.ticket_price) AS `ticket_price`,
  a.peoplesoft_ar_account_id AS `peoplesoft_ar_account_id`,
  a.peoplesoft_ewallet_id AS `peoplesoft_ewallet_id`,
  a.sap_ar_account_id AS `sap_ar_account_id`,
  a.sap_ewallet_id AS `sap_ewallet_id`,
  a.agent_ta_mapping_ta_id AS `agent_ta_mapping_ta_id`,
  a.ta_id AS `ta_id`,
  a.market AS `market`,
  a.sales_person AS `sales_person`,
  a.company_name AS `company_name`,
  a.customer_group AS `customer_group`,
  a.category AS `category`,
  a.commissionable_TA AS `commissionable_ta`,
  a.galaxy_customer_id AS `galaxy_customer_id`,
  a.plucode AS `plucode`,
  a.rwsreferenceno AS `rwsreferenceno`,
  a.redressBCInPCC AS `redressbcinpcc`,
  a.pludescription AS `pludescription`,
  a.Package_Flag AS `package_flag`,
  sum(a.sum_plu_benefit_voucher_amount) AS `sum_plu_benefit_voucher_amount`,
  sum(a.sum_plu_benefit_voucher_tax) AS `sum_plu_benefit_voucher_tax`,
  a.TicketType AS `tickettype`,
  a.park AS `park`,
  a.ParkName AS `parkname`,
  a.sessiontime AS `sessiontime`,
  a.ValidFrom AS `validfrom`,
  a.agegroup AS `agegroup`,
  a.offer_identifier AS `offer_identifier`,
  a.offer_description AS `offer_description`,
  a.DICT_NAME_category_name AS `dict_name_category_name`,
  a.DICT_NAME_customer_group_name AS `dict_name_customer_group_name`,
  a.ORDER_SOURCE_CHANNEL AS `order_source_channel`,
  a.partnersInvoiceNo AS `partnersinvoiceno`,
  a.AttractionGroupType AS `attractiongrouptype`,
  a.transaction_id AS `transaction_id`,
  a.account_book_type AS `account_book_type`,
  a.account_book_id AS `account_book_id`,
  a.content_value AS `content_value`,
  a.bci_no AS `bci_no`,
  a.pcc_no AS `pcc_no`,
  a.invoice_no AS `invoice_no`,
  a.gst_indicator AS `gst_indicator`,
  sum(a.sum_fee_net_amount) AS `sum_fee_net_amount`,
  sum(a.sum_tax_amount) AS `sum_tax_amount`,
  sum(a.ticket_quantity) AS `ticket_quantity`,
  sum(a.sum_NumOfPaxReal) AS `sum_numofpaxreal`,
  a.fee_id AS `fee_id`,
  a.commission_type AS `commission_type`,
  a.commission_status AS `commission_status`,
  a.commission_status_time AS `commission_status_time`,
  a.attr_fixedgstspeedtypekey AS `attr_fixedgstspeedtypekey`,
  a.attr_fixedspeedtypekey AS `attr_fixedspeedtypekey`,
  a.sap_gl_account AS `sap_gl_account`,
  a.sap_profit_center AS `sap_profit_center`,
  a.sap_cost_center AS `sap_cost_center`,
  a.has_psft AS `has_psft`,
  a.has_sap AS `has_sap`,
  a.fin_system_rule AS `fin_system_rule`,
  a.sap_commission_invoice_no AS `sap_commission_invoice_no`,
  a.sap_fliptopup_invoice_no AS `sap_fliptopup_invoice_no`,
  a.voucheronly AS `voucheronly`,
  a.BundleName AS `bundlename`,
  sum(a.sum_commission_fee_amount) AS `sum_commission_fee_amount`,
  sum(a.sum_commission_tax_amount) AS `sum_commission_tax_amount`
from parms.silver_job_sit_dws_fixed_commission_rws_tmp2 a

where a.sum_NumOfPaxReal > 0 group by a.order_no
       , a.offer_no
       , a.product_basic_price
       , a.inure_time
       , a.trans_type
       , a.trans_channel
       , a.trans_status
       , a.comments
       , a.trans_time
       , a.trans_fee
       , a.payment_mode
       , a.trans_order_customer_ta_id
       , a.ta_name
       , a.main_ta_id
       , a.country
       , a.offer_name
       , a.calcu_offer_qty
       , a.calcu_offer_unit_price
       , a.peoplesoft_ar_account_id
       , a.peoplesoft_ewallet_id
       
       , a.sap_ar_account_id
       , a.sap_ewallet_id
       , a.agent_ta_mapping_ta_id
       , a.ta_id
       , a.market
       , a.sales_person
       , a.company_name
       , a.customer_group
       , a.category
       , a.commissionable_TA
       , a.galaxy_customer_id
       , a.plucode
       , a.rwsreferenceno
       , a.redressBCInPCC
       , a.pludescription
       , a.Package_Flag
       , a.TicketType
       , a.park
       , a.ParkName
       , a.sessiontime
       , a.ValidFrom
       , a.agegroup
       , a.offer_identifier
       , a.offer_description
       , a.DICT_NAME_category_name
       , a.DICT_NAME_customer_group_name
       , a.ORDER_SOURCE_CHANNEL
       , a.partnersInvoiceNo
       , a.AttractionGroupType
       , a.transaction_id
       , a.account_book_type
       , a.account_book_id
       , a.content_value
       , a.bci_no
       , a.pcc_no
       , a.invoice_no
       , a.gst_indicator
       , a.fee_id
       , a.commission_type
       , a.commission_status
       , a.commission_status_time
       , a.attr_fixedgstspeedtypekey
       , a.attr_fixedspeedtypekey
       
       , a.sap_gl_account
       , a.sap_profit_center
       , a.sap_cost_center
       , a.has_psft
       , a.has_sap
       , a.fin_system_rule
       , a.sap_commission_invoice_no
       , a.sap_fliptopup_invoice_no
       , a.voucheronly
       , a.BundleName
       ;

CREATE OR REPLACE TABLE parms.silver_job_sit_dws_fixed_commission_rws_tmp3_1 USING DELTA AS
select
  a.order_no AS `order_no`,
  a.offer_no AS `offer_no`,
  a.inure_time AS `inure_time`,
  a.trans_type AS `trans_type`,
  a.trans_channel AS `trans_channel`,
  a.trans_status AS `trans_status`,
  a.comments AS `comments`,
  a.trans_time AS `trans_time`,
  a.payment_mode AS `payment_mode`,
  a.ValidFrom AS `validfrom`,
  a.main_ta_id AS `main_ta_id`,
  a.offer_name AS `offer_name`,
  a.company_name AS `company_name`,
  a.agent_ta_mapping_ta_id AS `agent_ta_mapping_ta_id`,
  a.calcu_offer_qty AS `calcu_offer_qty`,
  a.calcu_offer_unit_price AS `calcu_offer_unit_price`,
  a.sum_NumOfPaxReal AS `sum_numofpaxreal`,
  sum(a.sum_product_qty) AS `sum_product_qty`,
  a.rwsreferenceno AS `rwsreferenceno`,
  a.redressBCInPCC AS `redressbcinpcc`,
  concat_ws(',', sort_array(split(concat_ws(',', sort_array(collect_list(a.park))), ';'))) AS `park`,
  concat_ws(',', sort_array(split(concat_ws(',', sort_array(collect_list(a.ParkName))), ';'))) AS `parkname`,
  a.agegroup AS `agegroup`,
  a.offer_identifier AS `offer_identifier`,
  a.offer_description AS `offer_description`,
  sum(a.sum_plu_benefit_voucher_amount) AS `sum_offer_benefit_voucher_amount`,
  sum(a.sum_plu_benefit_voucher_tax) AS `sum_offer_benefit_voucher_tax`,
  a.ORDER_SOURCE_CHANNEL AS `order_source_channel`,
  a.partnersInvoiceNo AS `partnersinvoiceno`,
  a.Package_Flag AS `package_flag`,
  a.AttractionGroupType AS `attractiongrouptype`,
  a.transaction_id AS `transaction_id`,
  a.account_book_type AS `account_book_type`,
  a.account_book_id AS `account_book_id`,
  a.bci_no AS `bci_no`,
  a.pcc_no AS `pcc_no`,
  a.invoice_no AS `invoice_no`,
  a.has_psft AS `has_psft`,
  a.has_sap AS `has_sap`,
  a.sap_commission_invoice_no AS `sap_commission_invoice_no`,
  a.sap_fliptopup_invoice_no AS `sap_fliptopup_invoice_no`,
  a.gst_indicator AS `gst_indicator`,
  sum(a.sum_fee_net_amount) AS `sum_fee_net_amount`,
  sum(a.sum_tax_amount) AS `sum_tax_amount`,
  a.fee_id AS `fee_id`,
  a.commission_type AS `commission_type`,
  a.commission_status AS `commission_status`,
  a.commission_status_time AS `commission_status_time`,
  a.VoucherOnly AS `voucheronly`,
  a.BundleName AS `bundlename`,
  sum(a.sum_commission_fee_amount) AS `sum_commission_fee_amount`,
  sum(a.sum_commission_tax_amount) AS `sum_commission_tax_amount`
from parms.silver_job_sit_dws_fixed_commission_rws_tmp3 a
where 
  
    a.TicketType not in ('Voucher', 'Others', 'MP MARKER')
  and a.VoucherOnly = 'No' group by a.order_no
       , a.offer_no
       , a.inure_time
       , a.trans_type
       , a.trans_channel
       , a.trans_status
       , a.comments
       , a.trans_time
       , a.payment_mode
       , a.ValidFrom
       , a.main_ta_id
       , a.offer_name
       , a.company_name
       , a.agent_ta_mapping_ta_id
       , a.calcu_offer_qty
       , a.calcu_offer_unit_price
       , a.sum_NumOfPaxReal
       , a.rwsreferenceno
       , a.redressBCInPCC
       , a.agegroup
       , a.offer_identifier
       , a.offer_description
       , a.ORDER_SOURCE_CHANNEL
       , a.partnersInvoiceNo
       , a.Package_Flag
       , a.AttractionGroupType
       , a.transaction_id
       , a.account_book_type
       , a.account_book_id
       , a.bci_no
       , a.pcc_no
       , a.invoice_no
       
       , a.has_psft
       , a.has_sap
       , a.sap_commission_invoice_no
       , a.sap_fliptopup_invoice_no
       , a.gst_indicator
       , a.fee_id
       , a.commission_type
       , a.commission_status
       , a.commission_status_time
       , a.VoucherOnly
       , a.BundleName
       
union all

select
  a.order_no AS `order_no`,
  a.offer_no AS `offer_no`,
  a.inure_time AS `inure_time`,
  a.trans_type AS `trans_type`,
  a.trans_channel AS `trans_channel`,
  a.trans_status AS `trans_status`,
  a.comments AS `comments`,
  a.trans_time AS `trans_time`,
  a.payment_mode AS `payment_mode`,
  a.ValidFrom AS `validfrom`,
  a.main_ta_id AS `main_ta_id`,
  a.offer_name AS `offer_name`,
  a.company_name AS `company_name`,
  a.agent_ta_mapping_ta_id AS `agent_ta_mapping_ta_id`,
  a.calcu_offer_qty AS `calcu_offer_qty`,
  a.calcu_offer_unit_price AS `calcu_offer_unit_price`,
  a.sum_NumOfPaxReal AS `sum_numofpaxreal`,
  sum(a.sum_product_qty) AS `sum_product_qty`,
  a.rwsreferenceno AS `rwsreferenceno`,
  a.redressBCInPCC AS `redressbcinpcc`,
  a.park AS `park`,
  a.ParkName AS `parkname`,
  a.agegroup AS `agegroup`,
  a.offer_identifier AS `offer_identifier`,
  a.offer_description AS `offer_description`,
  sum(a.sum_plu_benefit_voucher_amount) AS `sum_offer_benefit_voucher_amount`,
  sum(a.sum_plu_benefit_voucher_tax) AS `sum_offer_benefit_voucher_tax`,
  a.ORDER_SOURCE_CHANNEL AS `order_source_channel`,
  a.partnersInvoiceNo AS `partnersinvoiceno`,
  a.Package_Flag AS `package_flag`,
  a.AttractionGroupType AS `attractiongrouptype`,
  a.transaction_id AS `transaction_id`,
  a.account_book_type AS `account_book_type`,
  a.account_book_id AS `account_book_id`,
  a.bci_no AS `bci_no`,
  a.pcc_no AS `pcc_no`,
  a.invoice_no AS `invoice_no`,
  a.has_psft AS `has_psft`,
  a.has_sap AS `has_sap`,
  a.sap_commission_invoice_no AS `sap_commission_invoice_no`,
  a.sap_fliptopup_invoice_no AS `sap_fliptopup_invoice_no`,
  a.gst_indicator AS `gst_indicator`,
  sum(a.sum_fee_net_amount) AS `sum_fee_net_amount`,
  sum(a.sum_tax_amount) AS `sum_tax_amount`,
  a.fee_id AS `fee_id`,
  a.commission_type AS `commission_type`,
  a.commission_status AS `commission_status`,
  a.commission_status_time AS `commission_status_time`,
  a.VoucherOnly AS `voucheronly`,
  a.BundleName AS `bundlename`,
  sum(a.sum_commission_fee_amount) AS `sum_commission_fee_amount`,
  sum(a.sum_commission_tax_amount) AS `sum_commission_tax_amount`
from parms.silver_job_sit_dws_fixed_commission_rws_tmp3 a
where a.VoucherOnly = 'Yes' group by a.order_no
       , a.offer_no
       , a.inure_time
       , a.trans_type
       , a.trans_channel
       , a.trans_status
       , a.comments
       , a.trans_time
       , a.payment_mode
       , a.ValidFrom
       , a.main_ta_id
       , a.offer_name
       , a.company_name
       , a.agent_ta_mapping_ta_id
       , a.calcu_offer_qty
       , a.calcu_offer_unit_price
       , a.sum_NumOfPaxReal
       , a.rwsreferenceno
       , a.redressBCInPCC
       , a.park
       , a.ParkName
       , a.agegroup
       , a.offer_identifier
       , a.offer_description
       , a.ORDER_SOURCE_CHANNEL
       , a.partnersInvoiceNo
       , a.Package_Flag
       , a.AttractionGroupType
       , a.transaction_id
       , a.account_book_type
       , a.account_book_id
       , a.bci_no
       , a.pcc_no
       , a.invoice_no
       
       , a.has_psft
       , a.has_sap
       , a.sap_commission_invoice_no
       , a.sap_fliptopup_invoice_no
       , a.gst_indicator
       , a.fee_id
       , a.commission_type
       , a.commission_status
       , a.commission_status_time
       , a.VoucherOnly
       , a.BundleName
       ;

CREATE OR REPLACE TABLE parms.silver_job_sit_dws_fixed_commission_rws_tmp4 USING DELTA AS
select
  t.order_no AS `order_no`,
  t.offer_no AS `offer_no`,
  t.fee_id AS `fee_id`,
  sum(t.sum_fee_net_amount) AS `sum_fee_net_amount`,
  sum(t.sum_tax_amount) AS `sum_tax_amount`,
  sum(t.sum_commission_fee_amount) AS `sum_commission_fee_amount`,
  sum(t.sum_commission_tax_amount) AS `sum_commission_tax_amount`
from (select order_no
           , offer_no
           , fee_id
           , sum_fee_net_amount
           , sum_tax_amount
           , sum_commission_fee_amount
           , sum_commission_tax_amount
           
      from parms.silver_job_sit_dws_fixed_commission_rws_tmp3
      ) t
group by t.order_no
       , t.offer_no
       , t.fee_id
       ;

CREATE OR REPLACE TABLE parms.silver_job_sit_dws_fixed_commission_rws_tmp5 USING DELTA AS
select
  t.order_no AS `order_no`,
  t.fee_id AS `fee_id`,
  sum(t.sum_fee_net_amount) AS `sum_fee_net_amount`,
  sum(t.sum_tax_amount) AS `sum_tax_amount`
from parms.silver_job_sit_dws_fixed_commission_rws_tmp3 t
group by t.order_no
       , t.fee_id
       ;

CREATE OR REPLACE TABLE parms.silver_job_sit_dws_fixed_commission_rws_tmp6 USING DELTA AS
select
  t.order_no AS `order_no`,
  t.plucode AS `plucode`,
  t.ticket_price AS `ticket_price`,
  t.fee_id AS `fee_id`,
  sum(t.sum_fee_net_amount) AS `sum_fee_net_amount`,
  sum(t.sum_tax_amount) AS `sum_tax_amount`
from (select t.order_no
           , t.plucode
           , t.ticket_price
           , t.fee_id
           , case
                 when t.AttractionGroupType = 'Multiple'
                     and (t.sum_NumOfPaxReal = 0 or t.sum_NumOfPaxReal is null)
                     and t.tickettype <> 'Voucher'
                     then sum(t.sum_fee_net_amount + t.sum_plu_benefit_voucher_amount)
                 else sum(t.sum_fee_net_amount)
        end as sum_fee_net_amount
           , case
                 when t.AttractionGroupType = 'Multiple' and (t.sum_NumOfPaxReal = 0 or t.sum_NumOfPaxReal is null)
                     and t.tickettype <> 'Voucher'
                     then sum(t.sum_tax_amount + t.sum_plu_benefit_voucher_tax)
                 else sum(t.sum_tax_amount)
        end as sum_tax_amount    
           
      from parms.silver_job_sit_dws_fixed_commission_rws_tmp3 t
      group by t.order_no
             , t.plucode
             , t.ticket_price
             , t.fee_id
             , t.AttractionGroupType
             , t.sum_NumOfPaxReal
             , t.tickettype
             ) t
group by t.order_no
       , t.plucode
       , t.ticket_price
       , t.fee_id
       ;
