"""SQL 静态校验（用 sqlglot 以 Spark/Databricks 方言解析全部语句）。

能抓到纯正则抓不到的：语法不合法、UNION 分支列数不等、残留 MaxCompute 函数。
"""
from __future__ import annotations

import json
import re
import sys
from collections import Counter
from pathlib import Path

import sqlglot
from sqlglot import exp
from sqlglot.errors import ParseError, UnsupportedError

ROOT = Path(__file__).resolve().parent.parent
MAXMSG = 40
DIALECT = "databricks"      # Spark + Delta；比 spark 方言更能给出精确报错


def statements(text: str) -> list[str]:
    out, buf, depth, q, i, n = [], [], 0, None, 0, len(text)
    while i < n:
        ch = text[i]
        if q:
            buf.append(ch)
            if ch == q:
                q = None
            i += 1
            continue
        if ch in "'\"":
            q = ch
            buf.append(ch)
        elif text.startswith("--", i):
            j = text.find("\n", i)
            j = n if j < 0 else j
            buf.append(text[i:j])
            i = j
            continue
        elif ch == "(":
            depth += 1
            buf.append(ch)
        elif ch == ")":
            depth -= 1
            buf.append(ch)
        elif ch == ";" and depth == 0:
            s = "".join(buf).strip()
            if s:
                out.append(s)
            buf = []
        else:
            buf.append(ch)
        i += 1
    s = "".join(buf).strip()
    if s:
        out.append(s)
    return out


def strip_comments(sql: str) -> str:
    sql = re.sub(r"--[^\n]*", " ", sql)
    sql = re.sub(r"/\*.*?\*/", " ", sql, flags=re.S)
    return sql.strip()


def union_pairs(tree) -> tuple[list[tuple[int, int]], bool]:
    """逐个 UNION 返回 (左列数, 右列数)；含 select * 的分支记 -1。"""
    pairs, has_star = [], False
    for u in tree.find_all(exp.Union):
        counts = []
        for side in (u.this, u.expression):
            sel = side if isinstance(side, exp.Select) else (side.find(exp.Select) if side else None)
            if sel is None:
                counts.append(0)
                continue
            if any(isinstance(e, exp.Star) for e in sel.expressions):
                has_star = True
                counts.append(-1)
            else:
                counts.append(len(sel.expressions))
        pairs.append((counts[0], counts[1]))
    return pairs, has_star


def check_text(text: str) -> tuple[list[dict], int]:
    bad, total = [], 0
    for raw in statements(text):
        sql = strip_comments(raw)
        if not sql:
            continue
        total += 1
        try:
            tree = sqlglot.parse_one(sql, read=DIALECT)
        except ParseError as exc:
            bad.append({"kind": "parse", "detail": str(exc).split("\n")[0][:200],
                        "sql": sql[:200]})
            continue
        except (UnsupportedError, Exception) as exc:      # noqa: BLE001
            bad.append({"kind": "other", "detail": f"{type(exc).__name__}: {str(exc)[:160]}",
                        "sql": sql[:200]})
            continue

        pairs, has_star = union_pairs(tree)
        for lc, rc in pairs:
            if lc > 0 and rc > 0 and lc != rc:
                bad.append({"kind": "union", "detail": f"UNION 两侧列数 {lc} vs {rc}",
                            "sql": sql[:200]})
                break
        if has_star:
            bad.append({"kind": "star",
                        "detail": "UNION 分支含 select *（列数不可静态判定，规范 R-3.5 不推荐）",
                        "sql": sql[:200]})

        # 残留 MaxCompute 专有函数
        for pat, name in ((r"(?i)\bto_char\s*\(", "to_char"),
                          (r"(?i)\bdateadd\s*\(", "dateadd"),
                          (r"(?i)\bwm_concat\s*\(", "wm_concat")):
            if re.search(pat, sql):
                bad.append({"kind": "mcf", "detail": f"残留 {name}", "sql": sql[:200]})
                break
    return bad, total


def main() -> None:
    proj = sys.argv[1] if len(sys.argv) > 1 else "old"
    P = ROOT / proj
    allbad, total = [], 0
    for d in ("04-silver-jobs", "06-gold-jobs"):
        for f in sorted((P / d).glob("*.sql")):
            bad, n = check_text(f.read_text(encoding="utf-8", errors="replace"))
            total += n
            for b in bad:
                b["file"] = f"{d}/{f.name}"
                allbad.append(b)

    print(f"=== {proj} ===")
    print(f"语句 {total} 条，失败 {len(allbad)}")
    print(" 按类型:", dict(Counter(b["kind"] for b in allbad)))
    for b in allbad[:MAXMSG]:
        print(f"\n  [{b['kind']}] {b['file']}")
        print(f"    {b['detail']}")
        print(f"    SQL: {b['sql'][:150]}")

    (ROOT / f"{proj}-sqlcheck.json").write_text(
        json.dumps(allbad, ensure_ascii=False, indent=1), encoding="utf-8")


if __name__ == "__main__":
    main()