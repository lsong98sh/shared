"""old2 改造第 2 步：把「提升到入湖」的 3 处修正，做成 silver 更正表 + 更正作业。

对应关系（原剪枝点 -> 更正表）：
  S001 第 3 段 / B037 col_override  -> silver_corrected_trans_order
  S007 第 1 段 / B004 filter        -> silver_corrected_agent_buyer_created_tax_invoice
  S008       / B022 filter          -> silver_corrected_paymt_payment_mpgs_trans_record

生成物：
  04-silver-jobs/S031..S033__<name>.sql / .ipynb
  03-silver-ddl/silver_corrected_*.sql（列定义取自原 bronze DDL）
并把下游对这 3 张 bronze 表的引用改到更正表。
"""
from __future__ import annotations

import csv
import json
import re
import shutil
from pathlib import Path

OUT = Path(__file__).resolve().parents[2]
PROJ = OUT / "old2"
MAP = json.loads((PROJ / "contracts/bronze-replace.json").read_text(encoding="utf-8"))

# ---------------------------------------------------------------- 定义
CORR = [
    {
        "key": "S031",
        "name": "correct_trans_order",
        "src_ours": "bronze_raw_transaction_trans_order",
        "table": "silver_corrected_trans_order",
        "bronze_ddl": "B037__dtp_pams_trans_trans_order_f.sql",
        "updates": [
            ("BME220101001351", "2022-01-27 14:00:00"),
            ("BME220727002731", "2022-07-28 14:00:00"),
            ("BME220810002547", "2022-08-11 14:00:00"),
            ("BME220812002866", "2022-08-13 14:00:00"),
            ("BME220815001722", "2022-08-16 14:00:00"),
            ("BME220815001723", "2022-08-16 14:00:00"),
        ],
        "col": "trans_time",
        "key_col": "order_no",
        "note": "原 S001 第 3 段的硬编码 trans_time 订正（6 个单号），改为 silver 表 + UPDATE",
    },
    {
        "key": "S032",
        "name": "correct_agent_buyer_created_tax_invoice",
        "src_ours": "bronze_raw_agent_agent_buyer_created_tax_invoice",
        "table": "silver_corrected_agent_buyer_created_tax_invoice",
        "bronze_ddl": "B004__dtp_pams_agent_agent_buyer_created_tax_invoice_f.sql",
        "delete": "coalesce(`status`, '-1') = 'stop'",
        "note": "原 S007 第 1 段的 status 过滤，改为 silver 表 + DELETE",
    },
    {
        "key": "S033",
        "name": "correct_paymt_payment_mpgs_trans_record",
        "src_ours": "bronze_raw_payment_payment_mpgs_trans_record",
        "table": "silver_corrected_paymt_payment_mpgs_trans_record",
        "bronze_ddl": "B022__dtp_pams_paymt_payment_mpgs_trans_record_f.sql",
        "delete": "`id` = 355049",
        "note": "原 S008 的静态排除（id=355049），改为 silver 表 + DELETE",
    },
]


def bronze_ddl_path(fname: str) -> Path | None:
    for f in (PROJ / "01-bronze-ddl").rglob(fname):
        return f
    return None


def ddl_body(path: Path) -> str:
    """取出 CREATE TABLE (...) 的列体。"""
    t = path.read_text(encoding="utf-8")
    i = t.find("(")
    depth, j = 0, i
    while j < len(t):
        if t[j] == "(":
            depth += 1
        elif t[j] == ")":
            depth -= 1
            if depth == 0:
                break
        j += 1
    return t[i + 1:j]


def sql_text(c: dict) -> str:
    src = MAP[c["src_ours"]]
    head = [
        "-- ---------------------------------------------------------------------------",
        f"-- key      : {c['key']}",
        f"-- job      : {c['name']}",
        "-- layer    : silver（更正表）",
        f"-- target   : parms.{c['table']}",
        f"-- source   : {src}",
        f"-- note     : {c['note']}",
        "-- ---------------------------------------------------------------------------",
        "",
        f"CREATE OR REPLACE TABLE parms.{c['table']} USING DELTA AS",
        f"SELECT * FROM {src};",
    ]
    if "updates" in c:
        for k, v in c["updates"]:
            head += ["", f"UPDATE parms.{c['table']}",
                     f"   SET {c['col']} = '{v}'",
                     f" WHERE {c['key_col']} = '{k}';"]
    if "delete" in c:
        head += ["", f"DELETE FROM parms.{c['table']}",
                 f" WHERE {c['delete']};"]
    return "\n".join(head) + "\n"


