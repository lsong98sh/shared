-- ---------------------------------------------------------------------------
-- key      : S005
-- job      : pams_generate_attractions_pre_tables_2.2.1
-- layer    : silver
-- variant  : new
-- target(s): parms.silver_job_sit_dws_attractions_sales_report_rws_tmp0, parms.silver_job_sit_dws_attractions_sales_report_rws_tmp, parms.silver_job_sit_dws_attractions_sales_report_rws_tmp2, parms.silver_job_sit_dws_attractions_sales_report_rws_tmp3, parms.silver_job_sit_dws_attractions_sales_report_rws_tmp4, parms.silver_job_sit_dws_attractions_sales_report_rws_tmp5
-- baseline : dataworks-new/_parse/code/pams_generate_attractions_pre_tables_2.2.1.txt
-- ds       : removed  (原 ds='100031' 分区过滤已全部剥离)
-- rewrites : {'dropped_ddl': 6, 'pipes': 0, 'decode': 4, 'decode_left': 0, 'wm_concat': 0, 'decimal': 0, 'hints': 0, 'nvl': 19, 'datefunc': 0, 'trunc': 0, 'star': 0}
-- ---------------------------------------------------------------------------
-- 列名对齐 : silver_job_sit_dws_attractions_sales_report_rws_tmp0: 85 列 1:1; silver_job_sit_dws_attractions_sales_report_rws_tmp: 87 列 1:1; silver_job_sit_dws_attractions_sales_report_rws_tmp2: 11 列 1:1; silver_job_sit_dws_attractions_sales_report_rws_tmp3: 8 列 1:1; silver_job_sit_dws_attractions_sales_report_rws_tmp4: 93 列 1:1; silver_job_sit_dws_attractions_sales_report_rws_tmp5: 81 列 1:1
CREATE OR REPLACE TABLE parms.silver_job_sit_dws_attractions_sales_report_rws_tmp0 USING DELTA AS
select
  a.order_no AS `order_no`,
  a.offer_id AS `offer_id`,
  a.offer_no AS `offer_no`,
  a.offer_price AS `offer_price`,
  a.relation_order_no AS `relation_order_no`,
  a.origin_price AS `origin_price`,
  a.product_qty AS `product_qty`,
  a.benefit_voucher_amount AS `benefit_voucher_amount`,
  a.benefit_voucher_tax AS `benefit_voucher_tax`,
  a.VisualId AS `visualid`,
  substr(a.inure_time,1,10) AS `inure_time`,
  a.trans_type AS `trans_type`,
  a.trans_channel AS `trans_channel`,
  a.trans_status AS `trans_status`,
  a.comments AS `comments`,
  a.trans_time AS `trans_time`,
  a.trans_fee AS `trans_fee`,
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
  case when a.PackageSpec is not null
                then 'Y'
              else 'N'
              end AS `package_flag`,
  a.park AS `park`,
  a.ParkName AS `parkname`,
  a.sessiontime AS `sessiontime`,
  a.ValidFrom AS `validfrom`,
  a.VisitDate AS `visitdate`,
  a.NumOfPax AS `numofpax`,
  a.NumOfPaxReal AS `numofpaxreal`,
  a.Quantity AS `quantity`,
  CASE WHEN a.agegroup = 'Child' THEN 'CH' WHEN a.agegroup = 'Adult' THEN 'AD' WHEN a.agegroup = 'Senior' THEN 'SN' ELSE a.agegroup END AS `agegroup`,
  a.Admission AS `admission`,
  coalesce(a.TicketType,a.item_name) AS `tickettype`,
  case when a.PackageSpec is not null
                then a.item_name
              else ''
              end AS `pkg_tickettype`,
  a.offer_identifier AS `offer_identifier`,
  a.offer_description AS `offer_description`,
  a.DICT_NAME_category_name AS `dict_name_category_name`,
  a.DICT_NAME_customer_group_name AS `dict_name_customer_group_name`,
  a.DICT_NAME_ta_market_name AS `dict_name_ta_market_name`,
  a.ORDER_SOURCE_CHANNEL AS `order_source_channel`,
  a.AttractionGroupType AS `attractiongrouptype`,
  a.VoucherOnly AS `voucheronly`,
  a.BundleName AS `bundlename`,
  a.transaction_id AS `transaction_id`,
  a.account_book_type AS `account_book_type`,
  a.account_book_id AS `account_book_id`,
  case when a.ORDER_SOURCE_CHANNEL = 'OTA'
                then a.external_order_no
             when a.ORDER_SOURCE_CHANNEL = 'Pams' or a.trans_channel = 'Pams'
                then a.reference_no
             else ''
             end AS `ta_reference_no`,
  a.filename AS `filename`,
  a.gst_reg_no AS `gst_reg_no`,
  a.product_basic_price AS `product_basic_price`,
  a.fee_net_amount AS `fee_net_amount`,
  a.tax_amount AS `tax_amount`,
  a.offer_qty AS `offer_qty`,
  a.content_value AS `content_value`,
  a.delivery_mode AS `delivery_mode`,
  a.create_by_role_name_list AS `create_by_role_name_list`,
  a.approve_by_role_name_list AS `approve_by_role_name_list`,
  a.payment_reference_id AS `payment_reference_id`,
  b.fee_id AS `fee_id`,
  b.commission_fee_amount AS `commission_fee_amount`,
  b.commission_tax_amount AS `commission_tax_amount`,
  b.attendance_number AS `attendance_number`,
  b.commission_type AS `commission_type`,
  b.commission_status AS `commission_status`,
  b.commission_status_time AS `commission_status_time`,
  case when c.tran_type = 'BOOKING_ORDER'
                then a.RwsReferenceNo
              when c.tran_type in ('OFFLINE_TOPUP', 'ONLINE_TOPUP')
                then a.order_no
              when c.tran_type = 'REFUND'
                then a.relation_order_no
              else ''
              end AS `invoice_no`,
  a.product_No AS `product_no`
