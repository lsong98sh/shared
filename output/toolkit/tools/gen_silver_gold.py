"""Translate legacy DataWorks SQL into Fabric Spark SQL, for silver and gold jobs.

Every statement becomes either
  CREATE OR REPLACE TABLE <new> USING DELTA AS <select>     (was INSERT OVERWRITE / CREATE TABLE AS)
  a probe SELECT kept as-is                                  (no target)
and every rewrite reports a counter, so the caller can fail loudly on residue.
"""
from __future__ import annotations

import csv
import json
import re
import sys
from collections import Counter
from pathlib import Path

HERE = Path(__file__).resolve()
sys.path.insert(0, str(HERE.parent))
import aliasfix
import datefuncs
import dwtables
import realign_gold
import starexpand
import starexpand_v2
import sqltranslate as T
import truncfix  # noqa: E402

ROOT = HERE.parents[2]
MSF = ROOT / "toolkit"
_W = sys.argv[1] if len(sys.argv) > 1 and sys.argv[1] in ("legacy", "sap", "new") else "legacy"
PROJ = (ROOT / "old" if _W == "sap"
        else ROOT / "new" if _W == "new"
        else ROOT / "old")
TEMPLATES = ROOT / "toolkit/templates"

KNOWN_PREFIX = ("dtp_", "dws_", "fct_", "dim_", "temp_", "cdm_", "jfh_", "pams_", "report_", "ods_")
BLOCKED_TABLES = {"dtp_pams_mapping_ticket_type_admission"}

# 原 DataWorks 的「入湖后原地加工」作业：读 bronze、写回 bronze。
# 迁移策略（业务确认）：读 bronze、写 silver，下游改读 silver，bronze 保持纯镜像。
SELFWRITE_DW: dict[str, list[str]] = {
    # 只剩带 JOIN 的两段；trans_order 的硬编码订正已移到 B037 入湖
    "S001": ["dtp_pams_agent_account_book_flow",
             "dtp_pams_agent_agent_commission_fee"],
}
SELFWRITE_TABLES = {dw for dws in SELFWRITE_DW.values() for dw in dws}

# 这些语句的工作已经移到入湖作业，生成时整段丢弃
PRUNE_BLOCKS: dict[str, list[str]] = {
    "S001": ["bronze_raw_transaction_trans_order"],
    "S007": ["bronze_raw_agent_agent_buyer_created_tax_invoice"],
}

# 按作业名剪枝：同一个作业在旧工程 / SAP 工程里的 key 不同
PRUNE_BY_JOB: dict[str, list[str]] = {
    "PAMS_ACCOUNT_BOOK_FLOW_UPDATE": ["bronze_raw_transaction_trans_order"],
    "dtp_pams_agent_agent_buyer_created_tax_invoice_merge":
        ["bronze_raw_agent_agent_buyer_created_tax_invoice"],
    "dtp_pams_paymt_payment_mpgs_trans_record_merge":
        ["bronze_raw_payment_payment_mpgs_trans_record"],
    "dtp_pams_trans_trans_sub_order_product_spec_merge":
        ["bronze_raw_transaction_trans_sub_order_product_spec"],
}

BRONZE_OF: dict[str, str] = {}

SILVER_ENV = "sit"
OVERWRITTEN: set[str] = set()
STAR_REGISTRY: dict[str, list[str]] = {}


def build_star_registry() -> dict[str, list[str]]:
    """表名 -> 列序：bronze 取建表 DDL，silver 取 DataWorks 建表 DDL。"""
    reg: dict[str, list[str]] = {}
    reg.update(starexpand.load_project_columns(PROJ))
    dw = dwtables.load(ROOT.parent / "dataworks-new/src/tables")
    for k, v in dw.items():
        reg[f"silver_job_{SILVER_ENV}_{k}"] = v
        reg.setdefault(k, v)
    return reg   # silver 表名带环境


def selfwrite_silver(dw: str) -> str:
    return f"parms.silver_job_{SILVER_ENV}_{dw.lower()}"


REF = re.compile(r"\b(FROM|JOIN|INTO\s+TABLE|TABLE)\s+(?:(rws_pams_report_prd|rws_pams_report_uat|rws_ods_prd|rws_ads_prd)\.)?([A-Za-z_]\w*)", re.I)


# ------------------------------------------------------------------ rename map

