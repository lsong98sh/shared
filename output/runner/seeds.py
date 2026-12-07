"""种子装载：把工程里的三个 seed SQL 解析成 FakeSpark 可直接查的字典。

这样作业跑起来用的是**真实的配置值**（B001 的源表、目标表、策略等），
而不是测试里另写一份，避免「测试通过但配置错」。
"""
from __future__ import annotations

import re
from pathlib import Path

INSERT = re.compile(r"(?is)INSERT\s+INTO\s+framework\.(\w+)\s+VALUES\s*\((.*?)\)\s*;")
STR = re.compile(r"'((?:[^']|'')*)'")

TABLE_SCHEMAS = {
    "t_table_mapping": ["env", "mapping_key", "logical_db", "source_table",
                        "target_schema", "target_table", "watermark_col", "primary_keys",
                        "strategy", "src_filter", "num_partitions", "reconcile", "is_enabled"],
    "t_connection": ["env", "logical_db", "physical_db", "host", "port", "user_name",
                     "key_vault", "secret_name", "jdbc_options", "is_enabled"],
    "t_export_mapping": ["env", "mapping_key", "source_schema", "source_table",
                         "target_db", "target_table", "column_count", "is_enabled"],
}


def _split_values(body: str) -> list[str]:
    out, buf, depth, q = [], [], 0, None
    for ch in body:
        if q:
            buf.append(ch)
            if ch == q:
                q = None
            continue
        if ch == "'":
            q = ch
            buf.append(ch)
        elif ch == "(":
            depth += 1
            buf.append(ch)
        elif ch == ")":
            depth -= 1
            buf.append(ch)
        elif ch == "," and depth == 0:
            out.append("".join(buf).strip())
            buf = []
        else:
            buf.append(ch)
    if "".join(buf).strip():
        out.append("".join(buf).strip())
    return out


def _coerce(token: str):
    t = token.strip()
    if t.lower() == "true":
        return True
    if t.lower() == "false":
        return False
    if t.lower() == "null":
        return None
    m = STR.fullmatch(t)
    if m:
        return m.group(1).replace("''", "'")
    try:
        return int(t)
    except ValueError:
        return t


def load_seeds(project: Path) -> dict[str, list[dict]]:
    """返回 {表名: [ {列: 值}, ... ]}。"""
    out: dict[str, list[dict]] = {k: [] for k in TABLE_SCHEMAS}
    files = [
        project / "01-bronze-ddl/01-seed-connection.sql",
        project / "01-bronze-ddl/02-seed-table-mapping.sql",
        project / "07-export-ddl/00-seed-export-mapping.sql",
    ]
    for f in files:
        if not f.exists():
            continue
        txt = f.read_text(encoding="utf-8", errors="replace")
        for m in INSERT.finditer(txt):
            table = m.group(1)
            cols = TABLE_SCHEMAS.get(table)
            if not cols:
                continue
            vals = [_coerce(v) for v in _split_values(m.group(2))]
            if len(vals) != len(cols):
                continue
            out[table].append(dict(zip(cols, vals)))
    return out


def to_rows(seeds: dict[str, list[dict]], env: str = "sit"):
    """转成 Row 对象，按 env 过滤后建索引。"""
    from fake_spark import Row

    def index(rows: list[dict], key: str) -> dict[str, Row]:
        d = {}
        for r in rows:
            if r.get("env") != env:
                continue
            k = r.get(key)
            if k and k not in d:
                d[k] = Row(list(r.keys()), list(r.values()))
        return d

    return (
        index(seeds["t_table_mapping"], "mapping_key"),
        index(seeds["t_connection"], "logical_db"),
        index(seeds["t_export_mapping"], "mapping_key"),
    )