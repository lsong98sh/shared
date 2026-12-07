"""补 trunc 翻译：MaxCompute 的 trunc 是「数值截断」，Spark 的 trunc 只接受 (date, fmt)。

两种用法：
    trunc(x)           -> cast(x as bigint)                 （向零截断）
    trunc(x, 1)        -> cast(x * pow(10,1) as bigint) / pow(10,1)
    trunc(dt, 'MM')    -> 保持不动（Spark 的日期截断）
"""
from __future__ import annotations

import re

_NUM = re.compile(r"^-?\d+$")
_QUOTED = re.compile(r"^'[^']*'$|^\"[^\"]*\"$")


def _split_args(s: str) -> list[str]:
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
            out.append("".join(buf).strip())
            buf = []
        else:
            buf.append(ch)
    if "".join(buf).strip():
        out.append("".join(buf).strip())
    return out


def convert_trunc(text: str) -> tuple[str, int]:
    pat = re.compile(r"(?i)(?<![\w.])trunc\s*\(")
    out, pos, n = "", 0, 0
    while True:
        m = pat.search(text, pos)
        if not m:
            out += text[pos:]
            break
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

        args = _split_args(text[m.end():j])
        new = None

        if len(args) == 1:
            new = f"cast({args[0]} as bigint)"
        elif len(args) == 2:
            a, b = args
            if _QUOTED.match(b):
                new = None                      # 日期截断，Spark 原生支持
            elif _NUM.match(b):
                scale = int(b)
                if scale == 0:
                    new = f"cast({a} as bigint)"
                else:
                    f10 = f"pow(10, {scale})"
                    new = f"(cast(({a}) * {f10} as bigint) / {f10})"
            else:
                new = None

        if new is None:
            out += text[pos:j + 1]
            pos = j + 1
        else:
            out += text[pos:m.start()] + new
            pos = j + 1
            n += 1

    return out, n