def build_rename() -> dict[str, str]:
    # 血缘账本：母工程一份（含 legacy 补入的 B053），项目目录一份（sap 专属节点）。
    # 两份合并，谁多算谁 —— 只读单份会漏掉后来补的作业。
    jobs: list[dict] = []
    seen_jobs: set[str] = set()
    _ledgers = ([(PROJ / "_ledger/tasks.json",)] if _W == "new"
                else [(PROJ / "_ledger/tasks.json", MSF / "_ledger/tasks.json")])
    for cand in _ledgers[0]:
        if not cand.exists():
            continue
        for j in json.loads(cand.read_text(encoding="utf-8"))["jobs"]:
            if j["job"] in seen_jobs:
                continue
            seen_jobs.add(j["job"])
            jobs.append(j)
    mp = list(csv.DictReader((PROJ / "10-mapping/mapping.csv").open(encoding="utf-8-sig")))
    bronze = {r["job"]: r for r in mp if r["layer"] == "bronze"}
    gold = {(r["target_mysql_db"], r["target_mysql_table"]): r for r in mp if r["layer"] == "gold"}

    ren: dict[str, str] = {}
    for j in jobs:
        if j["layer"] != "bronze":
            continue
        row = bronze.get(j["job"])
        if not row:
            continue
        for out in (j.get("outputs") or []):
            ren[out.lower()] = f"{row['lakehouse_schema']}.{row['lakehouse_table']}"

    # 账本本身可能缺条目（SAP 新增的 B049–B051 就没进账本）。
    # 入湖作业名 -> 产出表名 的规律：去掉结尾的 _f / _f_prd。
    for r in mp:
        if r["layer"] != "bronze":
            continue
        target = f"{r['lakehouse_schema']}.{r['lakehouse_table']}"
        job = r["job"].lower()
        for suffix in ("_f_prd", "_f"):
            if job.endswith(suffix):
                ren.setdefault(job[: -len(suffix)], target)
                break
        # MySQL 表名本身出现在 SQL 里的情况
        if r["mysql_table"]:
            ren.setdefault(r["mysql_table"].lower(), target)

    for r in csv.DictReader((MSF / "contracts/export-tables.csv").open(encoding="utf-8-sig")):
        g = gold.get((r["target_db"], r["target_table"]))
        if g:
            ren[r["source_table"].lower()] = f"parms.{g['lakehouse_table']}"

    # 新工程没有账本：用 contracts/ingest.csv 的 lake_table 补 bronze 映射
    ing_csv = PROJ / "contracts/ingest.csv"
    if ing_csv.exists():
        for r in csv.DictReader(ing_csv.open(encoding="utf-8-sig")):
            mrow = bronze.get(r["job"])
            if not mrow or not r.get("lake_table"):
                continue
            ren[r["lake_table"].lower()] = f"{mrow['lakehouse_schema']}.{mrow['lakehouse_table']}"

    # 原地加工的 6 张表：下游一律改读 silver 版，bronze 保持纯镜像。
    # 同一张 bronze 表可能有多个别名（dtp_ 前缀名、MySQL 表名、去掉 _f 的作业名），
    # 所以按「值」反查，把所有指向它的键都改到 silver。
    global BRONZE_OF
    BRONZE_OF = {}
    for dw in SELFWRITE_TABLES:
        BRONZE_OF[dw.lower()] = ren.get(dw.lower(), "")
    rev = {v: dw for dw, v in BRONZE_OF.items() if v}
    for k, v in list(ren.items()):
        if v in rev:
            ren[k] = selfwrite_silver(rev[v])
    for dw in SELFWRITE_TABLES:
        ren[dw.lower()] = selfwrite_silver(dw)
    return ren


def silver_name(old: str) -> str:
    return f"parms.silver_job_{SILVER_ENV}_{old.lower()}"


def resolve(name: str, ren: dict[str, str]) -> str | None:
    low = name.lower()
    if low in ren:
        return ren[low]
    if low.startswith(KNOWN_PREFIX):
        return silver_name(low)
    return None