from    parms.silver_job_sit_fct_trans_sub_order_product_di a
left outer join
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
                    ,attendance_number
                    ,FixedGstSpeedTypeKey
                    ,Fixedspeedtypekey
            from    parms.silver_job_sit_fct_agent_commission_fee_commodity_di
            where   commission_type = 'Fixed'
            and     commission_status = 'Fixed_Complete' ) b
on      a.order_no = b.order_no
and     a.VisualId = b.commodity_inst_id
and     a.plucode = b.commodity_spec_id












left outer join
        (
            select  REFERENCE_NO
                    ,tran_type
            from    (
                        select  REFERENCE_NO
                                ,tran_type
                                ,ROW_NUMBER() OVER(PARTITION BY REFERENCE_NO
                                                    ORDER BY case when tran_type = 'BOOKING_ORDER' 
                                                                    then 1  
                                                                  when tran_type = 'REFUND' 
                                                                    then 2 
                                                                  else 3 end asc
                                                    ) RM 
                                    from    parms.silver_job_sit_dtp_pams_agent_account_book_flow a
                                    where   tran_type in ('BOOKING_ORDER','OFFLINE_TOPUP', 'ONLINE_TOPUP','REFUND') ) t where rm = 1
        ) c
on      a.order_no = c.REFERENCE_NO        

where   a.trans_type = 'booking'
and     a.product_type = 'Attraction'

