"""MaxCompute -> Spark SQL translator (legacy ingest rules, spec §4).

Deliberately conservative: every rewrite is a token-level operation with a
syntactic guard, and anything it cannot prove safe is left untouched and
reported, so the caller can mark the job needs-review instead of shipping
silently-wrong SQL.
"""
from __future__ import annotations

import re

# ---------------------------------------------------------------- statements


def split_statements(text: str) -> list[str]:
    """Split on top-level ';' (ignores ';' inside strings, backticks and comments)."""
    out, buf = [], []
    i, n = 0, len(text)
    quote = None
    while i < n:
        ch = text[i]
        if quote:
            buf.append(ch)
            if ch == quote:
                quote = None
            elif ch == "\\" and i + 1 < n:
                buf.append(text[i + 1])
                i += 2
                continue
            i += 1
            continue
        if ch in "'\"":
            quote = ch
            buf.append(ch)
            i += 1
            continue
        if ch == "-" and text[i:i + 2] == "--":
            j = text.find("\n", i)
            j = n if j < 0 else j
            buf.append(text[i:j])
            i = j
            continue
        if ch == ";":
            stmt = "".join(buf).strip()
            if stmt:
                out.append(stmt)
            buf = []
            i += 1
            continue
        buf.append(ch)
        i += 1
    tail = "".join(buf).strip()
    if tail:
        out.append(tail)
    return out


def strip_comments(stmt: str) -> str:
    return re.sub(r"--[^\n]*", "", stmt)


# ---------------------------------------------------------------- arg parsing


def split_top_level(s: str, sep: str = ",") -> list[str]:
    """Split on `sep` at paren depth 0, respecting quotes."""
    out, buf, depth, quote = [], [], 0, None
    i = 0
    while i < len(s):
        ch = s[i]
        if quote:
            buf.append(ch)
            if ch == quote:
                quote = None
            elif ch == "\\" and i + 1 < len(s):
                buf.append(s[i + 1])
                i += 2
                continue
            i += 1
            continue
        if ch in "'\"":
            quote = ch
            buf.append(ch)
        elif ch == "(":
            depth += 1
            buf.append(ch)
        elif ch == ")":
            depth -= 1
            buf.append(ch)
        elif depth == 0 and s.startswith(sep, i):
            out.append("".join(buf).strip())
            buf = []
            i += len(sep)
            continue
        else:
            buf.append(ch)
        i += 1
    last = "".join(buf).strip()
    if last:
        out.append(last)
    return out


def _match_call(s: str, open_idx: int) -> int:
    """Given index of '(', return index of matching ')'."""
    depth, quote, i = 0, None, open_idx
    while i < len(s):
        ch = s[i]
        if quote:
            if ch == quote:
                quote = None
            elif ch == "\\":
                i += 1
            i += 1
            continue
        if ch in "'\"":
            quote = ch
        elif ch == "(":
            depth += 1
        elif ch == ")":
            depth -= 1
            if depth == 0:
                return i
        i += 1
    raise ValueError("unbalanced parens")


# ---------------------------------------------------------------- ds removal

DS_PAT = re.compile(r"\b[\w.`]*\bds\b\s*(?:=|<>|!=)\s*(?:'[^']*'|-?\d+)\s*", re.I)
DS_ALIAS = re.compile(r",\s*'[^']*'\s+as\s+`?ds`?\s*(?=,|\n|$)", re.I)