def rename_tables(body: str, ren: dict[str, str]) -> tuple[str, list[str]]:
    blocked = []

    # 先处理带 DataWorks 项目前缀的限定名：`from a, rws_pams_report_prd.b x` 这种
    # 逗号连接表不在 REF 的 FROM/JOIN 词法里，必须单独剥掉前缀再改名。
    def _qual(m: re.Match) -> str:
        name = m.group(1)
        return resolve(name, ren) or silver_name(name)

    body = re.sub(r"\b(?:rws_pams_report_prd|rws_pams_report_uat|rws_ods_prd|rws_ads_prd)\.([A-Za-z_]\w*)",
                  _qual, body, flags=re.I)

    def _sub(m: re.Match) -> str:
        kw, proj, name = m.group(1), m.group(2), m.group(3)
        new = resolve(name, ren)
        if new is None and proj:
            # 带 DataWorks 项目前缀（rws_*_prd.）的一定是湖内表，强制按 silver 命名
            new = silver_name(name)
        if new is None:
            return m.group(0)
        if name.lower() in BLOCKED_TABLES and name.lower() not in ren:
            blocked.append(name)
        return f"{kw} {new}"

    return REF.sub(_sub, body), blocked


# ------------------------------------------------------------------ statements

CREATE_AS = re.compile(
    r"(?is)^\s*create\s+table\s+(?:if\s+not\s+exists\s+)?([\w.]+)\s*(?:\([^()]*\)\s*)?"
    r"(?:comment\s+'[^']*'\s*)?(?:partitioned\s+by\s*\([^)]*\)\s*)?as\s+(.*)$")
INSERT_OVR = re.compile(
    r"(?is)^\s*insert\s+overwrite\s+table\s+([\w.]+)\s*(?:partition\s*\([^)]*\))?\s*(.*)$")
INSERT_INTO = re.compile(
    r"(?is)^\s*insert\s+into\s+(?:table\s+)?([\w.]+)\s*(?:partition\s*\([^)]*\))?\s*(.*)$")
DROP = re.compile(r"(?is)^\s*(drop\s+table.*|alter\s+table.*|set\s+.*|use\s+.*|add\s+.*)\s*$")
CREATE_LIKE = re.compile(r"(?is)^\s*create\s+table\s+(?:if\s+not\s+exists\s+)?[\w.]+\s+like\s+[\w.]+\s*$")


def _fix_bronze_selfwrite(stmt: str, target: str) -> str:
    """silver 作业回写 bronze 时的两处兜底。

    这类作业（S001/S007/S008/S009）原样是「入湖后原地加工」，CTAS 重建 bronze 表。
    直接搬过来会：
      1. 丢掉 _ingested_at / _batch_id -> 下一轮 bronze MERGE 列集不匹配，第 2 天挂；
      2. 老 SQL 里的 `LIMIT 1`（原本只为取一个分区样本）变成整表只剩 1 行。
    这里补框架列、去 LIMIT 1，把破坏面降到最小；彻底修法（拆到 silver 层）仍待决策。
    """
    if not target.startswith(("parms.bronze_raw_", "bme.bronze_raw_")):
        return stmt
    out = re.sub(r"(?im)^\s*LIMIT\s+1\s*;?\s*$", ";", stmt)
    out = re.sub(r"(?i)\bLIMIT\s+1\b", "", out)
    if "_ingested_at" not in out:
        # 在最后一个顶层 FROM 之前补框架列
        idx = out.lower().rfind("\nfrom ")
        if idx > 0:
            out = out[:idx] + ", _ingested_at, _batch_id" + out[idx:]
    return out