and     a.trans_status in ('Cancelled','ArchiveFailed','Confirmed','Archiving','Complete') 
and     a.trans_channel = 'Pams' union all
select
  a.order_no AS `order_no`,
  a.offer_id AS `offer_id`,
  a.offer_no AS `offer_no`,
  a.offer_price AS `offer_price`,
  a.relation_order_no AS `relation_order_no`,
  a.origin_price AS `origin_price`,
  a.product_qty AS `product_qty`,
  a.benefit_voucher_amount AS `benefit_voucher_amount`,
  a.benefit_voucher_tax AS `benefit_voucher_tax`,
  a.VisualId AS `visualid`,
  substr(a.inure_time,1,10) AS `inure_time`,
  a.trans_type AS `trans_type`,
  a.trans_channel AS `trans_channel`,
  a.trans_status AS `trans_status`,
  a.comments AS `comments`,
  a.trans_time AS `trans_time`,
  a.trans_fee AS `trans_fee`,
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
  case when a.PackageSpec is not null
                then 'Y'
              else 'N'
              end AS `package_flag`,
  a.park AS `park`,
  a.ParkName AS `parkname`,
  a.sessiontime AS `sessiontime`,
  a.ValidFrom AS `validfrom`,
  a.VisitDate AS `visitdate`,
  a.NumOfPax AS `numofpax`,
  a.NumOfPaxReal AS `numofpaxreal`,
  a.Quantity AS `quantity`,
  CASE WHEN a.agegroup = 'Child' THEN 'CH' WHEN a.agegroup = 'Adult' THEN 'AD' WHEN a.agegroup = 'Senior' THEN 'SN' ELSE a.agegroup END AS `agegroup`,
  a.Admission AS `admission`,
  coalesce(a.TicketType,a.item_name) AS `tickettype`,
  case when a.PackageSpec is not null
                then a.item_name
              else ''
              end AS `pkg_tickettype`,
  a.offer_identifier AS `offer_identifier`,
  a.offer_description AS `offer_description`,
  a.DICT_NAME_category_name AS `dict_name_category_name`,
  a.DICT_NAME_customer_group_name AS `dict_name_customer_group_name`,
  a.DICT_NAME_ta_market_name AS `dict_name_ta_market_name`,
  a.ORDER_SOURCE_CHANNEL AS `order_source_channel`,
  a.AttractionGroupType AS `attractiongrouptype`,
  a.VoucherOnly AS `voucheronly`,
  a.BundleName AS `bundlename`,
  a.transaction_id AS `transaction_id`,
  a.account_book_type AS `account_book_type`,
  a.account_book_id AS `account_book_id`,
  case when a.ORDER_SOURCE_CHANNEL = 'OTA'
                then a.external_order_no
             when a.ORDER_SOURCE_CHANNEL = 'Pams' or a.trans_channel = 'Pams'
                then a.reference_no
             else ''
             end AS `ta_reference_no`,
  a.filename AS `filename`,
  a.gst_reg_no AS `gst_reg_no`,
  a.product_basic_price AS `product_basic_price`,
  a.fee_net_amount AS `fee_net_amount`,
  a.tax_amount AS `tax_amount`,
  a.offer_qty AS `offer_qty`,
  a.content_value AS `content_value`,
  a.delivery_mode AS `delivery_mode`,
  a.create_by_role_name_list AS `create_by_role_name_list`,
  a.approve_by_role_name_list AS `approve_by_role_name_list`,
  a.payment_reference_id AS `payment_reference_id`,
  b.fee_id AS `fee_id`,
  b.commission_fee_amount AS `commission_fee_amount`,
  b.commission_tax_amount AS `commission_tax_amount`,
  b.attendance_number AS `attendance_number`,
  b.commission_type AS `commission_type`,
  b.commission_status AS `commission_status`,
  b.commission_status_time AS `commission_status_time`,
  case when c.tran_type = 'BOOKING_ORDER'
                then a.RwsReferenceNo
              when c.tran_type in ('OFFLINE_TOPUP', 'ONLINE_TOPUP')
                then a.order_no
              when c.tran_type = 'REFUND'
                then a.relation_order_no
              else ''
              end AS `invoice_no`,
  a.product_No AS `product_no`
from    parms.silver_job_sit_fct_trans_sub_order_product_di a
left outer join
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
                    ,attendance_number
                    ,FixedGstSpeedTypeKey
                    ,Fixedspeedtypekey
            from    parms.silver_job_sit_fct_agent_commission_fee_commodity_di
            where   commission_type = 'Fixed'
            and     commission_status = 'Fixed_Refund' ) b
on      a.relation_order_no = b.order_no    
and     a.VisualId = b.commodity_inst_id
and     a.plucode = b.commodity_spec_id

left outer join
        (
            select  REFERENCE_NO
                    ,tran_type
            from    (
                        select  REFERENCE_NO
                                ,tran_type
                                ,ROW_NUMBER() OVER(PARTITION BY REFERENCE_NO
                                                    ORDER BY case when tran_type = 'BOOKING_ORDER' 
                                                                    then 1  
                                                                  when tran_type = 'REFUND' 
                                                                    then 2 
                                                                  else 3 end asc
                                                    ) RM 
                                    from    parms.silver_job_sit_dtp_pams_agent_account_book_flow a
                                    where   tran_type in ('BOOKING_ORDER','OFFLINE_TOPUP', 'ONLINE_TOPUP','REFUND') ) t where rm = 1
        ) c
on      a.order_no = c.REFERENCE_NO 

where   a.trans_type = 'refund'
and     a.product_type = 'Attraction'

