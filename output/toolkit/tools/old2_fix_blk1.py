"""修：更正作业的 notebook 丢了 CREATE OR REPLACE（被 split_stmts 当成注释丢掉）。

重写 split_stmts：剥掉语句内的注释行后判空，而不是整段以 -- 开头就丢。
并重新生成 3 个更正作业的 .ipynb。
"""
from __future__ import annotations

import json
import re
from pathlib import Path

PROJ = Path(__file__).resolve().parents[2] / "old2"


def split_stmts(sql: str) -> list[str]:
    """按顶层分号切；每段剥掉纯注释行后若还有内容就保留。"""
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
            seg = "".join(buf).strip()
            buf = []
            if seg:
                out.append(seg)
        else:
            buf.append(ch)
    seg = "".join(buf).strip()
    if seg:
        out.append(seg)

    # 清理：去掉每段里的纯注释行
    cleaned = []
    for s in out:
        lines = [ln for ln in s.splitlines() if not ln.strip().startswith("--")]
        body = "\n".join(lines).strip()
        if body:
            cleaned.append(body)
    return cleaned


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


JOBS = [
    ("S031", "correct_trans_order", "silver_job_sit_correct_trans_order",
     "bme.bronze_raw_bme_transaction_migration_test__trans_order",
     "原 S001 第 3 段的硬编码 trans_time 订正（6 个单号），改为 silver 表 + UPDATE"),
    ("S032", "correct_agent_buyer_created_tax_invoice",
     "silver_job_sit_correct_agent_buyer_created_tax_invoice",
     "pams.bronze_raw_rwsdb_sit_agent__agent_buyer_created_tax_invoice",
     "原 S007 第 1 段的 status 过滤，改为 silver 表 + DELETE"),
    ("S033", "correct_paymt_payment_mpgs_trans_record",
     "silver_job_sit_correct_paymt_payment_mpgs_trans_record",
     "bme.bronze_raw_bmepaymentsit__payment_mpgs_trans_record",
     "原 S008 的静态排除（id=355049），改为 silver 表 + DELETE"),
]


def main() -> None:
    for key, name, table, src, note in JOBS:
        sql_file = PROJ / "04-silver-jobs" / f"{key}__{name}.sql"
        sql = sql_file.read_text(encoding="utf-8")
        stmts = split_stmts(re.sub(r"(?m)^--.*$", "", sql, count=0) if False else sql)
        md = (f"# {key} · {name}\n\n"
              f"| 项 | 值 |\n|---|---|\n| 层 | silver（更正表） |\n"
              f"| 目标 | `parms.{table}` |\n| 源 | `{src}` |\n"
              f"| 说明 | {note} |\n")
        nb_file = PROJ / "04-silver-jobs" / f"{key}__{name}.ipynb"
        nb_file.write_text(notebook(md, stmts), encoding="utf-8")
        print(f"  {key}: {len(stmts)} 个 cell")
        for i, s in enumerate(stmts):
            print(f"     [{i}] {s.splitlines()[0][:76]}")


if __name__ == "__main__":
    main()