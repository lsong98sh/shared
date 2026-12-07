-- ---------------------------------------------------------------------------
-- key      : S007
-- job      : pams_generate_finance_system_set
-- layer    : silver
-- variant  : new
-- target(s): IF, IF, IF, IF, IF, IF, IF, parms.silver_job_sit_tmp_fin_system_flow_s1, parms.silver_job_sit_tmp_fin_system_flow_s2, parms.silver_job_sit_tmp_fin_system_flow_s3, parms.silver_job_sit_fct_acct_book_flow_fin_system, parms.silver_job_sit_fct_acct_book_day_fin_system, parms.silver_job_sit_fct_order_fin_system, parms.silver_job_sit_fct_order_sap_invoice_no, parms.silver_job_sit_dws_finance_system_day_hist, parms.silver_job_sit_dws_finance_system_order_hist
-- baseline : dataworks-new/_parse/code/pams_generate_finance_system_set.txt
-- ds       : removed  (原 ds='100031' 分区过滤已全部剥离)
-- rewrites : {'dropped_ddl': 6, 'ddl_kept': 7, 'unmapped_target': 3, 'pipes': 0, 'decode': 0, 'decode_left': 0, 'wm_concat': 0, 'decimal': 0, 'hints': 0, 'nvl': 1, 'datefunc': 7, 'trunc': 0, 'star': 3, 'cte_insert': 3, 'dw_var': 1, 'final_clean': 1}
-- ---------------------------------------------------------------------------
-- 列名对齐 : silver_job_sit_tmp_fin_system_flow_s1: 13 列 1:1; silver_job_sit_tmp_fin_system_flow_s2: 17 列 1:1; silver_job_sit_tmp_fin_system_flow_s3: 19 列 1:1; silver_job_sit_fct_acct_book_flow_fin_system: 17 列 1:1; silver_job_sit_fct_acct_book_day_fin_system: 5 列 1:1; silver_job_sit_fct_order_fin_system: 11 列 1:1
CREATE TABLE IF NOT EXISTS parms.silver_job_sit_dim_report_finance_system_override (
    override_id          BIGINT COMMENT '主键，手工递增',
    scope                STRING COMMENT 'FLOW / DAY / ALL',
    account_book_type    STRING COMMENT 'scope=FLOW 按类匹配时用，可空（空 = 不限）',
    tran_type            STRING COMMENT 'scope=FLOW 按类匹配时用，可空（空 = 不限）',
    account_book_flow_id BIGINT COMMENT 'scope=FLOW 按单条匹配时用，可空',
    system_set           STRING COMMENT 'P / S / PS；PROD_SWITCH 记录为 NULL（不参与匹配）',
    start_time           STRING COMMENT 'yyyy-mm-dd hh:mi:ss，含',
    end_time             STRING COMMENT 'yyyy-mm-dd hh:mi:ss，不含；NULL 表示一直有效',
    status               STRING COMMENT 'ACTIVE / INACTIVE',
    priority             BIGINT COMMENT '同时命中多条时取最大',
    override_tag         STRING COMMENT 'PROD_SWITCH / PSFT_RETIRE / CASE',
    remarks              STRING COMMENT '原因、审批单号',
    created_by           STRING,
    created_time         STRING
)
USING DELTA;

CREATE TABLE IF NOT EXISTS parms.silver_job_sit_fct_acct_book_flow_fin_system (
    account_book_flow_id BIGINT,
    account_book_id      BIGINT,
    account_book_type    STRING,
    tran_type            STRING,
    transaction_id       STRING,
    reference_no         STRING,
    biz_date             STRING,
    finance_system       STRING,
    fin_system_rule      STRING,
    has_psft             STRING,
    has_sap              STRING,
    psft_id              STRING,
    sap_id               STRING,
    psft_id_is_pending   STRING,
    sap_id_is_pending    STRING,
    cc_conflict          STRING,
    override_id          BIGINT
)