and     a.trans_status in ('Cancelled','ArchiveFailed','Confirmed','Archiving','Complete')
and     a.trans_channel = 'Pams' union all
select
  a.order_no AS `order_no`,
  a.offer_id AS `offer_id`,
  a.offer_no AS `offer_no`,
  a.offer_price AS `offer_price`,
  a.relation_order_no AS `relation_order_no`,
  a.origin_price AS `origin_price`,
  a.product_qty AS `product_qty`,
  a.benefit_voucher_amount AS `benefit_voucher_amount`,
  a.benefit_voucher_tax AS `benefit_voucher_tax`,
  a.VisualId AS `visualid`,
  substr(a.inure_time,1,10) AS `inure_time`,
  a.trans_type AS `trans_type`,
  a.trans_channel AS `trans_channel`,
  a.trans_status AS `trans_status`,
  a.comments AS `comments`,
  a.trans_time AS `trans_time`,
  a.trans_fee AS `trans_fee`,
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
  case when a.PackageSpec is not null
                then 'Y'
              else 'N'
              end AS `package_flag`,
  a.park AS `park`,
  a.ParkName AS `parkname`,
  a.sessiontime AS `sessiontime`,
  a.ValidFrom AS `validfrom`,
  a.VisitDate AS `visitdate`,
  a.NumOfPax AS `numofpax`,
  a.NumOfPaxReal AS `numofpaxreal`,
  a.Quantity AS `quantity`,
  CASE WHEN a.agegroup = 'Child' THEN 'CH' WHEN a.agegroup = 'Adult' THEN 'AD' WHEN a.agegroup = 'Senior' THEN 'SN' ELSE a.agegroup END AS `agegroup`,
  a.Admission AS `admission`,
  coalesce(a.TicketType,a.item_name) AS `tickettype`,
  case when a.PackageSpec is not null
                then a.item_name
              else ''
              end AS `pkg_tickettype`,
  a.offer_identifier AS `offer_identifier`,
  a.offer_description AS `offer_description`,
  a.DICT_NAME_category_name AS `dict_name_category_name`,
  a.DICT_NAME_customer_group_name AS `dict_name_customer_group_name`,
  a.DICT_NAME_ta_market_name AS `dict_name_ta_market_name`,
  a.ORDER_SOURCE_CHANNEL AS `order_source_channel`,
  a.AttractionGroupType AS `attractiongrouptype`,
  a.VoucherOnly AS `voucheronly`,
  a.BundleName AS `bundlename`,
  a.transaction_id AS `transaction_id`,
  a.account_book_type AS `account_book_type`,
  a.account_book_id AS `account_book_id`,
  case when a.ORDER_SOURCE_CHANNEL = 'OTA'
                then a.external_order_no
             when a.ORDER_SOURCE_CHANNEL = 'Pams' or a.trans_channel = 'Pams'
                then a.reference_no
             else ''
             end AS `ta_reference_no`,
  a.filename AS `filename`,
  a.gst_reg_no AS `gst_reg_no`,
  a.product_basic_price AS `product_basic_price`,
  a.fee_net_amount AS `fee_net_amount`,
  a.tax_amount AS `tax_amount`,
  a.offer_qty AS `offer_qty`,
  a.content_value AS `content_value`,
  a.delivery_mode AS `delivery_mode`,
  a.create_by_role_name_list AS `create_by_role_name_list`,
  a.approve_by_role_name_list AS `approve_by_role_name_list`,
  a.payment_reference_id AS `payment_reference_id`,
  b.fee_id AS `fee_id`,
  b.commission_fee_amount AS `commission_fee_amount`,
  b.commission_tax_amount AS `commission_tax_amount`,
  b.attendance_number AS `attendance_number`,
  b.commission_type AS `commission_type`,
  b.commission_status AS `commission_status`,
  b.commission_status_time AS `commission_status_time`,
  case when c.tran_type = 'BOOKING_ORDER'
                then a.RwsReferenceNo
              when c.tran_type in ('OFFLINE_TOPUP', 'ONLINE_TOPUP')
                then a.order_no
              when c.tran_type = 'REFUND'
                then a.relation_order_no
              else ''
              end AS `invoice_no`,
  a.product_No AS `product_no`
from    parms.silver_job_sit_fct_trans_sub_order_product_di a
left outer join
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
                    ,attendance_number
                    ,FixedGstSpeedTypeKey
                    ,Fixedspeedtypekey
            from    parms.silver_job_sit_fct_agent_commission_fee_commodity_di
            where   commission_type = 'Fixed'
            and     commission_status = 'Fixed_Complete' ) b