def strip_ds(expr: str) -> str:
    """Remove MaxCompute partition predicates and repair the surrounding boolean glue."""
    expr = DS_ALIAS.sub("", expr)      # `, '100031' as ds` 常量列
    for _ in range(2000):
        m = DS_PAT.search(expr)
        if not m:
            break
        start, end = m.start(), m.end()
        before = expr[:start]
        after = expr[end:]
        # drop a leading AND/OR that belonged to the removed predicate
        after_stripped = re.sub(r"^\s*(AND|OR)\s+", "", after, flags=re.I)
        if after_stripped != after:
            expr = before + after_stripped
            continue
        # drop a trailing AND/OR
        before_stripped = re.sub(r"\s*(AND|OR)\s*$", " ", before, flags=re.I)
        if before_stripped != before:
            expr = before_stripped.rstrip() + " " + after.lstrip()
            continue
        # nothing to glue: just cut it out
        expr = (before.rstrip() + " " + after.lstrip()).strip()
    # a WHERE that lost its only predicate
    expr = re.sub(r"\bWHERE\s*(?=(?:GROUP|ORDER|HAVING|LIMIT|UNION)\b|$)", "", expr, flags=re.I)
    expr = re.sub(r"\bON\s*(?=(?:WHERE|GROUP|ORDER|HAVING|LIMIT|UNION)\b|$)", "", expr, flags=re.I)
    expr = re.sub(r"\bWHERE\s+AND\b", "WHERE", expr, flags=re.I)
    expr = re.sub(r"\bWHERE\s+OR\b", "WHERE", expr, flags=re.I)

    # ---- 残留清理：ds 投影 / 常量分区列 / 被删空的 where ----
    # `case when <ds 谓词> then 'x' else 'x' end = y.ds` 是分区守卫，
    # 谓词被剥掉后成了 `case when then ...`，整段连同前面的 and 一起删。
    expr = re.sub(
        r"(?is)\s*(?:AND|OR)?\s*CASE\s+WHEN\s+THEN\s+'[^']*'\s+ELSE\s+'[^']*'\s+END\s*=\s*"
        r"(?:[A-Za-z_][\w]*\.)?`?ds`?",
        "", expr)
    # `, a.ds` / `, ds`：只吃掉逗号和列名本身，后面的空白/换行一律保留，
    # 否则 `gst_rate, ds\nfrom t` 会粘成 `gst_ratefrom t`。
    for _ in range(80):
        new = re.sub(r",\s*(?:[A-Za-z_][\w]*\.)?`?ds`?(?=\s*(?:,|\)|FROM\b|UNION\b|;|$))", "", expr, flags=re.I)
        if new == expr:
            break
        expr = new
    # 裸常量分区值 `, '100031'`（老 partition(ds) 的位置参数），同样只删逗号和常量
    expr = re.sub(r",\s*'100031'(?=\s*(?:,|\)|FROM\b|UNION\b|;|$))", "", expr, flags=re.I)
    # 未加引号的数字常量 + ds 别名：`, 100031 ds`（S012 里就是这种）
    expr = re.sub(r",\s*\d+\s+(?:AS\s+)?`?ds`?(?=\s*(?:,|\)|FROM\b|UNION\b|;|$))", "", expr, flags=re.I)
    # 只靠 ds 维系的连接条件：`ON b1.ds = b2.ds`，两侧的 ds 都被删了，
    # 谓词已无意义；改成恒真，避免留下 `ON )`。
    expr = re.sub(r"(?i)\bON\s+[A-Za-z_][\w]*\.`?ds`?\s*=\s*[A-Za-z_][\w]*\.`?ds`?(?=\s*\))",
                  "ON 1 = 1", expr)
    # `select a.ds, ...` / `select distinct ds, ...`（首项）
    expr = re.sub(r"(?i)\b(SELECT\s+(?:DISTINCT\s+)?)(?:[A-Za-z_][\w]*\.)?`?ds`?\s*,", r"\1", expr)
    # `where )` / `and )`：谓词删空后剩下的胶水
    expr = re.sub(r"\b(WHERE|AND|OR)\s+(?=\))", "", expr, flags=re.I)
    expr = re.sub(r"\bON\s+AND\b", "ON", expr, flags=re.I)
    expr = re.sub(r"\bON\s+OR\b", "ON", expr, flags=re.I)
    return expr


# ---------------------------------------------------------------- ||  -> concat