USING DELTA;

CREATE TABLE IF NOT EXISTS parms.silver_job_sit_fct_order_fin_system (
    reference_no                  STRING,
    order_trans_date              STRING,
    has_psft                      STRING,
    has_sap                       STRING,
    fin_system_rule               STRING,
    source_flow_rule              STRING,
    source_flow_id                BIGINT,
    source_flow_account_book_type STRING,
    psft_id                       STRING,
    sap_id                        STRING,
    sap_id_is_pending             STRING
)

USING DELTA;

CREATE TABLE IF NOT EXISTS parms.silver_job_sit_fct_acct_book_day_fin_system (
    biz_date            STRING,
    has_psft            STRING,
    has_sap             STRING,
    last_marker_flow_id BIGINT,
    fin_system_rule     STRING
)

USING DELTA;

CREATE TABLE IF NOT EXISTS parms.silver_job_sit_fct_order_sap_invoice_no (
    order_no                       STRING,
    sap_commission_invoice_no_sale STRING,
    sap_commission_invoice_no_cn   STRING,
    sap_fliptopup_invoice_no_sale  STRING,
    sap_fliptopup_invoice_no_cn    STRING,
    extra_no_cnt                   BIGINT
)

USING DELTA;

CREATE TABLE IF NOT EXISTS parms.silver_job_sit_dws_finance_system_day_hist (
    biz_date            STRING,
    has_psft            STRING,
    has_sap             STRING,
    last_marker_flow_id BIGINT,
    fin_system_rule     STRING
)

USING DELTA;

CREATE TABLE IF NOT EXISTS parms.silver_job_sit_dws_finance_system_order_hist (
    reference_no                  STRING,
    order_trans_date              STRING,
    has_psft                      STRING,
    has_sap                       STRING,
    fin_system_rule               STRING,
    source_flow_rule              STRING,
    source_flow_id                BIGINT,
    source_flow_account_book_type STRING,
    psft_id                       STRING,
    sap_id                        STRING,
    sap_id_is_pending             STRING
)

USING DELTA;

CREATE OR REPLACE TABLE parms.silver_job_sit_tmp_fin_system_flow_s1 USING DELTA AS
select
  a.account_book_flow_id AS `flow_id`,
  a.account_book_id AS `account_book_id`,
  a.account_book_type AS `bt`,
  a.tran_type AS `tt`,
  a.transaction_id AS `txn`,
  a.reference_no AS `ref_raw`,
  nullif(trim(a.reference_no), '') AS `ref`,
  a.finance_system AS `fs_raw`,
  nullif(trim(a.finance_system), '') AS `fs`,
  nullif(trim(a.source_account_book_id), '') AS `pid`,
  nullif(trim(a.sap_source_account_book_id), '') AS `sid`,
  substr(cast(a.status_time as string), 1, 10) AS `biz_date`,
  substr(cast(a.create_time as string), 1, 19) AS `ctime`
from parms.silver_job_sit_dtp_pams_agent_account_book_flow a
;

CREATE OR REPLACE TABLE parms.silver_job_sit_tmp_fin_system_flow_s2 USING DELTA AS
select
  t.`flow_id` AS `flow_id`,
  t.`account_book_id` AS `account_book_id`,
  t.`bt` AS `bt`,
  t.`tt` AS `tt`,
  t.`txn` AS `txn`,
  t.`ref_raw` AS `ref_raw`,
  t.`ref` AS `ref`,
  t.`fs_raw` AS `fs_raw`,
  t.`fs` AS `fs`,
  t.`pid` AS `pid`,
  t.`sid` AS `sid`,
  t.`biz_date` AS `biz_date`,
  t.`ctime` AS `ctime`,
  t.`id_sys` AS `id_sys`,
  t.`base_rule` AS `base_rule`,
  t.`is_ra` AS `is_ra`,
  case when t.base_rule = 'MARKER' then t.id_sys end AS `mark_sys`