on      a.relation_order_no = b.order_no    
and     a.VisualId = b.commodity_inst_id
and     a.plucode = b.commodity_spec_id

left outer join
        (
            select  REFERENCE_NO
                    ,tran_type
            from    (
                        select  REFERENCE_NO
                                ,tran_type
                                ,ROW_NUMBER() OVER(PARTITION BY REFERENCE_NO
                                                    ORDER BY case when tran_type = 'BOOKING_ORDER' 
                                                                    then 1  
                                                                  when tran_type = 'REFUND' 
                                                                    then 2 
                                                                  else 3 end asc
                                                    ) RM 
                                    from    parms.silver_job_sit_dtp_pams_agent_account_book_flow a
                                    where   tran_type in ('BOOKING_ORDER','OFFLINE_TOPUP', 'ONLINE_TOPUP','REFUND') ) t where rm = 1
        ) c
on      a.order_no = c.REFERENCE_NO

where   a.trans_type in ('revalidation','return revalidation')
and     a.product_type = 'Attraction'

and     a.trans_status in ('Cancelled','ArchiveFailed','Confirmed','Archiving','Complete')
and     a.trans_channel = 'Pams' ;

CREATE OR REPLACE TABLE parms.silver_job_sit_dws_attractions_sales_report_rws_tmp USING DELTA AS
select
  a.order_no AS `order_no`,
  a.offer_id AS `offer_id`,
  a.offer_no AS `offer_no`,
  a.offer_price AS `offer_price`,
  a.relation_order_no AS `relation_order_no`,
  a.origin_price AS `origin_price`,
  a.product_qty AS `product_qty`,
  a.benefit_voucher_amount AS `benefit_voucher_amount`,
  a.benefit_voucher_tax AS `benefit_voucher_tax`,
  a.VisualId AS `visualid`,
  a.inure_time AS `inure_time`,
  a.trans_type AS `trans_type`,
  a.trans_channel AS `trans_channel`,
  a.trans_status AS `trans_status`,
  a.comments AS `comments`,
  a.trans_time AS `trans_time`,
  a.trans_fee AS `trans_fee`,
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
  a.Package_Flag AS `package_flag`,
  a.park AS `park`,
  a.ParkName AS `parkname`,
  a.sessiontime AS `sessiontime`,
  a.ValidFrom AS `validfrom`,
  a.VisitDate AS `visitdate`,
  a.NumOfPax AS `numofpax`,
  a.NumOfPaxReal AS `numofpaxreal`,
  a.Quantity AS `quantity`,
  a.agegroup AS `agegroup`,
  a.Admission AS `admission`,
  a.TicketType AS `tickettype`,
  a.pkg_TicketType AS `pkg_tickettype`,
  case when a.TicketType in ('Voucher','Others') and a.VoucherOnly = 'No'
                then null
              when coalesce(a.NumOfPaxReal,0) > 0
                then g.calcu_offer_qty
              when a.AttractionGroupType in ('Multiple','Single') and a.NumOfPaxReal is null
                then d.calcu_offer_qty
              else c.calcu_offer_qty
              end AS `calcu_offer_qty`,
  case when a.TicketType in ('Voucher','Others') and a.VoucherOnly = 'No'
                then null
              else a.offer_price
              end AS `calcu_offer_unit_price`,
  a.offer_identifier AS `offer_identifier`,
  a.offer_description AS `offer_description`,
  a.DICT_NAME_category_name AS `dict_name_category_name`,
  a.DICT_NAME_customer_group_name AS `dict_name_customer_group_name`,
  a.DICT_NAME_ta_market_name AS `dict_name_ta_market_name`,
  a.ORDER_SOURCE_CHANNEL AS `order_source_channel`,
  a.AttractionGroupType AS `attractiongrouptype`,
  a.VoucherOnly AS `voucheronly`,
  a.BundleName AS `bundlename`,
  a.transaction_id AS `transaction_id`,
  a.account_book_type AS `account_book_type`,
  a.account_book_id AS `account_book_id`,
  a.ta_reference_no AS `ta_reference_no`,
  a.filename AS `filename`,
  a.gst_reg_no AS `gst_reg_no`,
  a.product_basic_price AS `product_basic_price`,
  a.fee_net_amount AS `fee_net_amount`,
  a.tax_amount AS `tax_amount`,
  a.offer_qty AS `offer_qty`,
  a.content_value AS `content_value`,
  a.delivery_mode AS `delivery_mode`,
  a.create_by_role_name_list AS `create_by_role_name_list`,
  a.approve_by_role_name_list AS `approve_by_role_name_list`,
  a.payment_reference_id AS `payment_reference_id`,
  a.fee_id AS `fee_id`,
  a.commission_fee_amount AS `commission_fee_amount`,
  a.commission_tax_amount AS `commission_tax_amount`,
  a.attendance_number AS `attendance_number`,
  a.commission_type AS `commission_type`,
  a.commission_status AS `commission_status`,
  a.commission_status_time AS `commission_status_time`,
  a.invoice_no AS `invoice_no`,
  a.product_No AS `product_no`
