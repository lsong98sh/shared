--*****************************************
-- pams_generate_ticket_pre_tables_2.1.1
--*****************************************

---ADS, temp table1, 关联两张事实表，其中order_commodity存在booking和refund两种情况，需要关联两次。
drop table if exists rws_pams_report_prd.dws_fixed_commission_rws_tmp0;
create table if not exists rws_pams_report_prd.dws_fixed_commission_rws_tmp0
as
select a.order_no
     , a.sub_order_prod_id
     , a.offer_id
     , a.offer_no
     , a.offer_price
     , a.relation_order_no
     , a.VisualId
     , a.product_basic_price
     , a.product_qty
     , a.benefit_voucher_amount --一张票赠送的Voucher金额之和
     , a.benefit_voucher_tax    --一张票赠送的Voucher的GSt之和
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
     , decode(a.agegroup, 'Child', 'CH', 'Adult', 'AD', 'Senior', 'SN', a.agegroup) as agegroup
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
     , a.ds
from rws_pams_report_prd.fct_trans_sub_order_product_di a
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
      from rws_pams_report_prd.fct_agent_commission_fee_commodity_di
      where commission_type = 'Fixed'
        and commission_status = 'Fixed_Complete'
        and ds = '100031') b
     on a.order_no = b.order_no
         and a.VisualId = b.commodity_inst_id
         and a.plucode = b.commodity_spec_id
where a.trans_type = 'booking'
  and a.trans_status in ('Confirmed', 'Complete')
  and a.trans_channel = 'Pams'
  and a.Fixed_com_flag = 'Y' -- Fixed Com报表只取有配置commission type = 'Fixed'的记录
  and a.ds = '100031'
union all
select a.order_no
     , a.sub_order_prod_id
     , a.offer_id
     , a.offer_no
     , a.offer_price
     , a.relation_order_no
     , a.VisualId
     , a.product_basic_price
     , a.product_qty
     , a.benefit_voucher_amount --一张票赠送的Voucher金额之和
     , a.benefit_voucher_tax    --一张票赠送的Voucher的GSt之和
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
     , decode(a.agegroup, 'Child', 'CH', 'Adult', 'AD', 'Senior', 'SN', a.agegroup) as agegroup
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
     , a.ds
from rws_pams_report_prd.fct_trans_sub_order_product_di a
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
      from rws_pams_report_prd.fct_agent_commission_fee_commodity_di
      where commission_type = 'Fixed'
        and commission_status = 'Fixed_Refund'
        and ds = '100031') b
     on a.relation_order_no = b.order_no
         and a.VisualId = b.commodity_inst_id
         and a.plucode = b.commodity_spec_id

where a.trans_type = 'refund'
  and a.trans_status in ('Confirmed', 'Complete')
  and a.trans_channel = 'Pams'
  and a.Fixed_com_flag = 'Y' -- Fixed Com报表只取有配置commission type = 'Fixed'的记录
  and a.ds = '100031';

drop table if exists rws_pams_report_prd.dws_fixed_commission_rws_tmp;
create table if not exists rws_pams_report_prd.dws_fixed_commission_rws_tmp
as
SELECT a1.order_no
     , a1.sub_order_prod_id
     , a1.offer_id
     , a1.offer_no
     , a1.offer_price
     , a1.VisualId
     , a1.product_basic_price
     , a1.product_qty
     , a1.benefit_voucher_amount --一张票赠送的Voucher金额之和
     , a1.benefit_voucher_tax    --一张票赠送的Voucher的GSt之和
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
           WHEN nvl(a1.NumOfPaxReal, 0) > 0 THEN g.calcu_offer_qty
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
     , a1.ds
FROM (SELECT DISTINCT a.order_no
                    , a.sub_order_prod_id
                    , a.offer_id
                    , a.offer_no
                    , a.offer_price
                    , a.VisualId
                    , a.product_basic_price
                    , a.product_qty
                    , a.benefit_voucher_amount --一张票赠送的Voucher金额之和
                    , a.benefit_voucher_tax    --一张票赠送的Voucher的GSt之和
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
                    , a.ds
      FROM (SELECT *
            FROM rws_pams_report_prd.dws_fixed_commission_rws_tmp0
               --WHERE   order_no = 'BME211216002388'
           ) a
               LEFT OUTER JOIN rws_pams_report_prd.dws_calculate_offer_qty_price_tmp c
                               ON a.order_no = c.order_no
                                   AND a.offer_no = c.offer_no
                                   AND c.ds = '100031') a1
         LEFT OUTER JOIN
     (select order_no, offer_No, plucode, ds, sum(nvl(calcu_offer_qty, 0)) calcu_offer_qty
      from rws_pams_report_prd.dws_calculate_offer_qty_price_tmp2
      group by order_no, offer_No, plucode, ds) d
     ON a1.order_no = d.order_no
         AND a1.offer_no = d.offer_no
         AND a1.plucode = d.plucode
         AND d.ds = '100031'
         LEFT OUTER JOIN rws_pams_report_prd.dws_calculate_offer_qty_price_tmp3 g
                         ON a1.order_no = g.order_no
                             AND a1.offer_no = g.offer_no
                             AND a1.plucode = g.plucode
                             AND a1.visualid = g.visualid
                             AND g.ds = '100031'