def notebook(md: str, blocks: list[str]) -> str:
    cells = [{"cell_type": "markdown", "metadata": {}, "source": md.splitlines(keepends=True)}]
    for b in blocks:
        body = b if b.lstrip().startswith("%%") else "%%sql\n" + b
        cells.append({"cell_type": "code", "metadata": {},
                      "source": body.splitlines(keepends=True),
                      "outputs": [], "execution_count": None})
    nb = {
        "cells": cells,
        "metadata": {
            "kernelspec": {"display_name": "Synapse PySpark", "name": "synapse_pyspark",
                           "language": "Python"},
            "language_info": {"name": "python"},
            "dependencies": {"lakehouse": {"default_lakehouse_name": "",
                                           "default_lakehouse_workspace_id": ""}},
        },
        "nbformat": 4, "nbformat_minor": 5,
    }
    return json.dumps(nb, ensure_ascii=False, indent=1)


def split_stmts(sql: str) -> list[str]:
    """按分号切（顶层）。"""
    out, buf, depth, q = [], [], 0, None
    for ch in sql:
        if q:
            buf.append(ch)
            if ch == q:
                q = None
            continue
        if ch in "'\"":
            q = ch
            buf.append(ch)
        elif ch == "(":
            depth += 1
            buf.append(ch)
        elif ch == ")":
            depth -= 1
            buf.append(ch)
        elif ch == ";" and depth == 0:
            s = "".join(buf).strip()
            if s and not s.startswith("--"):
                out.append(s)
            buf = []
        else:
            buf.append(ch)
    s = "".join(buf).strip()
    if s and not s.startswith("--"):
        out.append(s)
    return out


def main() -> None:
    jobs_dir = PROJ / "04-silver-jobs"
    ddl_dir = PROJ / "03-silver-ddl"
    made = []

    for c in CORR:
        bd = bronze_ddl_path(c["bronze_ddl"])
        if not bd:
            print(f"  ! 找不到 bronze DDL: {c['bronze_ddl']}")
            continue
        sql = sql_text(c)
        stem = f"{c['key']}__{c['name']}"
        (jobs_dir / f"{stem}.sql").write_text(sql, encoding="utf-8")

        md = (f"# {c['key']} · {c['name']}\n\n"
              f"| 项 | 值 |\n|---|---|\n| 层 | silver（更正表） |\n"
              f"| 目标 | `parms.{c['table']}` |\n| 源 | `{MAP[c['src_ours']]}` |\n"
              f"| 说明 | {c['note']} |\n")
        (jobs_dir / f"{stem}.ipynb").write_text(notebook(md, split_stmts(sql)), encoding="utf-8")

        # DDL：列体照抄 bronze（同构），表名换掉
        body = ddl_body(bd)
        (ddl_dir / f"{c['table']}.sql").write_text(
            f"-- 更正表：{c['table']}（列结构与 bronze 源一致）\n"
            f"-- 源：{MAP[c['src_ours']]}\n"
            f"CREATE TABLE IF NOT EXISTS parms.{c['table']} (\n{body}\n) USING DELTA;\n",
            encoding="utf-8")
        made.append((c["key"], c["table"], len(re.findall(r"^\s*`", body, re.M))))

    print("生成更正作业与 DDL:")
    for k, t, n in made:
        print(f"  {k}  {t:56s} {n} 列")

    # ---------------------------------------------------------------- 引用改写
    print("\n下游引用改到更正表:")
    subs = {MAP[c["src_ours"]]: f"parms.{c['table']}" for c in CORR}
    total = 0
    for d in ("04-silver-jobs", "06-gold-jobs"):
        for f in sorted((PROJ / d).glob("*")):
            if f.suffix not in (".sql", ".ipynb"):
                continue
            if any(f.name.startswith(c["key"]) for c in CORR):
                continue                      # 更正作业自己不改
            t = f.read_text(encoding="utf-8")
            new = t
            n = 0
            for src, dst in subs.items():
                pat = re.compile(rf"(?<![\w.]){re.escape(src)}(?![\w])", re.I)
                new, k = pat.subn(dst, new)
                n += k
            if n:
                f.write_text(new, encoding="utf-8")
                total += n
                print(f"  {f.name[:56]:58s} {n}")
    print(f"  合计 {total} 处")

    # 残留
    left = 0
    for d in ("04-silver-jobs", "06-gold-jobs"):
        for f in (PROJ / d).glob("*.sql"):
            if any(f.name.startswith(c["key"]) for c in CORR):
                continue
            t = f.read_text(encoding="utf-8")
            for src in subs:
                left += len(re.findall(rf"(?<![\w.]){re.escape(src)}(?![\w])", t, re.I))
    print(f"  残留（更正作业之外）: {left}")


if __name__ == "__main__":
    main()