from    parms.silver_job_sit_dws_attractions_sales_report_rws_tmp0 a
left outer join
        parms.silver_job_sit_dws_calculate_offer_qty_price_tmp c
on      a.order_no = c.order_no
and     a.offer_no = c.offer_no left outer join
        parms.silver_job_sit_dws_calculate_offer_qty_price_tmp2 d
on      a.order_no = d.order_no
and     a.offer_no = d.offer_no
and     a.plucode = d.plucode
and     a.offer_price = d.offer_price
and     a.validfrom = d.validfrom left outer join
        parms.silver_job_sit_dws_calculate_offer_qty_price_tmp3 g
on      a.order_no = g.order_no
and     a.offer_no = g.offer_no
and     a.plucode = g.plucode
and     a.visualid = g.visualid ;

CREATE OR REPLACE TABLE parms.silver_job_sit_dws_attractions_sales_report_rws_tmp2 USING DELTA AS
select
  a.order_no AS `order_no`,
  a.offer_id AS `offer_id`,
  a.offer_no AS `offer_no`,
  a.offer_name AS `offer_name`,
  a.offer_qty AS `offer_qty`,
  sum(a.fee_net_amount) AS `offer_price`,
  sum(a.fee_net_amount)/a.offer_qty AS `offer_unit_price`,
  sum(a.fee_net_amount) AS `sum_fee_net_amount`,
  sum(a.tax_amount) AS `sum_tax_amount`,
  sum(a.commission_fee_amount) AS `sum_commission_fee_amount`,
  sum(a.commission_tax_amount) AS `sum_commission_tax_amount`
from    parms.silver_job_sit_dws_attractions_sales_report_rws_tmp a
group by
        a.order_no
        ,a.offer_id
        ,a.offer_no
        ,a.offer_name
        ,a.offer_qty
        ;

CREATE OR REPLACE TABLE parms.silver_job_sit_dws_attractions_sales_report_rws_tmp3 USING DELTA AS
select
  a.order_no AS `order_no`,
  a.offer_no AS `offer_no`,
  a.offer_unit_price AS `offer_unit_price`,
  sum(a.offer_qty) AS `offer_qty`,
  sum(a.sum_fee_net_amount) AS `offer_fee_net_amount`,
  sum(a.sum_tax_amount) AS `offer_tax_amount`,
  sum(a.sum_commission_fee_amount) AS `offer_commission_fee_amount`,
  sum(a.sum_commission_tax_amount) AS `offer_commission_tax_amount`
from    parms.silver_job_sit_dws_attractions_sales_report_rws_tmp2 a
group by
        a.order_no
        ,a.offer_no
        ,a.offer_unit_price
        ;

