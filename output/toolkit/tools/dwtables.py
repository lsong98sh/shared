"""从 dataworks-new/src/tables/*.xml 解析 DataWorks 表 DDL，得到「表名 -> 列序」。

用途：DataWorks 的 insert overwrite 按位置写预建表，列名由 DDL 保证；
Fabric 改成 CTAS 后列名来自 SELECT 别名，必须按 DW 列序补别名。
"""
from __future__ import annotations

import re
from pathlib import Path

_CREATE = re.compile(r"CREATE\s+TABLE[^(]*\((.*?)\)\s*STORED\s+AS", re.S | re.I)
_NAME = re.compile(r"^[`\"]?([A-Za-z_]\w*)[`\"]?\s+[A-Za-z]")


def _unescape(s: str) -> str:
    return (s.replace("\\n", "\n").replace("\\t", " ").replace("\\r", " ")
             .replace('\\"', '"').replace("\\'", "'"))


def _split_cols(body: str) -> list[str]:
    out, buf, depth, q = [], [], 0, None
    for ch in body:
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
        elif ch == "," and depth == 0:
            out.append("".join(buf))
            buf = []
        else:
            buf.append(ch)
    if "".join(buf).strip():
        out.append("".join(buf))
    return out


def parse_file(path: Path) -> tuple[str, list[str]] | None:
    t = _unescape(path.read_text(encoding="utf-8", errors="replace"))
    m = _CREATE.search(t)
    if not m:
        return None
    cols = []
    for part in _split_cols(m.group(1)):
        nm = _NAME.match(part.strip())
        if nm:
            cols.append(nm.group(1))
    # DataWorks 用 partition(ds) 写入，ds 不出现在 SELECT 里，映射时应排除
    cols = [c for c in cols if c.lower() != "ds"]
    if not cols:
        return None
    return path.stem.lower(), cols


def load(tables_dir: Path) -> dict[str, list[str]]:
    out: dict[str, list[str]] = {}
    for f in tables_dir.glob("*.xml"):
        r = parse_file(f)
        if r:
            out[r[0]] = r[1]
    return out