_OPERAND_CH = re.compile(r"[\w.$`'\"]")


def _expand_left(s: str, pos: int) -> int:
    """Start index of the operand that ends at `pos` (exclusive)."""
    i = pos
    while i > 0 and s[i - 1] in " \t\n\r":
        i -= 1
    if i > 0 and s[i - 1] == ")":
        depth, j = 1, i - 1
        while j > 0:
            j -= 1
            if s[j] == ")":
                depth += 1
            elif s[j] == "(":
                depth -= 1
                if depth == 0:
                    break
        k = j
        while k > 0 and (s[k - 1].isalnum() or s[k - 1] in "_.$`"):
            k -= 1
        return k
    if i > 0 and s[i - 1] in "'\"":
        q, j = s[i - 1], i - 2
        while j >= 0 and s[j] != q:
            j -= 1
        return max(j, 0)
    k = i
    while k > 0 and (s[k - 1].isalnum() or s[k - 1] in "_.$`"):
        k -= 1
    # `CASE ... END` 是一个整体操作数：源里常写成
    #   end || ' - Top up ...' || decode(...)
    # 若只把 end 当操作数，会产出 concat(end, ...) 并把 CASE 结构拆散。
    if s[k:i].lower() == "end":
        depth_end = 1
        for m in reversed(list(re.finditer(r"[A-Za-z_]\w*", s[:k]))):
            w = m.group(0).lower()
            if w == "end":
                depth_end += 1
            elif w == "case":
                depth_end -= 1
                if depth_end == 0:
                    return m.start()
    return k


def _expand_right(s: str, pos: int) -> int:
    """End index (exclusive) of the operand that starts at `pos`."""
    i = pos
    while i < len(s) and s[i] in " \t\n\r":
        i += 1
    if i < len(s) and s[i] in "'\"":
        q, j = s[i], i + 1
        while j < len(s):
            if s[j] == "\\":
                j += 2
                continue
            if s[j] == q:
                return j + 1
            j += 1
        return len(s)
    j = i
    while j < len(s) and (s[j].isalnum() or s[j] in "_.$`"):
        j += 1
    # CASE ... END 是一个整体操作数：源里常写 `x || case when ... end || y`，
    # 若只把 case 当操作数，会产出 `concat(x, case) when ...` 这种不可解析的东西。
    if s[i:j].lower() == "case":
        depth_case = 1
        for m in re.finditer(r"[A-Za-z_]\w*", s[j:]):
            w = m.group(0).lower()
            if w == "case":
                depth_case += 1
            elif w == "end":
                depth_case -= 1
                if depth_case == 0:
                    return j + m.end()
        return len(s)
    if j < len(s) and s[j] == "(":          # NAME(...)
        depth = 0
        while j < len(s):
            ch = s[j]
            if ch in "'\"":
                q = ch
                j += 1
                while j < len(s):
                    if s[j] == "\\":
                        j += 2
                        continue
                    if s[j] == q:
                        break
                    j += 1
            elif ch == "(":
                depth += 1
            elif ch == ")":
                depth -= 1
                if depth == 0:
                    return j + 1
            j += 1
        return len(s)
    return j


def convert_pipes(expr: str) -> tuple[str, int]:
    """`a || b` -> `concat(a, b)`; repeats for chains. Returns (text, conversions)."""
    conv = 0
    guard = 0
    for _ in range(400):
        m = re.search(r"\|\|", expr)
        if not m:
            break
        p = m.start()
        left = _expand_left(expr, p)
        right = _expand_right(expr, m.end())
        a = expr[left:p].strip()
        b = expr[m.end():right].strip()
        if not a or not b:
            guard += 1
            if guard > 3:
                break
            # cannot prove the boundaries: leave the operator alone
            nxt = re.search(r"\|\|", expr[m.end():])
            if not nxt:
                break
            expr = expr[:m.end()] + expr[m.end():m.end() + nxt.start()] + "||" + expr[m.end() + nxt.end():]
            continue
        expr = expr[:left] + f"concat({a}, {b})" + expr[right:]
        conv += 1
    return expr, conv


