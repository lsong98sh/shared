"""把 SELECT * / alias.* 展开成显式列（规范 R-3.5）。

列清单来源：同一作业内更早创建的表的 CTAS 投影别名，以及 01-bronze-ddl 的建表列。
"""
from __future__ import annotations

import re
from pathlib import Path

_ALIAS_DEF = re.compile(r"(?i)\b(?:from|join)\s+([\w.`]+)\s+(?:as\s+)?([A-Za-z_]\w*)")
_STAR = re.compile(r"(?i)(?<![\w.])([A-Za-z_]\w*)\.\*")
_BARE = re.compile(r"(?i)\bselect\s+\*\s*(?=from\b)")


def parse_projection_aliases(sql: str) -> list[str]:
    """从一个 CREATE OR REPLACE ... AS select ... 里取列名（取别名）。"""
    m = re.search(r"(?is)CREATE\s+OR\s+REPLACE\s+TABLE\s+[\w.`]+\s+USING\s+DELTA\s+AS\s(.*)$", sql)
    if not m:
        return []
    body = m.group(1)
    sel = _find_kw(body, "select", 0)
    if sel < 0:
        return []
    frm = _find_kw(body, "from", sel + 6)
    if frm < 0:
        return []
    items = _split_top(body[sel + 6:frm])
    out = []
    for it in items:
        mm = re.search(r"(?i)\bas\s+[`\"]?(\w+)[`\"]?\s*$", it.strip())
        if mm:
            out.append(mm.group(1))
    return out


def _find_kw(s: str, word: str, start: int) -> int:
    pat = re.compile(rf"(?i)\b{word}\b")
    depth, q, i = 0, None, start
    while i < len(s):
        ch = s[i]
        if q:
            if ch == q:
                q = None
            i += 1
            continue
        if ch in "'\"":
            q = ch
            i += 1
            continue
        if ch == "(":
            depth += 1
        elif ch == ")":
            depth -= 1
        elif depth == 0 and pat.match(s, i) and (i == 0 or not (s[i - 1].isalnum() or s[i - 1] == "_")):
            return i
        i += 1
    return -1


def _split_top(text: str) -> list[str]:
    out, buf, depth, q = [], [], 0, None
    for ch in text:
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


def _norm(name: str) -> str:
    return name.strip().strip("`\"").split(".")[-1].lower()


def expand(body: str, registry: dict[str, list[str]]) -> tuple[str, int]:
    """Replace alias.* / bare * using the registry. Returns (sql, n_expanded)."""
    alias_map = {}
    for m in _ALIAS_DEF.finditer(body):
        tbl, alias = _norm(m.group(1)), m.group(2)
        # 排除 SELECT ... FROM 中的关键字误配
        if alias.lower() in ("on", "where", "join", "left", "right", "inner", "outer",
                             "group", "order", "union", "having", "limit", "as"):
            continue
        alias_map[alias] = tbl

    n = 0

    def _repl(m):
        nonlocal n
        alias = m.group(1)
        tbl = alias_map.get(alias)
        cols = registry.get(tbl) if tbl else None
        if not cols:
            return m.group(0)
        n += 1
        return ", ".join(f"{alias}.`{c}`" for c in cols)

    out = _STAR.sub(_repl, body)

    # 裸 select *
    if _BARE.search(out):
        frm = _find_kw(out, "from", 0)
        if frm > 0:
            head = out[:frm]
            tail = out[frm:]
            m2 = re.search(r"(?i)\bfrom\s+([\w.`]+)", tail)
            tbl = _norm(m2.group(1)) if m2 else ""
            cols = registry.get(tbl)
            if cols:
                head = re.sub(r"(?i)\bselect\s+\*\s*$", "select " + ", ".join(f"`{c}`" for c in cols) + " ", head)
                out = head + tail
                n += 1

    return out, n


def load_bronze_columns(ddl_dir: Path) -> dict[str, list[str]]:
    """从 01-bronze-ddl 的建表脚本取列名。"""
    out: dict[str, list[str]] = {}
    if not ddl_dir.exists():
        return out
    for f in ddl_dir.rglob("*.sql"):
        t = f.read_text(encoding="utf-8", errors="replace")
        m = re.search(r"(?is)CREATE\s+TABLE\s+IF\s+NOT\s+EXISTS\s+[\w.`]*?`?(\w+)`?\s*\((.*)\)\s*USING\s+DELTA", t)
        if not m:
            continue
        cols = []
        for line in m.group(2).splitlines():
            mm = re.match(r"\s*`(\w+)`\s", line)
            if mm and not mm.group(1).startswith("_"):
                cols.append(mm.group(1))
        if cols:
            out[m.group(1).lower()] = cols
    return out

_GOLD_DDL = re.compile(
    r"(?is)CREATE\s+TABLE\s+IF\s+NOT\s+EXISTS\s+(?:`[\w]+`\.)?`?(\w+)`?\s*\((.*?)\)\s*(?:ENGINE|USING)")


def load_project_columns(project: Path) -> dict[str, list[str]]:
    """从 01-bronze-ddl / 05-gold-ddl / 07-export-ddl 取全部表的列清单。"""
    out: dict[str, list[str]] = dict(load_bronze_columns(project / "01-bronze-ddl"))
    head = re.compile(
        r"(?is)CREATE\s+TABLE\s+IF\s+NOT\s+EXISTS\s+(?:`?[\w]+`?\s*\.\s*)?`?(\w+)`?\s*\(")
    for sub in ("03-silver-ddl", "05-gold-ddl", "07-export-ddl"):
        d = project / sub
        if not d.exists():
            continue
        for f in d.glob("*.sql"):
            txt = f.read_text(encoding="utf-8", errors="replace")
            for m in head.finditer(txt):
                tbl = m.group(1).lower()
                # 从 '(' 起配对取列体
                depth, i = 0, m.end() - 1
                while i < len(txt):
                    if txt[i] == "(":
                        depth += 1
                    elif txt[i] == ")":
                        depth -= 1
                        if depth == 0:
                            break
                    i += 1
                body = txt[m.end():i]
                cols = []
                for line in body.splitlines():
                    mm = re.match(r"\s*`(\w+)`\s", line)
                    if mm and not mm.group(1).startswith("_"):
                        cols.append(mm.group(1))
                if cols:
                    out[tbl] = cols
    return out
