"""v3：支持派生表 `(select ...) alias` 的列推断，让 `select *` / `alias.*` 都能展开。"""
from __future__ import annotations

import re

_ALIAS_DEF = re.compile(r"(?i)\b(?:from|join)\s+([\w.`]+)\s+(?:as\s+)?([A-Za-z_]\w*)")
_STAR_ALIAS = re.compile(r"(?i)(?<![\w.])([A-Za-z_]\w*)\.\*")
_KW = {"on", "where", "join", "left", "right", "inner", "outer", "group", "order",
       "union", "having", "limit", "as", "cross", "full", "using", "lateral"}


def _norm(name: str) -> str:
    return name.strip().strip("`\"").split(".")[-1].lower()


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


def _find_kw(s: str, word: str, start: int = 0) -> int:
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


def _scope_end(s: str, open_idx: int) -> int:
    depth, q, i = 0, None, open_idx
    while i < len(s):
        ch = s[i]
        if q:
            if ch == q:
                q = None
        elif ch in "'\"":
            q = ch
        elif ch == "(":
            depth += 1
        elif ch == ")":
            depth -= 1
            if depth == 0:
                return i
        i += 1
    return len(s)


def _proj_names(inner: str) -> list[str] | None:
    """从一个 select 的投影里取列名；取不全就返回 None。"""
    sel = _find_kw(inner, "select")
    if sel < 0:
        return None
    frm = _find_kw(inner, "from", sel + 6)
    proj = inner[sel + 6: frm if frm > 0 else len(inner)]
    names = []
    for item in _split_top(proj):
        item = item.strip()
        m = re.search(r"(?i)\bas\s+`?(\w+)`?\s*$", item)
        if m:
            names.append(m.group(1))
            continue
        m = re.match(r"^`?(\w+)`?$", item)
        if m:
            names.append(m.group(1))
            continue
        m = re.match(r"^`?\w+`?\s*\.\s*`?(\w+)`?$", item)
        if m:
            names.append(m.group(1))
            continue
        # 隐式别名：`... end payment_mode` / `... ) total`
        m = re.search(r"(?i)(?<![\w.])([A-Za-z_]\w*)\s*$", item)
        if m:
            last = m.group(1).lower()
            head = item[:m.start()].rstrip()
            if last not in _NOT_ALIAS and head and not head.endswith(
                    ("(", ".", ",", "+", "-", "*", "/", "=", "<", ">", "|")):
                names.append(m.group(1))
                continue
        return None
    return names


def _derived_map(body: str) -> dict[str, list[str]]:
    """`(select ...) alias` -> {alias: 列名}。"""
    out: dict[str, list[str]] = {}
    for i, ch in enumerate(body):
        if ch != "(":
            continue
        end = _scope_end(body, i)
        inner = body[i + 1:end]
        if not re.match(r"(?is)\s*select\b", inner):
            continue
        tail = body[end + 1:]
        m = re.match(r"(?is)\s*(?:as\s+)?([A-Za-z_]\w*)", tail)
        if not m:
            continue
        alias = m.group(1)
        if alias.lower() in _KW or alias.lower() == "select":
            continue
        names = _proj_names(inner)
        if names:
            out.setdefault(alias, names)
    return out


_NOT_ALIAS = {"end", "null", "then", "else", "when", "and", "or",
              "not", "case", "true", "false", "distinct", "all"}

_CTE = re.compile(r"(?i)(\w+)\s+as\s*\(")


def _cte_map(body: str) -> dict[str, list[str]]:
    """`with name as (select ...)` -> {name: 列名}。"""
    out: dict[str, list[str]] = {}
    for m in _CTE.finditer(body):
        name = m.group(1)
        if name.lower() in ("select", "from", "where", "join"):
            continue
        open_idx = m.end() - 1
        end = _scope_end(body, open_idx)
        inner = body[open_idx + 1:end]
        if not re.match(r"(?is)\s*select\b", inner):
            continue
        names = _proj_names(inner)
        if names:
            out.setdefault(name, names)
    return out


def _expand_bare_star(seg: str, registry: dict[str, list[str]],
                      derived: dict[str, list[str]]) -> tuple[str, int]:
    n = 0
    pat = re.compile(r"(?i)\bselect\s+\*\s*(?=from\b)")
    for _ in range(400):
        m = pat.search(seg)
        if not m:
            return seg, n
        tail = seg[m.end():]
        fm = re.match(r"(?is)from\s+([\w.`]+)", tail)
        cols = None
        if fm:
            cols = registry.get(_norm(fm.group(1)))
        else:
            dm = re.match(r"(?is)from\s*\(", tail)
            if dm:
                open_idx = m.end() + dm.end() - 1
                close = _scope_end(seg, open_idx)
                am = re.match(r"(?is)\s*(?:as\s+)?([A-Za-z_]\w*)", seg[close + 1:])
                if am:
                    cols = derived.get(am.group(1))
        if not cols:
            seg = seg[:m.start()] + "\x00" + seg[m.end():]
            continue
        seg = seg[:m.start()] + "select " + ", ".join(f"`{c}`" for c in cols) + " " + seg[m.end():]
        n += 1
    return seg.replace("\x00", "*"), n


def expand(body: str, registry: dict[str, list[str]],
           extra_aliases: dict[str, list[str]] | None = None) -> tuple[str, int]:
    total = 0
    for _ in range(8):
        changed = False
        i = 0
        while i < len(body):
            if body[i] != "(":
                i += 1
                continue
            end = _scope_end(body, i)
            inner = body[i + 1:end]
            if not re.search(r"(?i)\bselect\b", inner):
                i = end + 1
                continue
            _dm = {**(extra_aliases or {}), **_cte_map(body), **_derived_map(body)}
            new_inner, n = _expand_bare_star(inner, registry, _dm)
            if n:
                body = body[:i + 1] + new_inner + body[end:]
                total += n
                changed = True
                end = _scope_end(body, i)
            i = end + 1
        if not changed:
            break

    derived = {**(extra_aliases or {}), **_cte_map(body), **_derived_map(body)}
    body, n = _expand_bare_star(body, registry, derived)
    total += n

    for _ in range(400):
        alias_cols: dict[str, list[str]] = {}
        local = {**_cte_map(body), **_derived_map(body), **(extra_aliases or {})}
        lookup = {**registry, **local}
        for m in _ALIAS_DEF.finditer(body):
            tbl, alias = _norm(m.group(1)), m.group(2)
            if alias.lower() in _KW:
                continue
            cols = lookup.get(tbl) or local.get(m.group(1).strip().strip("`\""))
            if cols:
                alias_cols.setdefault(alias, cols)
        for a, cols in {**(extra_aliases or {}), **_cte_map(body), **_derived_map(body)}.items():
            alias_cols.setdefault(a, cols)

        done = False
        for m in list(_STAR_ALIAS.finditer(body)):
            cols = alias_cols.get(m.group(1))
            if not cols:
                continue
            repl = ", ".join(f"{m.group(1)}.`{c}`" for c in cols)
            body = body[:m.start()] + repl + body[m.end():]
            total += 1
            done = True
            break
        if not done:
            break

    return body, total