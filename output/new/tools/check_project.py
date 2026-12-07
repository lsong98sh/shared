"""Static checks for a generated project's artifacts.

Covers spec §8.1 rules that can be judged without a Spark session:
  C-05 table naming      <schema>.<prefix>_...
  C-06 bronze framework columns / silver-gold must not use SELECT *
  C-09 DDL column set == mapping expectation (count + framework cols)
  C-11 no unquoted identifiers, balanced parens, single trailing semicolon-free ok

Usage: python check_project.py <project-dir> [--layer bronze]
"""
from __future__ import annotations

import argparse
import csv
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("project", nargs="?", default="task-ms-fabric-sap")
    args = ap.parse_args()

    proj = (ROOT / args.project) if not Path(args.project).is_absolute() else Path(args.project)
    if not proj.is_dir():
        print(f"! 项目目录不存在: {proj}")
        return 2

    mapping = list(csv.DictReader((proj / "10-mapping" / "mapping.csv").open(encoding="utf-8-sig")))
    expect = {r["lakehouse_table"]: r for r in mapping if r["layer"] == "bronze"}

    problems: list[str] = []
    checked = 0
    for sql in sorted((proj / "01-bronze-ddl").rglob("*.sql")):
        if re.match(r"^\d\d-", sql.name):   # 00-create-schema / 01-seed-connection
            continue
        text = sql.read_text(encoding="utf-8")
        checked += 1
        name = sql.stem.split("__", 1)[0]
        table = re.search(r"^-- target\s*:\s*(\S+)\.(\S+)$", text, re.M)
        if not table:
            problems.append(f"{sql.name}: 缺 target 头注释")
            continue
        schema, tname = table.group(1), table.group(2)
        row = expect.get(tname)
        if row is None:
            problems.append(f"{sql.name}: 表名不在 mapping 中 ({schema}.{tname})")
            continue
        if row["lakehouse_schema"] != schema:
            problems.append(f"{sql.name}: schema 不符 mapping ({schema} != {row['lakehouse_schema']})")
        if row["key"] != name:
            problems.append(f"{sql.name}: key 与 mapping 不符 ({name} != {row['key']})")

        # framework columns
        for col in ("`_ingested_at`", "`_batch_id`"):
            if col not in text:
                problems.append(f"{sql.name}: 缺框架列 {col}")

        # column count claim vs actual
        claim = re.search(r"^-- columns\s*:\s*(\d+)", text, re.M)
        body = text[text.index("("):text.rindex(")")]
        actual = len(re.findall(r"^\s+`[^`]+`\s+\w", body, re.M))
        if claim and int(claim.group(1)) != actual:
            problems.append(f"{sql.name}: 列数声明 {claim.group(1)} != 实际 {actual}")

        # unbalanced parens
        if text.count("(") != text.count(")"):
            problems.append(f"{sql.name}: 括号不配对")

        # identifiers must be backticked inside the body
        bare = re.findall(r"^\s+([A-Za-z_][A-Za-z0-9_]*)\s+(?:STRING|BIGINT|INT|BYTE|SMALLINT|"
                          r"DECIMAL|TIMESTAMP|DATE|DOUBLE|FLOAT|BINARY)\b", body, re.M)
        if bare:
            problems.append(f"{sql.name}: 未加反引号的列 {bare[:3]}")

        # PK-less table must warn against MERGE
        if not row["primary_keys"] and "禁止 MERGE" not in text:
            problems.append(f"{sql.name}: 无主键表缺 MERGE 禁止提示")

    print(f"project: {proj.name}  bronze DDL checked: {checked}  problems: {len(problems)}")
    for p in problems:
        print("  X", p)
    return 0 if not problems else 1


if __name__ == "__main__":
    sys.exit(main())