from (select s.`flow_id`, s.`account_book_id`, s.`bt`, s.`tt`, s.`txn`, s.`ref_raw`, s.`ref`, s.`fs_raw`, s.`fs`, s.`pid`, s.`sid`, s.`biz_date`, s.`ctime`
           , nullif(concat(case when s.pid is not null then 'P' else '' end,
                           case when s.sid is not null then 'S' else '' end), '') as id_sys
           , case
                 
                 when s.tt in ('FLIPTOPUP_KICK_BACK', 'FLIPTOPUP_RETURN')
                     then 'FLIP'
                 
                 
                 when s.tt in ('COMMISSION_KICK_BACK_REDRESSED', 'COMMISSION_KICK_BACK_REVERSAL', 'REFUND_REVERSAL')
                     or (s.tt = 'COMMISSION_KICK_BACK' and s.txn like '%RA')
                     then 'PSFT_FIX'
                 
                 when s.tt = 'OFFLINE_E_WALLET_WITHDRAWAL' and s.txn like '%R' and s.fs is null
                     then 'LEGACY'
                 
                 when s.bt = 'CREDIT_CARD'
                     then 'CC'
                 
                 when s.fs is not null and s.bt in ('E_WALLET', 'AR_CREDIT')
                     then 'MARKER'
                 
                 else 'LEGACY'
             end                                                                   as base_rule
           , case when s.tt = 'COMMISSION_KICK_BACK' and s.txn like '%RA' then 1 else 0 end as is_ra
      from parms.silver_job_sit_tmp_fin_system_flow_s1 s) t;

CREATE OR REPLACE TABLE parms.silver_job_sit_tmp_fin_system_flow_s3 USING DELTA AS
select
  s.`flow_id` AS `flow_id`,
  s.`account_book_id` AS `account_book_id`,
  s.`bt` AS `bt`,
  s.`tt` AS `tt`,
  s.`txn` AS `txn`,
  s.`ref_raw` AS `ref_raw`,
  s.`ref` AS `ref`,
  s.`fs_raw` AS `fs_raw`,
  s.`fs` AS `fs`,
  s.`pid` AS `pid`,
  s.`sid` AS `sid`,
  s.`biz_date` AS `biz_date`,
  s.`ctime` AS `ctime`,
  s.`id_sys` AS `id_sys`,
  s.`base_rule` AS `base_rule`,
  s.`is_ra` AS `is_ra`,
  s.`mark_sys` AS `mark_sys`,
  last_value(s.mark_sys, true) over (order by s.flow_id
                                          rows between unbounded preceding and 1 preceding) AS `prev_mark`,
  first_value(s.mark_sys, true) over (order by s.flow_id
                                           rows between 1 following and unbounded following) AS `next_mark`
from parms.silver_job_sit_tmp_fin_system_flow_s2 s;

CREATE OR REPLACE TABLE parms.silver_job_sit_fct_acct_book_flow_fin_system USING DELTA AS
with



cc_comm as (
    select c.ref
         , c.dir
         , c.id_sys as comm_sys
    from (select x.ref
               , x.dir
               , x.id_sys
               , row_number() over (partition by x.ref, x.dir order by x.is_ra asc, x.flow_id asc) as rn
          from (select ref
                     , case when tt = 'COMMISSION_RETURN' then 'REFUND' else 'BOOKING_ORDER' end as dir
                     , id_sys
                     , is_ra
                     , flow_id
                from parms.silver_job_sit_tmp_fin_system_flow_s2
                where tt in ('COMMISSION_KICK_BACK', 'COMMISSION_KICK_BACK_REDRESSED', 'COMMISSION_RETURN')
                  and fs is not null
                  and bt in ('E_WALLET', 'AR_CREDIT')
                  and id_sys is not null
                  and ref is not null) x) c
    where c.rn = 1
),


