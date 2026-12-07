"""MaxCompute 日期函数 -> Spark：to_char / dateadd / to_date 模式串。"""
from __future__ import annotations

import re

# MaxCompute 与 Spark 的 datetime pattern 差异
_PAT_MAP = [
    ("yyyy", "yyyy"), ("yyyymm", "yyyyMM"),
    ("mi", "mm"),      # 分钟
    ("hh", "HH"),      # 24 小时制
    ("dd", "dd"), ("mm", "MM"), ("ss", "ss"),
]


def _spark_pattern(fmt: str) -> str:
    """把 MaxCompute 的 'yyyy-mm-dd hh:mi:ss' 转成 Spark 的 'yyyy-MM-dd HH:mm:ss'。"""
    # 只处理引号内的格式串，按最长匹配逐段替换
    out, i = [], 0
    low = fmt.lower()
    while i < len(fmt):
        for mc, sp in ((("yyyy"), "yyyy"), (("yyyymm"), "yyyyMM")):
            pass
        matched = False
        for mc in ("yyyymm", "yyyy", "mi", "hh", "dd", "mm", "ss", "yy"):
            if low.startswith(mc, i):
                out.append({"yyyymm": "yyyyMM", "yyyy": "yyyy", "mi": "mm",
                            "hh": "HH", "dd": "dd", "mm": "MM", "ss": "ss", "yy": "yy"}[mc])
                i += len(mc)
                matched = True
                break
        if not matched:
            out.append(fmt[i])
            i += 1
    return "".join(out)


def _split_args(s: str) -> list[str]:
    """Split function arguments at top level."""
    out, buf, depth, q = [], [], 0, None
    for ch in s:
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
    return [x.strip() for x in out]


def _rewrite_calls(text: str, name: str, render) -> tuple[str, int]:
    """Replace `name(...)` calls; render(args) -> new text or None to keep."""
    pat = re.compile(rf"(?i)(?<![\w.]){name}\s*\(")
    out, pos, n = "", 0, 0
    while True:
        m = pat.search(text, pos)
        if not m:
            out += text[pos:]
            break
        # 找配对右括号
        depth, q, j = 0, None, m.end() - 1
        while j < len(text):
            ch = text[j]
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
                    break
            j += 1
        if j >= len(text):
            out += text[pos:]
            break
        inner = text[m.end():j]
        new = render(_split_args(inner))
        if new is None:
            out += text[pos:m.end()]
            pos = m.end()
            continue
        out += text[pos:m.start()] + new
        pos = j + 1
        n += 1
    return out, n


def convert_date_functions(text: str) -> tuple[str, int]:
    """to_char / dateadd / to_date 统一改写。"""
    n_total = 0

    # to_char(expr, 'fmt')  -> date_format(expr, 'spark-fmt')
    def _to_char(args):
        if len(args) == 1:
            # MaxCompute 的 to_char(x) 就是转字符串
            return f"cast({args[0]} as string)"
        if len(args) != 2:
            return None
        expr, fmt = args
        q = fmt.strip()
        if len(q) >= 2 and q[0] in "'\"":
            inner = q[1:-1]
            return f"date_format({expr}, '{_spark_pattern(inner)}')"
        return f"date_format({expr}, {fmt})"

    text, n = _rewrite_calls(text, "to_char", _to_char)
    n_total += n

    # dateadd(dt, delta, 'dd') -> date_add(dt, delta)；其余单位保留 date_add
    def _dateadd(args):
        if len(args) == 3:
            dt, delta, unit = args
            u = unit.strip().strip("'\"")
            if u.lower() in ("dd", "day", "d"):
                return f"date_add({dt}, {delta})"
            if u.lower() in ("mm", "month", "m"):
                return f"add_months({dt}, {delta})"
            if u.lower() in ("yyyy", "year", "y"):
                return f"add_months({dt}, ({delta}) * 12)"
            return f"date_add({dt}, {delta})"
        return None

    text, n = _rewrite_calls(text, "dateadd", _dateadd)
    n_total += n

    # to_date(x, 'yyyy-mm-dd hh:mi:ss') -> to_timestamp(x, 'yyyy-MM-dd HH:mm:ss')
    def _to_date(args):
        if len(args) != 2:
            return None
        expr, fmt = args
        q = fmt.strip()
        if len(q) >= 2 and q[0] in "'\"":
            inner = q[1:-1]
            low = inner.lower()
            if any(k in low for k in ("hh", "mi", "ss", ":")):
                return f"to_timestamp({expr}, '{_spark_pattern(inner)}')"
            return f"to_date({expr}, '{_spark_pattern(inner)}')"
        return None

    text, n = _rewrite_calls(text, "to_date", _to_date)
    n_total += n

    return text, n_total