def translate(text: str, ren: dict[str, str]) -> dict:
    stats = Counter()
    blocked: list[str] = []
    targets: list[str] = []
    blocks: list[tuple[str, str]] = []
    seen: set[str] = set()

    for raw in T.split_statements(text):
        stmt = T.strip_comments(raw).strip()
        # MaxCompute 方言：create table ... lifecycle N as select
        stmt = re.sub(r"(?i)\blifecycle\s+\d+\b", "", stmt).strip()
        if not stmt:
            continue
        if DROP.match(stmt):
            stats["dropped_ddl"] += 1
            continue
        if CREATE_LIKE.match(stmt):
            # create table X like Y —— 仅为后续 INSERT 预建结构，Spark 里由首个 INSERT 建表
            stats["create_like_skipped"] += 1
            continue

        m_over = INSERT_OVR.match(stmt)
        m_into = None if m_over else INSERT_INTO.match(stmt)
        m = m_over or m_into or CREATE_AS.match(stmt)
        # SAP 改法：`with (...) insert overwrite table X select ...` 是一个语句，
        # 目标不在句首。把 CTE 前缀搬到 CTAS 里：CREATE ... AS <cte> <select>
        prefix = ""
        if not m:
            mid = re.search(
                r"(?is)^(.*?)\binsert\s+overwrite\s+table\s+([\w.`]+)\s*"
                r"(?:partition\s*\([^)]*\))?\s*(select\b.*)$", stmt)
            if mid and mid.group(1).strip():
                prefix = mid.group(1).strip()
                old_t = mid.group(2).strip("`")
                body = mid.group(3)
                stats["cte_insert"] += 1
                m = True
        if m:
            if not prefix:
                old_t = m.group(1)
                body = m.group(2).strip()
            else:
                # CTE 前缀里同样可能有 ds= 谓词和 DataWorks 项目前缀
                prefix, _n = T.strip_ds(prefix), None
                prefix, _dn = datefuncs.convert_date_functions(prefix)
                prefix, _tn = truncfix.convert_trunc(prefix)
                stats["trunc"] = stats.get("trunc", 0) + _tn
                # CTE 里也可能有 select * / alias.*，先在前缀内展开
                prefix, _an = aliasfix.alias_gst_rate(prefix)
                prefix, _sn = starexpand_v2.expand(prefix, STAR_REGISTRY)
                stats["star"] = stats.get("star", 0) + _sn
                stats["datefunc"] = stats.get("datefunc", 0) + _dn
                prefix, _bl = rename_tables(prefix, ren)
                blocked += _bl
            new_t = resolve(old_t.split(".")[-1], ren)
            if new_t is None:
                new_t = silver_name(old_t.split(".")[-1])
                stats["unmapped_target"] += 1
            targets.append(new_t)

            body, n = T.convert_pipes(body)
            stats["pipes"] += n
            body, n, left = T.convert_decode(body)
            stats["decode"] += n
            stats["decode_left"] += len(left)
            body, n = T.convert_wm_concat(body)
            stats["wm_concat"] += n
            body, n = T.fix_decimal(body)
            stats["decimal"] += n
            body, n = T.strip_hints(body)
            stats["hints"] += n
            body, n = T.nvl_to_coalesce(body)
            stats["nvl"] += n
            body, n = datefuncs.convert_date_functions(body)
            stats["datefunc"] = stats.get("datefunc", 0) + n
            body, n = truncfix.convert_trunc(body)
            stats["trunc"] = stats.get("trunc", 0) + n
            body, _an = aliasfix.alias_gst_rate(body)
            prefix, _an2 = aliasfix.alias_gst_rate(prefix)
            _cte_cols = starexpand_v2._cte_map(prefix) if prefix else {}
            body, n = starexpand_v2.expand(body, STAR_REGISTRY, _cte_cols)
            stats["star"] = stats.get("star", 0) + n
            body = T.strip_ds(body)
            body, bl = rename_tables(body, ren)
            blocked += bl
            # DataWorks 调度变量：Fabric 侧没有，直接去掉（表名变成静态日表，每次覆盖）
            if "${" in body:
                stats["dw_var"] += len(re.findall(r"\$\{\w+\}", body))
                body = re.sub(r"\$\{\w+\}", "", body)
            # 源里有 `end create_tim` 这种排版截断的别名，positional INSERT 时无害，
            # 但 CTAS 会把它当列名，必须纠正成 create_time。
            body = re.sub(r"(?i)\bend\s+create_tim\b", "end create_time", body)

            if re.search(r"\|\|", body):
                stats["pipes_left"] += 1

            # INSERT INTO 是追加语义：首次建表，之后必须保持 INSERT INTO，否则只剩最后一批
            append = m_into is not None and (new_t in seen or new_t in OVERWRITTEN)
            if append:
                stats["append_insert"] += 1
                blocks.append(("table", f"INSERT INTO {new_t}\n{body};"))
            else:
                cte = (prefix + "\n") if prefix else ""
                stmt_out = f"CREATE OR REPLACE TABLE {new_t} USING DELTA AS\n{cte}{body};"
                stmt_out = _fix_bronze_selfwrite(stmt_out, new_t)
                blocks.append(("table", stmt_out))
            seen.add(new_t)
            continue

        # 纯 DDL：create table X (列定义) —— 没有 as select。保留建表语句，
        # 因为后续 INSERT 需要它存在（SAP 新增的 dim_* 配置表就是这种）。
        m_ddl = re.match(
            r"(?is)^\s*create\s+table\s+(?:if\s+not\s+exists\s+)?([\w.`]+)\s*(\(.*)$", stmt)
        if m_ddl:
            old_t = m_ddl.group(1).strip("`")
            new_t = resolve(old_t.split(".")[-1], ren) or silver_name(old_t.split(".")[-1])
            ddl_body, _ = rename_tables(m_ddl.group(2), ren)
            # MaxCompute 分区子句对 Delta 无效；ds 列本身也不该保留
            ddl_body = re.sub(r"(?is)\bPARTITIONED\s+BY\s*\([^)]*\)", "", ddl_body)
            ddl_body = re.sub(r"(?im)^\s*`?ds`?\s+STRING\s*,?\s*$", "", ddl_body)
            ddl_body = re.sub(r",\s*\)", "\n)", ddl_body)
            blocks.append(("table", f"CREATE TABLE IF NOT EXISTS {new_t} {ddl_body}\nUSING DELTA;"))
            targets.append(new_t)
            seen.add(new_t)
            stats["ddl_kept"] += 1
            continue

        if re.match(r"(?is)^\s*(select|with)\b", stmt):
            stats["probe"] += 1
            body = T.strip_ds(stmt)
            body, _ = rename_tables(body, ren)
            blocks.append(("probe", body + ";"))
            continue

        stmt = re.sub(r"(?i)\bend\s+create_tim\b", "end create_time", stmt)
        stats["unhandled"] += 1
        blocks.append(("unhandled", stmt + ";"))

    # 兜底：任何路径产出的 SQL 都再过一遍（CTE 前缀 / 保留 DDL / 未处理块）
    _clean = []
    for _kind, _txt in blocks:
        _orig = _txt
        _txt = T.strip_ds(_txt)
        if "${" in _txt:
            stats["dw_var"] = stats.get("dw_var", 0) + len(re.findall(r"\$\{\w+\}", _txt))
            _txt = re.sub(r"\$\{\w+\}", "", _txt)
        _txt = re.sub(r"(?is)\bPARTITIONED\s+BY\s*\([^)]*\)", "", _txt)
        # 兜底：任何路径留下的 DataWorks 项目前缀都改名
        if "rws_pams_report_uat." in _txt.lower():
            def _pfx(mm):
                nm = mm.group(1)
                return (resolve(nm, ren) or silver_name(nm))
            _txt = re.sub(r"(?i)rws_pams_report_uat\.([\w.]+)", _pfx, _txt)
        # 兜底：裸 create table as 改成 CREATE OR REPLACE，保证可重跑
        _txt = re.sub(r"(?im)^create\s+table\s+(?!if\s+not\s+exists)", "CREATE OR REPLACE TABLE ", _txt)
        if _txt != _orig:
            stats["final_clean"] = stats.get("final_clean", 0) + 1
        _clean.append((_kind, _txt))
    blocks = _clean

    return {"stats": stats, "targets": targets, "blocked": sorted(set(blocked)), "blocks": blocks}