ov as (
    select override_id, scope, account_book_type, tran_type, account_book_flow_id, system_set, start_time, end_time, priority
    from parms.silver_job_sit_dim_report_finance_system_override
    where status = 'ACTIVE'
      and scope in ('FLOW', 'ALL')
      and system_set in ('P', 'S', 'PS')
),
ov_hit as (
    select h.flow_id
         , h.override_id
         , h.system_set
    from (select /*+ mapjoin(o) */
                 f.flow_id
               , o.override_id
               , o.system_set
               , row_number() over (partition by f.flow_id order by o.priority desc, o.override_id desc) as rn
          from parms.silver_job_sit_tmp_fin_system_flow_s1 f
                   join ov o
                        on (o.scope = 'FLOW' and o.account_book_flow_id is not null
                            and o.account_book_flow_id = f.flow_id)
                            or (o.scope = 'FLOW' and o.account_book_flow_id is null
                                and (o.account_book_type is null or o.account_book_type = f.bt)
                                and (o.tran_type is null or o.tran_type = f.tt)
                                and f.ctime >= o.start_time
                                and (o.end_time is null or f.ctime < o.end_time))
                            or (o.scope = 'ALL'
                                and f.ctime >= o.start_time
                                and (o.end_time is null or f.ctime < o.end_time))) h
    where h.rn = 1
),

r1 as (
    select s.flow_id
         , s.account_book_id
         , s.bt
         , s.tt
         , s.txn
         , s.ref_raw
         , s.biz_date
         , s.fs_raw
         , s.pid
         , s.sid
         , h.override_id
         , case
               when h.override_id is not null then 'OVERRIDE'
               when s.base_rule = 'CC' then
                   case
                       when c.comm_sys is not null then 'CC_COMMISSION'     
                       when s.prev_mark is not null then 'CC_NEIGHBOUR'     
                       else 'CC_DEFAULT_PSFT'                               
                   end
               else s.base_rule
           end                                                    as fin_system_rule
         , case
               when h.override_id is not null then h.system_set
               when s.base_rule = 'FLIP' then 'S'
               when s.base_rule in ('PSFT_FIX', 'LEGACY') then 'P'
               when s.base_rule = 'MARKER' then s.id_sys             
               when s.base_rule = 'CC' then coalesce(c.comm_sys, s.prev_mark, 'P')
           end                                                    as sys
         , case
               when h.override_id is null and s.base_rule = 'CC' and c.comm_sys is null
                   and s.prev_mark is not null and s.next_mark is not null and s.next_mark <> s.prev_mark
                   then 'Y'
               else 'N'
           end                                                    as cc_conflict
    from parms.silver_job_sit_tmp_fin_system_flow_s3 s
             left join cc_comm c
                       on s.ref = c.ref
                           and s.tt = c.dir   
             left join ov_hit h
                       on s.flow_id = h.flow_id
)
select
  r.flow_id AS `account_book_flow_id`,
  r.account_book_id AS `account_book_id`,
  r.bt AS `account_book_type`,
  r.tt AS `tran_type`,
  r.txn AS `transaction_id`,
  r.ref_raw AS `reference_no`,
  r.biz_date AS `biz_date`,
  r.fs_raw AS `finance_system`,
  r.fin_system_rule AS `fin_system_rule`,
  case when r.sys like '%P%' then 'Y' else 'N' end AS `has_psft`,
  case when r.sys like '%S%' then 'Y' else 'N' end AS `has_sap`,
  r.pid AS `psft_id`,
  r.sid AS `sap_id`,
  case when substr(r.pid, 1, 8) = 'PENDING_' then 'Y' else 'N' end AS `psft_id_is_pending`,
  case when substr(r.sid, 1, 8) = 'PENDING_' then 'Y' else 'N' end AS `sap_id_is_pending`,
  r.cc_conflict AS `cc_conflict`,
  r.override_id AS `override_id`
from r1 r;

