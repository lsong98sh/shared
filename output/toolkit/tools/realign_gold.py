"""Align a gold CTAS projection with the report contract.

修正历史问题：
1. 隐式别名（`expr alias`）被当成表达式一部分，追加 AS 后变成双别名 → 解析失败
2. 契约首列 id 是 AUTO_INCREMENT，DataWorks 不产出；按位置硬套会让所有值左移一列
3. UNION ALL 只给第一支补列，导致两支列数不等
"""
from __future__ import annotations

import json
import re
from pathlib import Path

_IDENT = r"[`\"\[]?[A-Za-z_]\w*[`\"\]]?"
_ALIAS = re.compile(rf"(?is)^(.*?)(?:\s+as\s+)({_IDENT})\s*$")
_IMPLICIT = re.compile(rf"(?is)^(.*\S)\s+({_IDENT})\s*$")
_CTAS = re.compile(
    rf"(?is)(CREATE\s+OR\s+REPLACE\s+TABLE\s+(?:{_IDENT}\s*\.\s*)?({_IDENT})[^\n]*?USING\s+DELTA\s+AS\s)")

# 这些词结尾时不能当隐式别名
_NOT_ALIAS = {"end", "null", "then", "else", "when", "and", "or", "not", "case",
              "true", "false", "distinct", "all", "asc", "desc"}


def load_contract(path: Path) -> dict[str, list[str]]:
    d = json.loads(path.read_text(encoding="utf-8"))
    out = {}
    for table, cols in d.get("tables", {}).items():
        out[table.lower()] = [c[0] for c in sorted(cols, key=lambda c: c[1])]
    return out


def contract_key(table: str) -> str:
    """gold_report_<db>_<report_table> -> <report_table>."""
    t = table.lower()
    if t.startswith("gold_report_"):
        parts = t.split("_")
        idx = [i for i, p in enumerate(parts) if p == "report"]
        if len(idx) >= 2:
            return "_".join(parts[idx[1]:])
    return t


def _strip_quotes(s: str) -> str:
    return s.strip().strip("`\"[]")


def _split_top(text: str) -> list[str]:
    items, buf, depth, q = [], [], 0, None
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
            items.append("".join(buf))
            buf = []
        else:
            buf.append(ch)
    if "".join(buf).strip():
        items.append("".join(buf))
    return items


def _find_top_keyword(text: str, word: str, start: int = 0) -> int:
    pat = re.compile(rf"(?i)\b{word}\b")
    depth, q, i = 0, None, start
    while i < len(text):
        ch = text[i]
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
        elif depth == 0 and pat.match(text, i) and (i == 0 or not (text[i - 1].isalnum() or text[i - 1] == "_")):
            return i
        i += 1
    return -1


def _split_union(text: str) -> tuple[list[str], list[str]]:
    """Split on top-level UNION [ALL]; returns (branches, separators)."""
    pat = re.compile(r"(?i)\bunion\s+(?:all\b|distinct\b)?")

    def scan(seg: str) -> list[int]:
        pos, depth, q, i = [], 0, None, 0
        while i < len(seg):
            ch = seg[i]
            if q:
                if ch == q:
                    q = None
                i += 1
                continue
            if ch in "'\"":
                q = ch
            elif ch == "(":
                depth += 1
            elif ch == ")":
                depth -= 1
            elif depth == 0:
                m = pat.match(seg, i)
                if m:
                    pos.append(i)
                    i = m.end()
                    continue
            i += 1
        return pos

    cuts = scan(text)
    if not cuts:
        return [text], []
    branches, seps, prev = [], [], 0
    for c in cuts:
        branches.append(text[prev:c])
        m = pat.match(text, c)
        seps.append(text[c:m.end()])
        prev = m.end()
    branches.append(text[prev:])
    return branches, seps


def _strip_alias(item: str) -> str:
    """剥掉别名；`expr alias AS x` 有两层，要循环剥。"""
    item = item.strip()
    for _ in range(3):
        m = _ALIAS.match(item)
        if m:
            item = m.group(1).strip()
            continue
        m = _IMPLICIT.match(item)
        if m:
            last = _strip_quotes(m.group(2)).lower()
            head = m.group(1).strip()
            if last not in _NOT_ALIAS and head and not head.endswith((",", "(", ".")) \
                    and not head.endswith((">", "<", "=", "+", "-", "*", "/")):
                item = head
                continue
        break
    return item


