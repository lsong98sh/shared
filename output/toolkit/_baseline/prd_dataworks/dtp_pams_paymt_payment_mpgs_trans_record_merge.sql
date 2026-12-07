--MaxCompute_SQL
--********************************************************************--
--Subject: Which data domain or business scenario the data belongs to. Such as transaction domain and operation data report.
--Function Description: description of the data record, such as what the data is, statistical granularity, etc.
--Creator: Dataphin Super Admin(PRDTPAPPADM1@rws)
--Created Time: 2022-09-16 16:42:03
--Modified Time	     Modified by	Comment
--yyyymmdd           	name	    comment
--********************************************************************--

insert
overwrite table rws_pams_report_prd.dtp_pams_paymt_payment_mpgs_trans_record partition(ds)
select *
from rws_pams_report_prd.dtp_pams_paymt_payment_mpgs_trans_record
where ds <> -1
  and id <> 355049;