INSERT
OVERWRITE TABLE rws_pams_report_prd.dtp_pams_trans_trans_sub_order_product_spec PARTITION (ds=
${bizdate}
)
SELECT sub_order_prod_spec_id
     , sub_order_prod_id
     , order_no
     , sub_order_no
     , product_no
     , spec_name
     , spec_value
     , trans_month
     , create_time
FROM rws_pams_report_prd.dtp_pams_trans_trans_sub_order_product_spec
WHERE ds = '100031' LIMIT 1;