CREATE OR REPLACE TABLE parms.silver_job_sit_dws_attractions_sales_report_rws_tmp4 USING DELTA AS
select
  a.order_no AS `order_no`,
  a.offer_id AS `offer_id`,
  a.offer_no AS `offer_no`,
  a.origin_price AS `origin_price`,
  a.product_qty AS `product_qty`,
  a.benefit_voucher_amount AS `benefit_voucher_amount`,
  a.benefit_voucher_tax AS `benefit_voucher_tax`,
  a.VisualId AS `visualid`,
  substr(a.inure_time,1,10) AS `inure_time`,
  a.trans_type AS `trans_type`,
  a.trans_channel AS `trans_channel`,
  a.trans_status AS `trans_status`,
  a.comments AS `comments`,
  a.trans_time AS `trans_time`,
  a.trans_fee AS `trans_fee`,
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
  a.peoplesoft_ar_account_id AS `peoplesoft_ar_account_id`,
  a.agent_ta_mapping_ta_id AS `agent_ta_mapping_ta_id`,
  a.ta_id AS `ta_id`,
  a.market AS `market`,
  a.sales_person AS `sales_person`,
  a.company_name AS `company_name`,
  a.customer_group AS `customer_group`,
  a.category AS `category`,
  case when a.category in (10, 30, 20)
                then 'Y'
              else 'N'
              end AS `commission_model`,
  a.galaxy_customer_id AS `galaxy_customer_id`,
  a.plucode AS `plucode`,
  a.rwsreferenceno AS `rwsreferenceno`,
  a.pludescription AS `pludescription`,
  a.Package_Flag AS `package_flag`,
  a.park AS `park`,
  a.ParkName AS `parkname`,
  a.sessiontime AS `sessiontime`,
  a.ValidFrom AS `validfrom`,
  a.NumOfPax AS `numofpax`,
  a.NumOfPaxReal AS `numofpaxreal`,
  a.Quantity AS `quantity`,
  case when coalesce(a.NumOfPaxReal,0) > 0 and coalesce(a.attendance_number,0) > 0 
                then a.NumOfPaxReal
              when coalesce(a.NumOfPaxReal,0) > 0 and coalesce(a.attendance_number,0) = 0 
                then 0
              when a.Package_Flag = 'Y' 
                
                
                then coalesce(a.attendance_number,0)
              when a.Package_Flag = 'N' and coalesce(a.NumOfPaxReal,0) = 0  
                then coalesce(a.attendance_number,0)
              else coalesce(a.attendance_number,0)
              end AS `quantity_used`,
  CASE WHEN a.agegroup = 'Child' THEN 'CH' WHEN a.agegroup = 'Adult' THEN 'AD' WHEN a.agegroup = 'Senior' THEN 'SN' ELSE a.agegroup END AS `agegroup`,
  e.Day_Admission AS `day_admission`,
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
  a.transaction_id AS `transaction_id`,
  a.account_book_type AS `account_book_type`,
  a.account_book_id AS `account_book_id`,
  a.ta_reference_no AS `ta_reference_no`,
  a.filename AS `filename`,
  case when a.gst_reg_no is null or a.gst_reg_no = ''
                then 'N'
              else 'Y'
              end AS `gst_indicator`,
  a.product_basic_price AS `product_basic_price`,
  a.fee_net_amount AS `fee_net_amount`,
  a.tax_amount AS `tax_amount`,
  a.content_value AS `content_value`,
  a.delivery_mode AS `delivery_mode`,
  a.create_by_role_name_list AS `create_by_role_name_list`,
  a.approve_by_role_name_list AS `approve_by_role_name_list`,
  a.payment_reference_id AS `payment_reference_id`,
  a.invoice_no AS `invoice_no`,
  a.fee_id AS `fee_id`,
  a.commission_fee_amount AS `commission_fee_amount`,
  a.commission_tax_amount AS `commission_tax_amount`,
  a.attendance_number AS `attendance_number`,
  a.commission_type AS `commission_type`,
  a.commission_status AS `commission_status`,
  a.commission_status_time AS `commission_status_time`,
  d.card_type AS `card_type`,
  b.offer_price AS `offer_price`,
  b.offer_unit_price AS `offer_unit_price`,
  c.offer_qty AS `offer_qty`,
  c.offer_fee_net_amount AS `offer_fee_net_amount`,
  c.offer_tax_amount AS `offer_tax_amount`,
  c.offer_commission_fee_amount AS `offer_commission_fee_amount`,
  c.offer_commission_tax_amount AS `offer_commission_tax_amount`,
  a.product_no AS `product_no`
from    parms.silver_job_sit_dws_attractions_sales_report_rws_tmp a
inner join
        parms.silver_job_sit_dws_attractions_sales_report_rws_tmp2 b
on		a.order_no = b.order_no
and     a.offer_id = b.offer_id
and     a.offer_no = b.offer_no
and     a.offer_name = b.offer_name
and     a.offer_qty = b.offer_qty inner join
        parms.silver_job_sit_dws_attractions_sales_report_rws_tmp3 c
