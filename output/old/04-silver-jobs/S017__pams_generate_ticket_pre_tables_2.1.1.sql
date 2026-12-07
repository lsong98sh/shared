-- ---------------------------------------------------------------------------
-- key      : S017
-- job      : pams_generate_ticket_pre_tables_2.1.1
-- layer    : silver
-- variant  : legacy
-- target(s): parms.silver_job_sit_dws_fixed_commission_rws_tmp0, parms.silver_job_sit_dws_fixed_commission_rws_tmp, parms.silver_job_sit_dws_fixed_commission_rws_tmp2, parms.silver_job_sit_dws_fixed_commission_rws_tmp3, parms.silver_job_sit_dws_fixed_commission_rws_tmp3_1, parms.silver_job_sit_dws_fixed_commission_rws_tmp4, parms.silver_job_sit_dws_fixed_commission_rws_tmp5, parms.silver_job_sit_dws_fixed_commission_rws_tmp6
-- baseline : toolkit/_baseline/prd_dataworks/pams_generate_ticket_pre_tables_2.1.1.sql
-- ds       : removed  (原 ds='100031' 分区过滤已全部剥离)
-- rewrites : {'dropped_ddl': 8, 'pipes': 0, 'decode': 3, 'decode_left': 0, 'wm_concat': 2, 'decimal': 0, 'hints': 0, 'nvl': 5, 'datefunc': 0, 'trunc': 0, 'star': 1}
-- ---------------------------------------------------------------------------
-- 列名对齐 : silver_job_sit_dws_fixed_commission_rws_tmp0: 列数不匹配 n=73 契约=83(期望 83)，跳过; silver_job_sit_dws_fixed_commission_rws_tmp: 列数不匹配 n=74 契约=84(期望 84)，跳过; silver_job_sit_dws_fixed_commission_rws_tmp2: 列数不匹配 n=73 契约=83(期望 83)，跳过; silver_job_sit_dws_fixed_commission_rws_tmp3: 列数不匹配 n=73 契约=83(期望 83)，跳过; silver_job_sit_dws_fixed_commission_rws_tmp3_1: 列数不匹配 n=48 契约=52(期望 52)，跳过; silver_job_sit_dws_fixed_commission_rws_tmp4: 7 列 1:1
CREATE OR REPLACE TABLE parms.silver_job_sit_dws_fixed_commission_rws_tmp0 USING DELTA AS
select a.order_no
     , a.sub_order_prod_id
     , a.offer_id
     , a.offer_no
     , a.offer_price
     , a.relation_order_no
     , a.VisualId
     , a.product_basic_price
     , a.product_qty
     , a.benefit_voucher_amount 
     , a.benefit_voucher_tax    
     , substr(a.inure_time, 1, 10)                                                  as inure_time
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
     , case
           when a.PackageSpec is not null
               then 'Y'
           else 'N'
    end                                                                             as Package_Flag
     , a.TicketType
     , a.park
     , a.ParkName
     , a.sessiontime
     , a.ValidFrom
     , CASE WHEN a.agegroup = 'Child' THEN 'CH' WHEN a.agegroup = 'Adult' THEN 'AD' WHEN a.agegroup = 'Senior' THEN 'SN' ELSE a.agegroup END as agegroup
     , a.NumOfPaxReal
     , a.offer_identifier
     , a.offer_description
     , a.DICT_NAME_category_name
     , a.DICT_NAME_customer_group_name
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
     , a.ORDER_SOURCE_CHANNEL
     , a.partnersInvoiceNo
     , a.AttractionGroupType
     , a.VoucherOnly
     , a.BundleName
     , b.fee_id
     , b.commission_fee_amount
     , b.commission_tax_amount
     , b.commission_type
     , b.commission_status
     , b.commission_status_time
     , b.FixedGstSpeedTypeKey                                                       as attr_FixedGstSpeedTypeKey
     , b.FixedSpeedTypeKey                                                          as attr_FixedSpeedTypeKey
     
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
select a.order_no
     , a.sub_order_prod_id
     , a.offer_id
     , a.offer_no
     , a.offer_price
     , a.relation_order_no
     , a.VisualId
     , a.product_basic_price
     , a.product_qty
     , a.benefit_voucher_amount 
     , a.benefit_voucher_tax    
     , substr(a.inure_time, 1, 10)                                                  as inure_time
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
     , case
           when a.PackageSpec is not null
               then 'Y'
           else 'N'
    end                                                                             as Package_Flag
     , a.TicketType
     , a.park
     , a.ParkName
     , a.sessiontime
     , a.ValidFrom
     , CASE WHEN a.agegroup = 'Child' THEN 'CH' WHEN a.agegroup = 'Adult' THEN 'AD' WHEN a.agegroup = 'Senior' THEN 'SN' ELSE a.agegroup END as agegroup
     , a.NumOfPaxReal
     , a.offer_identifier
     , a.offer_description
     , a.DICT_NAME_category_name
     , a.DICT_NAME_customer_group_name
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
     , a.ORDER_SOURCE_CHANNEL
     , a.partnersInvoiceNo
     , a.AttractionGroupType
     , a.VoucherOnly
     , a.BundleName
     , b.fee_id
     , b.commission_fee_amount
     , b.commission_tax_amount
     , b.commission_type
     , b.commission_status
     , b.commission_status_time
     , b.FixedGstSpeedTypeKey                                                       as attr_FixedGstSpeedTypeKey
     , b.FixedSpeedTypeKey                                                          as attr_FixedSpeedTypeKey
     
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
SELECT a1.order_no
     , a1.sub_order_prod_id
     , a1.offer_id
     , a1.offer_no
     , a1.offer_price
     , a1.VisualId
     , a1.product_basic_price
     , a1.product_qty
     , a1.benefit_voucher_amount 
     , a1.benefit_voucher_tax    
     , a1.inure_time
     , a1.trans_type
     , a1.trans_channel
     , a1.trans_status
     , a1.comments
     , a1.trans_time
     , a1.trans_fee
     , a1.payment_mode
     , a1.trans_order_customer_ta_id
     , a1.ta_name
     , a1.main_ta_id
     , a1.country
     , a1.offer_name
     , a1.peoplesoft_ar_account_id
     , a1.peoplesoft_ewallet_id
     , a1.agent_ta_mapping_ta_id
     , a1.ta_id
     , a1.market
     , a1.sales_person
     , a1.company_name
     , a1.customer_group
     , a1.category
     , a1.galaxy_customer_id
     , a1.plucode
     , a1.rwsreferenceno
     , a1.redressBCInPCC
     , a1.pludescription
     , a1.Package_Flag
     , a1.TicketType
     , case
           WHEN a1.TicketType IN ('Voucher', 'Others') AND a1.VoucherOnly = 'No' THEN NULL
           WHEN coalesce(a1.NumOfPaxReal, 0) > 0 THEN g.calcu_offer_qty
           WHEN a1.AttractionGroupType IN ('Multiple', 'Single') AND a1.NumOfPaxReal IS NULL THEN d.calcu_offer_qty
           ELSE a1.calcu_offer_qty
    END AS calcu_offer_qty
     , case
           WHEN a1.TicketType IN ('Voucher', 'Others') AND a1.VoucherOnly = 'No' THEN NULL
           ELSE a1.offer_price
    END AS calcu_offer_unit_price
     , a1.park
     , a1.ParkName
     , a1.sessiontime
     , a1.ValidFrom
     , a1.agegroup
     , a1.NumOfPaxReal
     , a1.offer_identifier
     , a1.offer_description
     , a1.DICT_NAME_category_name
     , a1.DICT_NAME_customer_group_name
     , a1.ORDER_SOURCE_CHANNEL
     , a1.partnersInvoiceNo
     , a1.AttractionGroupType
     , a1.VoucherOnly
     , a1.BundleName
     , a1.transaction_id
     , a1.account_book_type
     , a1.account_book_id
     , a1.filename
     , a1.invoice_no
     , a1.gst_reg_no
     , a1.fee_net_amount
     , a1.tax_amount
     , a1.offer_qty
     , a1.content_value
     , a1.fee_id
     , a1.commission_fee_amount
     , a1.commission_tax_amount
     , a1.commission_type
     , a1.commission_status
     , a1.commission_status_time
     , a1.attr_FixedGstSpeedTypeKey
     , a1.attr_FixedSpeedTypeKey
     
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
select a.order_no
     , a.offer_no
     , a.product_basic_price
     , sum(a.product_qty)                                                           as sum_product_qty
     , substr(a.inure_time, 1, 10)                                                  as inure_time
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
     , a.fee_net_amount                                                             as ticket_price
     , a.peoplesoft_ar_account_id
     , a.peoplesoft_ewallet_id
     , a.agent_ta_mapping_ta_id
     , a.ta_id
     , a.market
     , a.sales_person
     , a.company_name
     , a.customer_group
     , a.category
     , case
           when a.category in ('10', '30', '20')
               then 'Y'
           else 'N'
    end                                                                                commissionable_TA
     , a.galaxy_customer_id
     , a.plucode
     , a.rwsreferenceno
     , a.redressBCInPCC
     , a.pludescription
     , a.Package_Flag
     , sum(coalesce(a.benefit_voucher_amount, 0))                                        as sum_plu_benefit_voucher_amount
     , sum(coalesce(a.benefit_voucher_tax, 0))                                           as sum_plu_benefit_voucher_tax
     , a.TicketType
     , a.park
     , a.ParkName
     , a.sessiontime
     , a.ValidFrom
     , CASE WHEN a.agegroup = 'Child' THEN 'CH' WHEN a.agegroup = 'Adult' THEN 'AD' WHEN a.agegroup = 'Senior' THEN 'SN' ELSE a.agegroup END as agegroup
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
     , a.fee_id
     , a.commission_type
     , a.commission_status
     , a.commission_status_time
     , a.attr_fixedgstspeedtypekey
     , a.attr_fixedspeedtypekey
     , a.voucheronly
     , a.BundleName
     , case
           when a.filename like 'PFC%'
               then a.filename
           else ''
    end                                                                             as bci_no
     , case
           when a.filename like 'PCC%'
               then a.filename
           else ''
    end                                                                             as pcc_no
     , a.invoice_no
     , case
           when a.gst_reg_no is null or a.gst_reg_no = ''
               then 'N'
           else 'Y'
    end                                                                             as gst_indicator
     , sum(fee_net_amount)                                                          as sum_fee_net_amount
     , sum(tax_amount)                                                              as sum_tax_amount
     , coalesce(sum(a.NumOfPaxReal), count(*))                                           as ticket_quantity
     , sum(a.NumOfPaxReal)                                                          as sum_NumOfPaxReal
     , sum(commission_fee_amount)                                                   as sum_commission_fee_amount 
     , sum(commission_tax_amount)                                                   as sum_commission_tax_amount 
     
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
       , a.voucheronly
       , a.BundleName
       ;