CREATE OR REPLACE TABLE parms.silver_job_sit_fct_acct_book_day_fin_system USING DELTA AS
with
rng as (
    select min(biz_date)                                                                       as start_date
         , greatest(max(biz_date), date_format(to_date('', 'yyyyMMdd'), 'yyyy-MM-dd'))   as end_date
    from parms.silver_job_sit_tmp_fin_system_flow_s1
    where biz_date rlike '^[0-9]{4}-[0-9]{2}-[0-9]{2}$'
),
rng_n as (
    select start_date
         , datediff(to_date(end_date, 'yyyy-MM-dd'), to_date(start_date, 'yyyy-MM-dd'), 'dd') as n_days
    from rng
),
cal as (
    select date_format(date_add(to_date(r.start_date, 'yyyy-MM-dd'), t.pos), 'yyyy-MM-dd') as biz_date
    from rng_n r
        lateral view posexplode(split(space(cast(r.n_days as int)), ' ', false)) t as pos, val
),
day_mark as (
    select m.biz_date
         , m.flow_id  as day_marker_id
         , m.mark_sys as day_sys
    from (select biz_date
               , flow_id
               , mark_sys
               , row_number() over (partition by biz_date order by flow_id desc) as rn
          from parms.silver_job_sit_tmp_fin_system_flow_s2
          where mark_sys is not null
            and biz_date rlike '^[0-9]{4}-[0-9]{2}-[0-9]{2}$') m
    where m.rn = 1
),
d1 as (
    select c.biz_date
         , m.day_sys
         , m.day_marker_id
    from cal c
             left join day_mark m
                       on c.biz_date = m.biz_date
),
d2 as (
    select biz_date
         , day_sys
         , last_value(day_sys, true) over (order by biz_date rows between unbounded preceding and current row)       as carry_sys
         , last_value(day_marker_id, true) over (order by biz_date rows between unbounded preceding and current row) as carry_id
    from d1
),
ovd as (
    select override_id, system_set, start_time, end_time, priority
    from parms.silver_job_sit_dim_report_finance_system_override
    where status = 'ACTIVE'
      and scope in ('DAY', 'ALL')
      and system_set in ('P', 'S', 'PS')
),
ovd_hit as (
    select h.biz_date
         , h.override_id
         , h.system_set
    from (select /*+ mapjoin(o) */
                 d.biz_date
               , o.override_id
               , o.system_set
               , row_number() over (partition by d.biz_date order by o.priority desc, o.override_id desc) as rn
          from d1 d
                   join ovd o
                        on d.biz_date >= substr(o.start_time, 1, 10)
                            and (o.end_time is null or d.biz_date < substr(o.end_time, 1, 10))) h
    where h.rn = 1
),
d3 as (
    select d.biz_date
         , d.carry_id
         , case
               when h.override_id is not null then 'OVERRIDE'
               when d.day_sys is not null then 'DAY_MARKER'
               when d.carry_sys is not null then 'DAY_CARRY'
               else 'DAY_DEFAULT_PSFT'
           end                                                  as fin_system_rule
         , case
               when h.override_id is not null then h.system_set
               else coalesce(d.carry_sys, 'P')
           end                                                  as sys
    from d2 d
             left join ovd_hit h
                       on d.biz_date = h.biz_date
)
select
  biz_date AS `biz_date`,
  case when sys like '%P%' then 'Y' else 'N' end AS `has_psft`,
  case when sys like '%S%' then 'Y' else 'N' end AS `has_sap`,
  carry_id AS `last_marker_flow_id`,
  fin_system_rule AS `fin_system_rule`
from d3;