WHERE a1.ds = '100031';
-------

--temp table2
--对order product按order_no, offer_no, plu,product_basic_price做汇聚
drop table if exists rws_pams_report_prd.dws_fixed_commission_rws_tmp2;
create table if not exists rws_pams_report_prd.dws_fixed_commission_rws_tmp2
as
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
     , a.fee_net_amount                                                             as ticket_price-- modified on 5 Aug 2020 based on the doc.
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
     , sum(nvl(a.benefit_voucher_amount, 0))                                        as sum_plu_benefit_voucher_amount--同个订单中，相同plu的票，赠送的Voucher金额之和
     , sum(nvl(a.benefit_voucher_tax, 0))                                           as sum_plu_benefit_voucher_tax--同个订单中，相同plu的票，赠送的Voucher的GST之和
     , a.TicketType
     , a.park
     , a.ParkName
     , a.sessiontime
     , a.ValidFrom
     , decode(a.agegroup, 'Child', 'CH', 'Adult', 'AD', 'Senior', 'SN', a.agegroup) as agegroup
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
     , nvl(sum(a.NumOfPaxReal), count(*))                                           as ticket_quantity
     , sum(a.NumOfPaxReal)                                                          as sum_NumOfPaxReal
     , sum(commission_fee_amount)                                                   as sum_commission_fee_amount --order_no,plu,offer_no,product_basic_price level,sum
     , sum(commission_tax_amount)                                                   as sum_commission_tax_amount --order_no,plu,offer_no,product_basic_price level,sum
     , a.ds
from rws_pams_report_prd.dws_fixed_commission_rws_tmp a
where a.ds = '100031'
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
       , a.ds;


--temp table3 , for RWS
--规整下字段。因为修改过多遍，后面的代码都是用的tmp3表，为了减少后面代码的变更，这里还是创建tmp3表
drop table if exists rws_pams_report_prd.dws_fixed_commission_rws_tmp3;
create table if not exists rws_pams_report_prd.dws_fixed_commission_rws_tmp3
as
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
     , a.sum_plu_benefit_voucher_amount --同个订单中，相同plu的票，赠送的Voucher金额之和
     , a.sum_plu_benefit_voucher_tax    --同个订单中，相同plu的票，赠送的Voucher的GST之和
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
     , a.sum_commission_fee_amount      --order_no,offer_no,plu,product_basic_price level,sum
     , a.sum_commission_tax_amount      --order_no,offer_no,plu,product_basic_price level,sum
     , a.ds
from rws_pams_report_prd.dws_fixed_commission_rws_tmp2 a

where (a.sum_NumOfPaxReal = 0 or a.sum_NumOfPaxReal is null)
  and a.ds = '100031'
union all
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
     , sum(a.sum_plu_benefit_voucher_amount) as sum_plu_benefit_voucher_amount --同个订单中，相同plu的票，赠送的Voucher金额之和
     , sum(a.sum_plu_benefit_voucher_tax)    as sum_plu_benefit_voucher_tax    --同个订单中，相同plu的票，赠送的Voucher的GST之和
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
     , a.ds
from rws_pams_report_prd.dws_fixed_commission_rws_tmp2 a

where a.sum_NumOfPaxReal > 0
  and a.ds = '100031'
group by a.order_no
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
       , a.ds;


--temp table3_1 , for TA
--基于temp table3再汇总，去掉plu
drop table if exists rws_pams_report_prd.dws_fixed_commission_rws_tmp3_1;
create table if not exists rws_pams_report_prd.dws_fixed_commission_rws_tmp3_1
as
----非Voucher的数据，对于多公园的需要合并park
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
     , concat_ws(',', sort_array(split(wm_concat(';', a.park), ';')))     as park
     , concat_ws(',', sort_array(split(wm_concat(';', a.ParkName), ';'))) as ParkName
     , a.agegroup
     , a.offer_identifier
     , a.offer_description
     , sum(a.sum_plu_benefit_voucher_amount)                              as sum_offer_benefit_voucher_amount --同个订单中，相同offer的票，赠送的Voucher金额之和
     , sum(a.sum_plu_benefit_voucher_tax)                                 as sum_offer_benefit_voucher_tax    --同个订单中，相同offer的票，赠送的Voucher的GST之和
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
     , sum(a.sum_commission_fee_amount)                                   as sum_commission_fee_amount        --order_no,offer_no level,sum
     , sum(a.sum_commission_tax_amount)                                   as sum_commission_tax_amount        --order_no,offer_no level,sum
     , a.ds