# ------------------------------------------------------------------ notebook

SQL_KINDS = {"table", "probe", "unhandled"}


def cell(src: str, kind: str = "") -> dict:
    """SQL 类语句要加 %%sql，否则 PySpark 内核按 Python 解析会报语法错。"""
    body = src
    if kind in SQL_KINDS and not body.lstrip().startswith("%%"):
        body = "%%sql\n" + body
    return {"cell_type": "code", "metadata": {}, "source": body.splitlines(keepends=True),
            "outputs": [], "execution_count": None}


def notebook(md: str, blocks: list) -> str:
    cells = []
    for b in blocks:
        if isinstance(b, tuple):
            kind, text = b
            cells.append(cell(text, kind))
        else:
            cells.append(cell(b))
    nb = {
        "cells": [{"cell_type": "markdown", "metadata": {}, "source": md.splitlines(keepends=True)}]
                 + cells,
        "metadata": {
            "kernelspec": {"display_name": "Synapse PySpark", "name": "synapse_pyspark", "language": "Python"},
            "language_info": {"name": "python"},
            "dependencies": {"lakehouse": {"default_lakehouse_name": "", "default_lakehouse_workspace_id": ""}},
        },
        "nbformat": 4, "nbformat_minor": 5,
    }
    return json.dumps(nb, ensure_ascii=False, indent=1)