CREATE OR REPLACE TABLE parms.silver_job_sit_fct_order_fin_system USING DELTA AS
with
ord as (
    select o.reference_no
         , max(o.trans_time) as trans_time
    from (select order_no                 as reference_no
               , nullif(trans_time, '')   as trans_time
          from bme.bronze_raw_transaction_trans_order
          where nullif(trim(order_no), '') is not null) o
    group by o.reference_no
),
flow_ref as (
    select f.reference_no
         , min(f.biz_date) as min_biz_date
    from parms.silver_job_sit_fct_acct_book_flow_fin_system f
    where nullif(trim(f.reference_no), '') is not null
    group by f.reference_no
),
keys as (
    select o.reference_no
         , o.trans_time
         , substr(o.trans_time, 1, 10) as order_trans_date
    from ord o
    union all
    
    select r.reference_no
         , cast(null as string)        as trans_time
         , r.min_biz_date              as order_trans_date
    from flow_ref r
             left join ord o
                       on r.reference_no = o.reference_no
    where o.reference_no is null
),
cand as (
    select c.reference_no
         , c.account_book_flow_id
         , c.account_book_type
         , c.fin_system_rule
         , c.has_psft
         , c.has_sap
         , c.psft_id
         , c.sap_id
         , c.sap_id_is_pending
    from (select f.reference_no
               , f.account_book_flow_id
               , f.account_book_type
               , f.fin_system_rule
               , f.has_psft
               , f.has_sap
               , f.psft_id
               , f.sap_id
               , f.sap_id_is_pending
               , row_number() over (partition by f.reference_no
                   order by case
                                when f.tran_type = 'COMMISSION_KICK_BACK_REDRESSED' then 1
                                when f.tran_type = 'COMMISSION_KICK_BACK' and nvl(f.transaction_id, '') not like '%RA' then 1
                                when f.tran_type = 'COMMISSION_RETURN' then 2
                                when f.tran_type = 'BOOKING_ORDER' then 3
                                else 4                                                
                                end asc
                       , f.account_book_flow_id asc) as rn
          from parms.silver_job_sit_fct_acct_book_flow_fin_system f
          where nullif(trim(f.reference_no), '') is not null
            and f.tran_type in ('COMMISSION_KICK_BACK', 'COMMISSION_KICK_BACK_REDRESSED', 'COMMISSION_RETURN',
                                'BOOKING_ORDER', 'REFUND')
            
            
            and not (f.tran_type = 'COMMISSION_KICK_BACK' and nvl(f.transaction_id, '') like '%RA')) c
    where c.rn = 1
),
ovo as (
    select override_id, system_set, start_time, end_time, priority
    from parms.silver_job_sit_dim_report_finance_system_override
    where status = 'ACTIVE'
      and scope = 'ALL'
      and system_set in ('P', 'S', 'PS')
),
ovo_hit as (
    select h.reference_no
         , h.override_id
         , h.system_set
    from (select /*+ mapjoin(o) */
                 k.reference_no
               , o.override_id
               , o.system_set
               , row_number() over (partition by k.reference_no order by o.priority desc, o.override_id desc) as rn
          from keys k
                   join ovo o
                        on k.trans_time >= o.start_time
                            and (o.end_time is null or k.trans_time < o.end_time)) h
    where h.rn = 1
),
o1 as (
    select k.reference_no
         , k.order_trans_date
         , c.account_book_flow_id                                    as source_flow_id
         , c.account_book_type                                       as source_flow_account_book_type
         , c.fin_system_rule                                         as flow_rule
         , c.psft_id
         , c.sap_id
         , c.sap_id_is_pending
         , case
               when c.account_book_flow_id is not null then 'ORDER_FLOW'
               when h.override_id is not null then 'OVERRIDE'
               when d.biz_date is not null then 'ORDER_NOFLOW_DAY'
               else 'ORDER_DEFAULT_PSFT'
           end                                                       as fin_system_rule
         , case
               when c.account_book_flow_id is not null then c.has_psft
               when h.override_id is not null then case when h.system_set like '%P%' then 'Y' else 'N' end
               when d.biz_date is not null then d.has_psft
               else 'Y'
           end                                                       as has_psft
         , case
               when c.account_book_flow_id is not null then c.has_sap
               when h.override_id is not null then case when h.system_set like '%S%' then 'Y' else 'N' end
               when d.biz_date is not null then d.has_sap
               else 'N'
           end                                                       as has_sap
    from keys k
             left join cand c
                       on k.reference_no = c.reference_no
             left join ovo_hit h
                       on k.reference_no = h.reference_no
             left join (select biz_date, has_psft, has_sap
                        from parms.silver_job_sit_fct_acct_book_day_fin_system
                        ) d
                       on k.order_trans_date = d.biz_date
)
select
  reference_no AS `reference_no`,
  order_trans_date AS `order_trans_date`,
  has_psft AS `has_psft`,
  has_sap AS `has_sap`,
  fin_system_rule AS `fin_system_rule`,
  case when fin_system_rule = 'ORDER_FLOW' then flow_rule end AS `source_flow_rule`,
  source_flow_id AS `source_flow_id`,
  source_flow_account_book_type AS `source_flow_account_book_type`,
  psft_id AS `psft_id`,
  sap_id AS `sap_id`,
  coalesce(sap_id_is_pending, 'N') AS `sap_id_is_pending`
