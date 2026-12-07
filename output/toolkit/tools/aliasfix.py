"""给「gst_rate 百分比」表达式补别名 —— 只在 SELECT 投影区，不碰 GROUP BY。"""
from __future__ import annotations

import re

_EXPR = (
    r"concat\(\s*cast\(\s*cast\(\s*\w+\.gst_rate\s*\*\s*100\s+as\s+bigint\s*\)"
    r"\s*as\s+int\s*\)\s*,\s*'%'\s*\)"
)
_PAT = re.compile(rf"({_EXPR})(?!\s*(?:as\s+)?\w)", re.I)

_KW = re.compile(r"(?i)\b(select|from|where|group|order|having|union)\b")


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


def alias_gst_rate(text: str) -> tuple[str, int]:
    """递归处理每个 select 的投影区。"""
    total = 0
    # 先处理括号内部的 select
    i = 0
    while i < len(text):
        if text[i] != "(":
            i += 1
            continue
        end = _scope_end(text, i)
        inner = text[i + 1:end]
        if re.search(r"(?i)\bselect\b", inner):
            new_inner, n = alias_gst_rate(inner)
            if n:
                text = text[:i + 1] + new_inner + text[end:]
                total += n
                end = _scope_end(text, i)
        i = end + 1

    # 本层：select ... from 之间
    sel = _find_kw(text, "select")
    if sel < 0:
        return text, total
    frm = _find_kw(text, "from", sel + 6)
    if frm < 0:
        return text, total
    proj = text[sel + 6:frm]
    new_proj, n = _PAT.subn(lambda m: m.group(1) + " AS gst_rate", proj)
    if n:
        text = text[:sel + 6] + new_proj + text[frm:]
        total += n
    return text, total