def collect_overwritten() -> set[str]:
    """扫全部基线，收集被 insert overwrite 产出的表（去库名、小写）。"""
    out: set[str] = set()
    for f in (PROJ / "04-silver-jobs").glob("*.sql"):
        pass
    src_dir = MSF / "_baseline"
    pat = re.compile(r"(?is)insert\s+overwrite\s+(?:table\s+)?[`\"]?[\w]+[`\"]?\s*\.\s*[`\"]?(\w+)")
    for f in list(src_dir.rglob("*.sql")) + list((PROJ / "04-silver-jobs").glob("*.sql")) \
            + list((PROJ / "06-gold-jobs").glob("*.sql")):
        try:
            txt = f.read_text(encoding="utf-8", errors="replace")
        except Exception:
            continue
        for m in pat.finditer(txt):
            out.add(silver_name(m.group(1)))
            out.add(m.group(1).lower())
    return out


def main() -> None:
    global OVERWRITTEN, STAR_REGISTRY
    OVERWRITTEN = collect_overwritten()
    STAR_REGISTRY = build_star_registry()
    ren = build_rename()
    _led_p = (PROJ / "_ledger/tasks.json")
    if not _led_p.exists():
        _led_p = MSF / "_ledger/tasks.json"
    led = json.loads(_led_p.read_text(encoding="utf-8"))
    mp = list(csv.DictReader((PROJ / "10-mapping/mapping.csv").open(encoding="utf-8-sig")))

    by_layer = {"silver": {}, "gold": {}}
    for r in mp:
        if r["layer"] in by_layer:
            by_layer[r["layer"]][r["job"]] = r

    _EXC = PROJ / "10-mapping/excluded.csv"
    DROP_TARGETS = set()
    if _EXC.exists():
        DROP_TARGETS = {r["lakehouse_table"].split(".")[-1].lower()
                        for r in csv.DictReader(_EXC.open(encoding="utf-8-sig"))}
    dirs = {"silver": PROJ / "04-silver-jobs", "gold": PROJ / "06-gold-jobs"}
    for d in dirs.values():
        for f in d.glob("*"):
            if f.is_file() and f.name != ".gitkeep":
                f.unlink()

    summary = []
    for layer, jobs in by_layer.items():
        agg = Counter()
        for job, row in sorted(jobs.items(), key=lambda kv: kv[1]["key"]):
            entry = next((j for j in led["jobs"] if j["job"] == job), None)
            if _W == "new":
                # 新工程：源就在解包出来的 code 目录里
                safe = re.sub(r"[^\w.-]", "_", job)
                src = PROJ / "_parse/code" / f"{safe}.txt"
                entry = {"baseline_source": f"dataworks-new/_parse/code/{safe}.txt"}
                if not src.exists():
                    print(f"  ! {layer} {job}: 源码缺失 {src}")
                    continue
                text = src.read_text(encoding="utf-8", errors="replace")
            else:
                if not entry or not entry.get("baseline_source"):
                    print(f"  ! {layer} {job}: 无 baseline_source，跳过")
                    continue
                src = ROOT / entry["baseline_source"]
            if _W != "new":
                if not src.exists():
                    print(f"  ! {layer} {job}: 源文件缺失 {src}")
                    continue
                text = src.read_text(encoding="utf-8", errors="replace")

            _is_pyodps = src.suffix == ".py" or ("o.get_table(" in text or "DataFrame(" in text)
            if _is_pyodps:
                # PyODPS 脚本无法机械翻译成 PySpark（API 不同），保留原文 + 转换清单
                d = dirs[layer]
                d.mkdir(parents=True, exist_ok=True)
                stem = f"{row['key']}__{job}"
                (d / f"{stem}.source.py").write_text(text, encoding="utf-8")
                tpl = TEMPLATES / f"{stem}.py"
                if not tpl.exists():
                    tpl = TEMPLATES / f"S006__{job}.py"
                if tpl.exists():
                    # 已人工转换：用模板替代 stub，模板即交付物
                    conv = tpl.read_text(encoding="utf-8")
                    (d / f"{stem}.py").write_text(conv, encoding="utf-8")
                    (d / f"{stem}.ipynb").write_text(
                        notebook(f"# {row['key']} · {job}\n\nPyODPS 已转换为 PySpark，原文见 `{stem}.source.py`。",
                                 [conv]), encoding="utf-8")
                    summary.append((layer, row["key"], job, 0, {"pyodps_converted": 1}, ["PyODPS 已转换"]))
                    agg["pyodps_converted"] = agg.get("pyodps_converted", 0) + 1
                    print(f"  pyodps-converted {row['key']} {job}")
                    continue
                todo = (
                    f"# {row['key']} · {job} —— 待人工转换（PyODPS → PySpark）\n"
                    f"# 原文: {entry['baseline_source']}  ({len(text)} bytes)\n"
                    f"#\n"
                    f"# 原脚本用的是 PyODPS（odps.execute_sql / DataFrame API），Fabric 无此运行时。\n"
                    f"# 转换时按规范 §4 处理：\n"
                    f"#   1) odps.execute_sql(<sql>)  -> spark.sql(<sql>)，SQL 本体仍需按 §4.1 改写\n"
                    f"#   2) o.get_table(...).to_df() -> spark.table('<新表名>')\n"
                    f"#   3) .persist() / .execute()  -> 直接惰性求值，必要时 .cache()\n"
                    f"#   4) 表名按 10-mapping/mapping.csv 改写\n"
                    f"#   5) 去掉 ds='100031' 分区过滤\n"
                    f"\nraise NotImplementedError('待转换为 PySpark: {job}')\n")
                (d / f"{stem}.py").write_text(todo, encoding="utf-8")
                (d / f"{stem}.ipynb").write_text(
                    notebook(f"# {row['key']} · {job}\n\nPyODPS 脚本，待人工转换。原文见 `{stem}.source.py`。",
                             [todo]), encoding="utf-8")
                summary.append((layer, row["key"], job, 0, {"pyodps_todo": 1}, ["PyODPS 待转换"]))
                agg["pyodps_todo"] += 1
                continue

            # 原地加工作业：读 bronze、写 silver
            _sw = SELFWRITE_DW.get(row["key"])
            ren_job = ren
            if _sw:
                ren_job = dict(ren)
                for dw in _sw:
                    if BRONZE_OF.get(dw.lower()):
                        ren_job[dw.lower()] = BRONZE_OF[dw.lower()]
            res = translate(text, ren_job)
            if _sw:
                fixed_blocks = []
                # 同一作业里多条语句可能读写同一张表（S007 就是先过滤再加工）：
                # 语句 1 写 silver 之后，语句 2 的读必须指向 silver，否则过滤条件丢失。
                produced: dict[str, str] = {}
                for kind, txt in res["blocks"]:
                    for dw in _sw:
                        bronze_t = BRONZE_OF.get(dw.lower())
                        if not bronze_t:
                            continue
                        silver_t = selfwrite_silver(dw)
                        # 已由前面的语句产出 -> 本语句的读改指 silver
                        if dw.lower() in produced:
                            txt = re.sub(rf"(?i)\bFROM\s+{re.escape(bronze_t)}\b",
                                         f"FROM {silver_t}", txt)
                        txt = txt.replace(f"CREATE OR REPLACE TABLE {bronze_t}",
                                          f"CREATE OR REPLACE TABLE {silver_t}")
                        # silver 表不需要框架列，去掉兜底加上去的那两列
                        txt = txt.replace(", _ingested_at, _batch_id", "")
                        if f"CREATE OR REPLACE TABLE {silver_t}" in txt:
                            produced[dw.lower()] = silver_t
                    txt = txt.replace("LIMIT 1", "")
                    fixed_blocks.append((kind, txt))
                res["blocks"] = fixed_blocks
                res["targets"] = [selfwrite_silver(dw) if dw.lower() in SELFWRITE_TABLES else dw
                                  for dw in res["targets"]]
            _prune = PRUNE_BLOCKS.get(row["key"], []) or PRUNE_BY_JOB.get(job, [])
            if _prune:
                kept_blocks = []
                for kind, txt in res["blocks"]:
                    head = txt[:400]
                    if any(f"CREATE OR REPLACE TABLE " in head and p in head.split("\n")[0]
                           for p in _prune):
                        print(f"  prune-block {row['key']}: {[p for p in _prune if p in head][:1]}")
                        continue
                    kept_blocks.append((kind, txt))
                res["blocks"] = kept_blocks
                # 头部 target(s) 要跟着剪枝后的实际语句走
                res["targets"] = [m for _k, _t in kept_blocks
                                  for m in re.findall(r"(?i)CREATE\s+(?:OR\s+REPLACE\s+)?TABLE\s+([\w.]+)", _t)]

            if DROP_TARGETS:
                kept = [(tg, bd) for (tg, bd) in res["blocks"]
                        if tg.split(".")[-1].lower() not in DROP_TARGETS]
                if len(kept) != len(res["blocks"]):
                    dropped = [tg for tg, _ in res["blocks"] if tg.split(".")[-1].lower() in DROP_TARGETS]
                    res["blocks"] = kept
                    res["targets"] = [tg for tg, _ in kept]
                    agg["scope_dropped"] = agg.get("scope_dropped", 0) + len(dropped)
                    print(f"  scope-drop {job}: {dropped}")
            agg.update(res["stats"])

            header = [
                "-- ---------------------------------------------------------------------------",
                f"-- key      : {row['key']}",
                f"-- job      : {job}",
                f"-- layer    : {layer}",
                f"-- variant  : {row['variant']}",
                f"-- target(s): {', '.join(res['targets']) or '(probe only)'}",
                f"-- baseline : {entry['baseline_source']}",
                f"-- ds       : removed  (原 ds='100031' 分区过滤已全部剥离)",
                f"-- rewrites : {dict(res['stats'])}",
            ]
            if res["blocked"]:
                header.append(f"-- BLOCKED  : 引用了新库不存在的表 {res['blocked']} —— 需业务确认")
            header.append("-- ---------------------------------------------------------------------------")

            if layer in ("gold", "silver"):
                if layer == "gold":
                    _contract = realign_gold.load_contract(
                        MSF / "contracts/report-contract.json")
                    # gold 作业里还会建 dws_* 临时表，列名同样由 DW 建表 DDL 决定
                    _dw = dwtables.load(ROOT.parent / "dataworks-new/src/tables")
                    _contract.update({f"silver_job_{SILVER_ENV}_{k}": v for k, v in _dw.items()})
                else:
                    # silver：列名由 DataWorks 的建表 DDL 保证（insert overwrite 按位置写）
                    _dw = dwtables.load(ROOT.parent / "dataworks-new/src/tables")
                    _contract = {f"silver_job_{SILVER_ENV}_{k}": v for k, v in _dw.items()}
                _notes, _newb = [], []
                for _lang, _b in res["blocks"]:
                    _b2, _n = realign_gold.realign_sql(_b, _contract)
                    _notes += _n
                    _newb.append((_lang, _b2))
                res["blocks"] = _newb
                if _notes:
                    header.append("-- 列名对齐 : " + "; ".join(_notes[:6]))

            body = "\n\n".join(b for _, b in res["blocks"])
            out = "\n".join(header) + "\n" + body + "\n"
            d = dirs[layer]
            d.mkdir(parents=True, exist_ok=True)
            stem = f"{row['key']}__{job}"
            (d / f"{stem}.sql").write_text(out, encoding="utf-8")
            md = (f"# {row['key']} · {job}\n\n"
                  f"| 项 | 值 |\n|---|---|\n| 层 | {layer} |\n"
                  f"| 目标 | {', '.join(res['targets']) or '（probe）'} |\n"
                  f"| 源 | `{entry['baseline_source']}` |\n")
            (d / f"{stem}.ipynb").write_text(notebook(md, list(res["blocks"])), encoding="utf-8")

            summary.append((layer, row["key"], job, len(res["targets"]), dict(res["stats"]),
                            res["blocked"]))

        print(f"[{layer}] {len(jobs)} jobs -> {dirs[layer].relative_to(ROOT).as_posix()}")
        print("   " + "  ".join(f"{k}={v}" for k, v in sorted(agg.items())))

    print("\n--- per job ---")
    for layer, key, job, nt, st, bl in summary:
        flag = "  <== BLOCKED" if bl else ""
        print("%-6s %-5s %-48s targets=%d  %s%s" % (layer, key, job[:48], nt, st, flag))


if __name__ == "__main__":
    main()