from rws_pams_report_prd.dws_fixed_commission_rws_tmp3 a
where --a.TicketType <> 'Voucher'
  --( a.VoucherOnly = 'Yes' or  (a.TicketType not in ('Voucher','Others','MP MARKER') and a.VoucherOnly = 'No') )
    a.TicketType not in ('Voucher', 'Others', 'MP MARKER')
  and a.VoucherOnly = 'No'
  and a.ds = '100031'
group by a.order_no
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
       , a.ds
union all
--Voucher的数据，这里不能合并park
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
     , sum(a.sum_plu_benefit_voucher_amount) as sum_offer_benefit_voucher_amount --同个订单中，相同offer的票，赠送的Voucher金额之和
     , sum(a.sum_plu_benefit_voucher_tax)    as sum_offer_benefit_voucher_tax    --同个订单中，相同offer的票，赠送的Voucher的GST之和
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
     , sum(a.sum_commission_fee_amount)      as sum_commission_fee_amount        --order_no,offer_no level,sum
     , sum(a.sum_commission_tax_amount)      as sum_commission_tax_amount        --order_no,offer_no level,sum
     , a.ds
from rws_pams_report_prd.dws_fixed_commission_rws_tmp3 a
where a.VoucherOnly = 'Yes'
  and a.ds = '100031'
group by a.order_no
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
       , a.ds;


--temp table4
--基于temp3取order_no,offer_no的fixed_commission,和fee_net_amount汇聚
drop table if exists rws_pams_report_prd.dws_fixed_commission_rws_tmp4;
create table if not exists rws_pams_report_prd.dws_fixed_commission_rws_tmp4
as
select t.order_no
     , t.offer_no
     , t.fee_id
     , sum(t.sum_fee_net_amount)        as sum_fee_net_amount        --order_no,offer_no level,sum
     , sum(t.sum_tax_amount)            as sum_tax_amount            --order_no,offer_no level,sum
     , sum(t.sum_commission_fee_amount) as sum_commission_fee_amount--order_no,offer_no level,sum
     , sum(t.sum_commission_tax_amount) as sum_commission_tax_amount --order_no,offer_no level,sum
     , t.ds
from (select order_no
           , offer_no
           , fee_id
           , sum_fee_net_amount
           , sum_tax_amount
           , sum_commission_fee_amount
           , sum_commission_tax_amount
           , ds
      from rws_pams_report_prd.dws_fixed_commission_rws_tmp3
      where ds = '100031') t
group by t.order_no
       , t.offer_no
       , t.fee_id
       , t.ds;

--temp table5
--基于temp3取order_no的payment汇聚
drop table if exists rws_pams_report_prd.dws_fixed_commission_rws_tmp5;
create table if not exists rws_pams_report_prd.dws_fixed_commission_rws_tmp5
as
select t.order_no
     , t.fee_id
     , sum(t.sum_fee_net_amount) as sum_fee_net_amount--order_no level,sum
     , sum(t.sum_tax_amount)     as sum_tax_amount    --order_no level,sum
     , t.ds
from rws_pams_report_prd.dws_fixed_commission_rws_tmp3 t
where t.ds = '100031'
group by t.order_no
       , t.fee_id
       , t.ds;

--temp table6
--基于temp3取order_no,plu的payment汇聚
drop table if exists rws_pams_report_prd.dws_fixed_commission_rws_tmp6;
create table if not exists rws_pams_report_prd.dws_fixed_commission_rws_tmp6
as
select t.order_no
     , t.plucode
     , t.ticket_price
     , t.fee_id
     , sum(t.sum_fee_net_amount) as sum_fee_net_amount
     , sum(t.sum_tax_amount)     as sum_tax_amount
     , t.ds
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
        end as sum_fee_net_amount--order_no,plu level,sum
           , case
                 when t.AttractionGroupType = 'Multiple' and (t.sum_NumOfPaxReal = 0 or t.sum_NumOfPaxReal is null)
                     and t.tickettype <> 'Voucher'
                     then sum(t.sum_tax_amount + t.sum_plu_benefit_voucher_tax)
                 else sum(t.sum_tax_amount)
        end as sum_tax_amount    --order_no,plu level,sum
           , t.ds
      from rws_pams_report_prd.dws_fixed_commission_rws_tmp3 t
      where t.ds = '100031'
      group by t.order_no
             , t.plucode
             , t.ticket_price
             , t.fee_id
             , t.AttractionGroupType
             , t.sum_NumOfPaxReal
             , t.tickettype
             , t.ds) t
group by t.order_no
       , t.plucode
       , t.ticket_price
       , t.fee_id
       , t.ds;

