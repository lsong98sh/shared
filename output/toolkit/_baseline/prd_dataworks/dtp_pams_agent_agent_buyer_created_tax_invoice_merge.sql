--MaxCompute_SQL
--********************************************************************--
--所属主题: 数据属于哪个数据域或业务场景下---如交易域、运营数据报表
--功能描述: 数据记录的描述，如数据是什么、统计粒度等
--创建者: Dataphin Super Admin(PRDTPAPPADM1@rws)
--创建日期: 2022-09-06 15:44:28
--修改日期	修改人	修改内容
--yyyymmdd	name	comment
--********************************************************************--

insert
overwrite table rws_pams_report_prd.dtp_pams_agent_agent_buyer_created_tax_invoice partition(ds)
select *
from rws_pams_report_prd.dtp_pams_agent_agent_buyer_created_tax_invoice
where ds = 100031
  and nvl(status, '-1') <> 'stop';


drop table if exists dtp_pams_agent_agent_buyer_created_tax_invoice_merge;
create table dtp_pams_agent_agent_buyer_created_tax_invoice_merge as
SELECT distinct a1.id,
                a1.filename,
                nvl(substr(reation_no_transaction_date_to, 1, 10), a1.invoice_date) invoice_date,
                a1.ta_id,
                a1.ta_name,
                a1.account_id,
                a1.account_book_id,
                a1.transaction_date_from,
                a1.transaction_date_to,
                a1.status,
                a1.type,
                NVL(a1.relation_no, a3.filename)                                    relation_no,
                a1.created_time,
                a2.reation_no_transaction_date_from,
                a2.reation_no_transaction_date_to,
                a1.invoice_date                                                     raw_invoice_date,
                a1.gst_rate
FROM (SELECT id,
             filename,
             invoice_date,
             ta_id,
             ta_name,
             account_id,
             account_book_id,
             transaction_date_from,
             transaction_date_to,
             status,
             type,
             relation_no,
             created_time,
             gst_rate
      FROM rws_pams_report_prd.dtp_pams_agent_agent_buyer_created_tax_invoice
      WHERE ds <> -1) a1
         left join (select distinct a.ta_id,
                                    a.account_id,
                                    a.account_book_id,
                                    a.status,
                                    a.type,
                                    a.relation_no,
                                    b.transaction_date_from reation_no_transaction_date_from,
                                    b.transaction_date_to   reation_no_transaction_date_to
                    from (SELECT distinct ta_id,
                                          ta_name,
                                          account_id,
                                          account_book_id,
                                          status,
                                          type,
                                          relation_no
                          FROM rws_pams_report_prd.dtp_pams_agent_agent_buyer_created_tax_invoice
                          WHERE type in ('normal', 'rollback')
                            and status = 'complete'
                            and (
                              relation_no is not null
                                  or length(relation_no) > 0
                              )
                            and ds <> -1) a
                             inner join (select filename,
                                                ta_Id,
                                                account_id,
                                                account_book_id,
                                                transaction_date_from,
                                                transaction_date_to
                                         from rws_pams_report_prd.dtp_pams_agent_agent_buyer_created_tax_invoice
                                         where ds <> -1) b on a.relation_no = b.filename
                        and a.ta_id = b.ta_id
                        and a.account_Id = b.account_id
                        and a.account_book_id = b.account_book_id) a2 ON a1.relation_no = a2.relation_no
    AND a1.ta_id = a2.ta_id
    AND a1.account_id = a2.account_id
    AND a1.account_book_id = a2.account_book_id
         LEFT JOIN
     (SELECT distinct filename,
                      relation_no
      FROM rws_pams_report_prd.dtp_pams_agent_agent_buyer_created_tax_invoice
      WHERE type = 'normal'
        and status = 'complete'
        and (
          relation_no is not null
              or length(relation_no) > 0
          )
        and ds <> -1) a3 on a1.filename = a3.relation_No