CREATE OR REPLACE TABLE parms.silver_job_sit_dws_fixed_commission_rws_tmp3 USING DELTA AS
select a.order_no
     , a.offer_no
     , a.product_basic_price
     , a.sum_product_qty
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
     , cast(a.ticket_price as double) as ticket_price
     , a.peoplesoft_ar_account_id
     , a.peoplesoft_ewallet_id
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
     , a.sum_plu_benefit_voucher_amount 
     , a.sum_plu_benefit_voucher_tax    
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
     , a.sum_fee_net_amount
     , a.sum_tax_amount
     , a.ticket_quantity
     , a.sum_NumOfPaxReal
     , a.fee_id
     , a.commission_type
     , a.commission_status
     , a.commission_status_time
     , a.attr_fixedgstspeedtypekey
     , a.attr_fixedspeedtypekey
     , a.voucheronly
     , a.BundleName
     , a.sum_commission_fee_amount      
     , a.sum_commission_tax_amount      
     
from parms.silver_job_sit_dws_fixed_commission_rws_tmp2 a

where (a.sum_NumOfPaxReal = 0 or a.sum_NumOfPaxReal is null) union all
select a.order_no
     , a.offer_no
     , a.product_basic_price
     , sum(a.sum_product_qty)                as sum_product_qty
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
     , sum(a.ticket_price)                   as ticket_price
     , a.peoplesoft_ar_account_id
     , a.peoplesoft_ewallet_id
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
     , sum(a.sum_plu_benefit_voucher_amount) as sum_plu_benefit_voucher_amount 
     , sum(a.sum_plu_benefit_voucher_tax)    as sum_plu_benefit_voucher_tax    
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
     , sum(a.sum_fee_net_amount)             as sum_fee_net_amount
     , sum(a.sum_tax_amount)                 as sum_tax_amount
     , sum(a.ticket_quantity)                as ticket_quantity
     , sum(a.sum_NumOfPaxReal)               as sum_NumOfPaxReal
     , a.fee_id
     , a.commission_type
     , a.commission_status
     , a.commission_status_time
     , a.attr_fixedgstspeedtypekey
     , a.attr_fixedspeedtypekey
     , a.voucheronly
     , a.BundleName
     , sum(a.sum_commission_fee_amount)      as sum_commission_fee_amount
     , sum(a.sum_commission_tax_amount)      as sum_commission_tax_amount
     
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
       , a.voucheronly
       , a.BundleName
       ;