on		a.order_no = c.order_no
and     a.offer_no = c.offer_no
and     b.offer_unit_price = c.offer_unit_price left outer join
        (
     
             select  
                 distinct
                     a.external_order_no
                     ,c.card_type
             from    bme.bronze_raw_payment_payment_order a
             inner join
                     bme.bronze_raw_payment_payment_sub_order b
             on      a.id = b.payment_order_id inner join
                     bme.bronze_raw_payment_payment_gateway_config c
             on      b.payment_gateway_id = c.id ) d
on      a.order_no = d.external_order_no
left outer join
        parms.silver_job_sit_dtp_pams_mapping_ticket_type_admission e
on		coalesce(a.Admission,a.TicketType) = e.Ticket_type ;

CREATE OR REPLACE TABLE parms.silver_job_sit_dws_attractions_sales_report_rws_tmp5 USING DELTA AS
select
  a.order_no AS `order_no`,
  a.offer_no AS `offer_no`,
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
  a.product_basic_price AS `product_basic_price`,
  a.calcu_offer_qty AS `calcu_offer_qty`,
  a.calcu_offer_unit_price AS `calcu_offer_unit_price`,
  sum(a.product_qty) AS `sum_product_qty`,
  a.fee_net_amount AS `ticket_price`,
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
  sum(coalesce(a.benefit_voucher_amount,0)) AS `sum_plu_benefit_voucher_amount`,
  sum(coalesce(a.benefit_voucher_tax,0)) AS `sum_plu_benefit_voucher_tax`,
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
  sum(a.fee_net_amount) AS `sum_fee_net_amount`,
  sum(a.tax_amount) AS `sum_tax_amount`,
  sum(a.commission_fee_amount) AS `sum_commission_fee_amount`,
  sum(a.commission_tax_amount) AS `sum_commission_tax_amount`,
  coalesce(sum(a.NumOfPaxReal),count(*)) AS `ticket_quantity`,
  sum(a.NumOfPaxReal) AS `sum_numofpaxreal`,
  sum(a.quantity_used) AS `sum_quantity_used`,
  a.product_No AS `product_no`
from    parms.silver_job_sit_dws_attractions_sales_report_rws_tmp4 a
where   (a.AttractionGroupType <> 'Fixed' or a.AttractionGroupType is null )
group by
        a.order_no
        ,a.offer_no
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
        ,a.product_basic_price
        
        ,a.fee_net_amount
        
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
        ,a.offer_unit_price
        
        ,a.offer_fee_net_amount 
        ,a.offer_tax_amount 
        ,a.offer_commission_fee_amount 
        ,a.offer_commission_tax_amount 
        ,a.product_No
        
union all         
select
  a.order_no AS `order_no`,
  a.offer_no AS `offer_no`,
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
  a.product_basic_price AS `product_basic_price`,
  a.calcu_offer_qty AS `calcu_offer_qty`,
  a.calcu_offer_unit_price AS `calcu_offer_unit_price`,
  sum(a.product_qty) AS `sum_product_qty`,
  a.fee_net_amount AS `ticket_price`,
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
  sum(coalesce(a.benefit_voucher_amount,0)) AS `sum_plu_benefit_voucher_amount`,
  sum(coalesce(a.benefit_voucher_tax,0)) AS `sum_plu_benefit_voucher_tax`,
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
  sum(a.fee_net_amount) AS `sum_fee_net_amount`,
  sum(a.tax_amount) AS `sum_tax_amount`,
  sum(a.commission_fee_amount) AS `sum_commission_fee_amount`,
  sum(a.commission_tax_amount) AS `sum_commission_tax_amount`,
  coalesce(sum(a.NumOfPaxReal),count(*)) AS `ticket_quantity`,
  sum(a.NumOfPaxReal) AS `sum_numofpaxreal`,
  sum(a.quantity_used) AS `sum_quantity_used`,
  null AS `product_no`
from    parms.silver_job_sit_dws_attractions_sales_report_rws_tmp4 a
where   a.AttractionGroupType = 'Fixed' 
group by
        a.order_no
        ,a.offer_no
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
        ,a.product_basic_price
        
        ,a.fee_net_amount
        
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
        ,a.offer_unit_price
        
        ,a.offer_fee_net_amount 
        ,a.offer_tax_amount 
        ,a.offer_commission_fee_amount 
        ,a.offer_commission_tax_amount 
        ;