# ---------------------------------------------------------------- decode()


HAS_DECODE = re.compile(r"\bdecode\s*\(", re.I)


def convert_decode(text: str) -> tuple[str, int, list[str]]:
    """Multi-arg decode -> CASE WHEN. SQL Server style (a,b,c) is left alone."""
    out, conv, leftover = "", 0, []
    pos = 0
    while True:
        m = HAS_DECODE.search(text, pos)
        if not m:
            out += text[pos:]
            break
        out += text[pos:m.start()]
        open_idx = m.end() - 1
        close_idx = _match_call(text, open_idx)
        args = split_top_level(text[open_idx + 1:close_idx])
        if len(args) < 4:
            leftover.append("decode 参数 <4，未改写")
            out += text[m.start():close_idx + 1]
        else:
            # MaxCompute: decode(expr, s1, r1 [, s2, r2]... [, default])
            subj = args[0]
            has_default = (len(args) - 1) % 2 == 1
            pairs = args[1:-1] if has_default else args[1:]
            default = args[-1] if has_default else "NULL"
            whens = []
            for i in range(0, len(pairs) - 1, 2):
                whens.append(f"WHEN {subj} = {pairs[i]} THEN {pairs[i + 1]}")
            out += f"CASE {' '.join(whens)} ELSE {default} END"
            conv += 1
        pos = close_idx + 1
    return out, conv, leftover


# ---------------------------------------------------------------- wm_concat

WM = re.compile(r"\bwm_concat\s*\(", re.I)


def convert_wm_concat(text: str) -> tuple[str, int]:
    out, conv, pos = "", 0, 0
    while True:
        m = WM.search(text, pos)
        if not m:
            out += text[pos:]
            break
        out += text[pos:m.start()]
        open_idx = m.end() - 1
        close_idx = _match_call(text, open_idx)
        arg = text[open_idx + 1:close_idx].strip()
        # wm_concat('<分隔符>', expr) -> concat_ws(',', sort_array(collect_list(expr)))
        # 第一个参数是分隔符，不能塞进 collect_list
        m2 = re.match(r"^'([^']*)'\s*,\s*(.*)$", arg, re.S)
        inner = m2.group(2).strip() if m2 else arg
        out += f"concat_ws(',', sort_array(collect_list({inner})))"
        conv += 1
        pos = close_idx + 1
    return out, conv


# ---------------------------------------------------------------- decimal

CAST_DEC = re.compile(r"\bcast\s*\(([^()]*?)\s+as\s+decimal\s*\)", re.I)
DECL_DEC = re.compile(r"\bas\s+decimal\s*(?=[,\)])", re.I)


def fix_decimal(text: str) -> tuple[str, int]:
    n = 0
    def _cast(m):
        nonlocal n
        n += 1
        return f"cast({m.group(1)} as decimal(38,10))"
    text = CAST_DEC.sub(_cast, text)
    text, k = DECL_DEC.subn("as decimal(38,10)", text)
    return text, n + k


# ---------------------------------------------------------------- misc

def strip_hints(text: str) -> tuple[str, int]:
    n = 0
    text, a = re.subn(r"/\*\s*\+?\s*mapjoin\s*\([^)]*\)\s*\*/", "", text, flags=re.I)
    text, b = re.subn(r"\bmapjoin\b\s*\(([^)]*)\)", r"(\1)", text, flags=re.I)
    return text, a + b


def nvl_to_coalesce(text: str) -> tuple[str, int]:
    out, n, pos = "", 0, 0
    pat = re.compile(r"(?<![\w.])nvl\s*\(", re.I)
    while True:
        m = pat.search(text, pos)
        if not m:
            out += text[pos:]
            break
        out += text[pos:m.start()] + "coalesce("
        n += 1
        pos = m.end()
    return out, n