from o1;

CREATE OR REPLACE TABLE parms.silver_job_sit_fct_order_sap_invoice_no USING DELTA AS
select
  m.order_no AS `order_no`,
  min(case when m.invoice_type = 'COMMISSION' and m.dir = 'SALE' then m.invoice_no end) AS `sap_commission_invoice_no_sale`,
  min(case when m.invoice_type = 'COMMISSION' and m.dir = 'CN' then m.invoice_no end) AS `sap_commission_invoice_no_cn`,
  min(case when m.invoice_type = 'FLIP_TOPUP' and m.dir = 'SALE' then m.invoice_no end) AS `sap_fliptopup_invoice_no_sale`,
  min(case when m.invoice_type = 'FLIP_TOPUP' and m.dir = 'CN' then m.invoice_no end) AS `sap_fliptopup_invoice_no_cn`,
  count(1) - count(distinct concat(m.invoice_type, '|', m.dir)) AS `extra_no_cnt`
from (select distinct x.order_no
                    , x.invoice_type
                    , x.invoice_no
                    , case when substr(x.invoice_no, 1, 3) in ('PFN', 'PCN', 'PTN') then 'CN' else 'SALE' end as dir
      from (select order_no
                 , invoice_type
                 , trim(invoice_no) as invoice_no
            from parms.bronze_raw_agent_agent_order_invoice_mapping
            where nullif(trim(order_no), '') is not null
              and nullif(trim(invoice_no), '') is not null
              and invoice_type in ('COMMISSION', 'FLIP_TOPUP')) x) m
group by m.order_no;

CREATE OR REPLACE TABLE parms.silver_job_sit_dws_finance_system_day_hist USING DELTA AS
select
  biz_date AS `biz_date`,
  has_psft AS `has_psft`,
  has_sap AS `has_sap`,
  last_marker_flow_id AS `last_marker_flow_id`,
  fin_system_rule AS `fin_system_rule`
from parms.silver_job_sit_fct_acct_book_day_fin_system
;

CREATE OR REPLACE TABLE parms.silver_job_sit_dws_finance_system_order_hist USING DELTA AS
select
  reference_no AS `reference_no`,
  order_trans_date AS `order_trans_date`,
  has_psft AS `has_psft`,
  has_sap AS `has_sap`,
  fin_system_rule AS `fin_system_rule`,
  source_flow_rule AS `source_flow_rule`,
  source_flow_id AS `source_flow_id`,
  source_flow_account_book_type AS `source_flow_account_book_type`,
  psft_id AS `psft_id`,
  sap_id AS `sap_id`,
  sap_id_is_pending AS `sap_id_is_pending`
from parms.silver_job_sit_fct_order_fin_system
;