def _realias_branch(branch: str, columns: list[str]) -> tuple[str, str]:
    """Rewrite one SELECT branch's projection to the given column names."""
    sel = _find_top_keyword(branch, "select")
    if sel < 0:
        return branch, "no SELECT"
    proj_start = sel + len("select")
    frm = _find_top_keyword(branch, "from", proj_start)
    if frm < 0:
        return branch, "no FROM"
    proj = branch[proj_start:frm]
    if proj.strip().startswith("*"):
        return branch, "SELECT * 未改写"

    items = _split_top(proj)
    if not items:
        return branch, "empty projection"

    bodies = [_strip_alias(x) for x in items]
    n, m = len(bodies), len(columns)

    has_id = bool(columns) and columns[0].lower() == "id"
    expect = m - 1 if has_id else m
    first = bodies[0] if bodies else ""
    already_id = bool(re.search(r"(?i)\bid\b\s*$", first)) or _strip_quotes(first).lower() == "id"

    if has_id and already_id and n == m:
        # 源里已经有 id 列：直接 1:1
        out = [f"{b} AS `{columns[i]}`" for i, b in enumerate(bodies)]
        note = f"{n} 列 1:1（已含 id）"
    elif has_id and n == expect:
        # 源没有 id：补 NULL 占首位，其余 1:1
        out = [f"NULL AS `{columns[0]}`"] +               [f"{b} AS `{columns[i + 1]}`" for i, b in enumerate(bodies)]
        note = f"{n}->{m} 补 id"
    elif not has_id and n == m:
        out = [f"{b} AS `{columns[i]}`" for i, b in enumerate(bodies)]
        note = f"{n} 列 1:1"
    elif not has_id and n == m - 1:
        out = [f"{b} AS `{columns[i]}`" for i, b in enumerate(bodies)]
        out.append(f"NULL AS `{columns[-1]}`")
        note = f"{n}->{m} 末尾补 1 列"
    else:
        return branch, f"列数不匹配 n={n} 契约={m}(期望 {expect})，跳过"

    new = branch[:proj_start] + "\n  " + ",\n  ".join(out) + "\n" + branch[frm:]
    return new, note


def realign_statement(sql: str, columns: list[str]) -> tuple[str, str]:
    """Rewrite every top-level UNION branch of one CTAS to the same column set."""
    m = _CTAS.search(sql)
    if not m:
        return sql, ""
    head_end = m.end()

    # 只处理「AS 之后到该语句结束」的部分；语句结束由调用方切好
    body = sql[head_end:]
    branches, seps = _split_union(body)

    # 第一支决定目标列数；若某支列数与目标不等，统一补齐到目标
    target = columns
    first_branch = branches[0]
    sel = _find_top_keyword(first_branch, "select")
    if sel < 0:
        return sql, "no SELECT"
    frm = _find_top_keyword(first_branch, "from", sel + 6)
    n0 = len(_split_top(first_branch[sel + 6:frm])) if frm > 0 else 0
    if columns[0].lower() == "id" and n0 == len(columns) - 1:
        target = columns          # 会补 id
    elif n0 == len(columns):
        target = columns
    else:
        target = columns          # 统一按契约列数

    new_branches, notes = [], []
    for b in branches:
        nb, note = _realias_branch(b, target)
        new_branches.append(nb)
        notes.append(note)

    rebuilt = new_branches[0]
    for sep, nb in zip(seps, new_branches[1:]):
        rebuilt += sep + nb
    return sql[:head_end] + rebuilt, "; ".join(dict.fromkeys(notes))


def realign_sql(sql: str, contract: dict[str, list[str]]) -> tuple[str, list[str]]:
    notes: list[str] = []
    for m in list(_CTAS.finditer(sql)):
        table = _strip_quotes(m.group(2)).lower()
        cols = contract.get(table) or contract.get(contract_key(table))
        if not cols:
            notes.append(f"{table}: 契约缺失，跳过")
            continue
        start = m.start()
        nxt = _CTAS.search(sql, m.end())
        end = nxt.start() if nxt else len(sql)
        seg = sql[start:end]
        new_seg, note = realign_statement(seg, cols)
        if new_seg != seg:
            sql = sql[:start] + new_seg + sql[end:]
        notes.append(f"{table}: {note or 'ok'}")
    return sql, notes