CREATE OR REPLACE TABLE parms.silver_job_sit_dws_fixed_commission_rws_tmp3_1 USING DELTA AS
select a.order_no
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
     , sum(a.sum_product_qty)                                             as sum_product_qty
     , a.rwsreferenceno
     , a.redressBCInPCC
     , concat_ws(',', sort_array(split(concat_ws(',', sort_array(collect_list(a.park))), ';')))     as park
     , concat_ws(',', sort_array(split(concat_ws(',', sort_array(collect_list(a.ParkName))), ';'))) as ParkName
     , a.agegroup
     , a.offer_identifier
     , a.offer_description
     , sum(a.sum_plu_benefit_voucher_amount)                              as sum_offer_benefit_voucher_amount 
     , sum(a.sum_plu_benefit_voucher_tax)                                 as sum_offer_benefit_voucher_tax    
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
     , a.gst_indicator
     , sum(a.sum_fee_net_amount)                                          as sum_fee_net_amount
     , sum(a.sum_tax_amount)                                              as sum_tax_amount
     , a.fee_id
     , a.commission_type
     , a.commission_status
     , a.commission_status_time
     , a.VoucherOnly
     , a.BundleName
     , sum(a.sum_commission_fee_amount)                                   as sum_commission_fee_amount        
     , sum(a.sum_commission_tax_amount)                                   as sum_commission_tax_amount        
     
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
       , a.gst_indicator
       , a.fee_id
       , a.commission_type
       , a.commission_status
       , a.commission_status_time
       , a.VoucherOnly
       , a.BundleName
       
union all

select a.order_no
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
     , sum(a.sum_product_qty)                as sum_product_qty
     , a.rwsreferenceno
     , a.redressBCInPCC
     , a.park
     , a.ParkName
     , a.agegroup
     , a.offer_identifier
     , a.offer_description
     , sum(a.sum_plu_benefit_voucher_amount) as sum_offer_benefit_voucher_amount 
     , sum(a.sum_plu_benefit_voucher_tax)    as sum_offer_benefit_voucher_tax    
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
     , a.gst_indicator
     , sum(a.sum_fee_net_amount)             as sum_fee_net_amount
     , sum(a.sum_tax_amount)                 as sum_tax_amount
     , a.fee_id
     , a.commission_type
     , a.commission_status
     , a.commission_status_time
     , a.VoucherOnly
     , a.BundleName
     , sum(a.sum_commission_fee_amount)      as sum_commission_fee_amount        
     , sum(a.sum_commission_tax_amount)      as sum_commission_tax_amount        
     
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
