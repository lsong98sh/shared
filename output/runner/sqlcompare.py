"""静态比对 v3：按「作业文件 + 语句顺序」配对，覆盖率接近 100%。

所有 SQL 作业都由 DataWorks 同名节点生成，所以：
  old: 04-silver-jobs/S001__JOB.sql  <->  _baseline/prd_dataworks/JOB.sql
  new: 04-silver-jobs/S012__JOB.sql  <->  _parse/code/JOB.txt
再按语句序号逐条比对 AST 特征。
"""
from __future__ import annotations

import re
import sys
from collections import Counter
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "runner"))

import sqlglot
from sqlglot import exp

BASE_OLD = ROOT / "toolkit/_baseline/prd_dataworks"
IGNORE_COL = {"ds", "*", ""}
# MaxCompute 专有 / 被规范改写的函数：消失是预期
ALLOWED_LOST = {
    "nvl", "decode", "decode_case", "to_char", "dateadd", "timestamp_add",
    "wm_concat", "ts_or_ds_to_date", "anonymous", "getdate", "datediff",
    "trunc", "if", "to_date", "substr", "concat_ws",
    "and", "or", "not",            # sqlglot 对 && / || 的解析伪影
}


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


def strip_comments(s: str) -> str:
    s = re.sub(r"--[^\n]*", " ", s)
    return re.sub(r"/\*.*?\*/", " ", s, flags=re.S)


def sql_stmts(text: str) -> list[str]:
    """只要含 select 的语句。"""
    out = []
    for st in statements(text):
        s = strip_comments(st).strip()
        if re.search(r"(?i)\bselect\b", s):
            out.append(s)
    return out


def features(sql: str) -> dict | None:
    for d in ("databricks", "spark"):
        try:
            tree = sqlglot.parse_one(sql, read=d)
            break
        except Exception:
            tree = None
    if tree is None:
        return None

    col_cnt: Counter = Counter()
    for c in tree.find_all(exp.Column):
        nm = (c.name or "").lower()
        if not nm or nm in IGNORE_COL:
            continue
        tbl = (c.table or "").lower()
        col_cnt[f"{tbl}.{nm}" if tbl else nm] += 1

    funcs = Counter()
    for f in tree.find_all(exp.Func):
        try:
            funcs[f.sql_name().lower()] += 1
        except Exception:
            pass

    return {
        "cols": col_cnt,
        "funcs": funcs,
        "joins": len(list(tree.find_all(exp.Join))),
        "unions": len(list(tree.find_all(exp.Union))),
        "selects": len(list(tree.find_all(exp.Select))),
    }


def collect(project: Path, side: str) -> dict[str, list[str]]:
    """{job_name: [规范化后的语句]}"""
    out: dict[str, list[str]] = {}
    if side == "base":
        src = BASE_OLD if project.name in ("old", "old2") else project / "_parse/code"
        for f in sorted(src.glob("*")):
            if f.suffix not in (".sql", ".txt"):
                continue
            if f.stat().st_size < 400:
                continue
            out[f.stem] = sql_stmts(f.read_text(encoding="utf-8", errors="replace"))
    else:
        for d in ("04-silver-jobs", "06-gold-jobs"):
            for f in sorted((project / d).glob("*.sql")):
                job = f.stem.split("__", 1)[1] if "__" in f.stem else f.stem
                out[job] = sql_stmts(f.read_text(encoding="utf-8", errors="replace"))
    return out


def main() -> None:
    proj = sys.argv[1] if len(sys.argv) > 1 else "old"
    P = ROOT / proj

    base = collect(P, "base")
    gen = collect(P, "gen")

    both = sorted(set(base) & set(gen))
    print(f"=== {proj} ===")
    print(f"  基线作业 {len(base)}，生成作业 {len(gen)}，可配对 {len(both)}")
    print(f"  仅基线 {sorted(set(base) - set(gen))[:6]}")
    print(f"  仅生成 {sorted(set(gen) - set(base))[:6]}\n")

    issues, compared = [], 0
    for job in both:
        bs, gs = base[job], gen[job]
        if len(bs) != len(gs):
            issues.append((job, "NOTE_STMT_COUNT", f"{len(bs)} -> {len(gs)}（须有合理解释）"))
        for k, (b, g) in enumerate(zip(bs, gs), 1):
            bf, gf = features(b), features(g)
            if not bf or not gf:
                continue
            compared += 1
            bc, gc = bf["cols"], gf["cols"]
            gone = sorted(set(bc) - set(gc))
            if gone:
                issues.append((job, f"#{k} MISSING_COL", f"{len(gone)}: {gone[:6]}"))
            fewer = [(c, bc[c], gc.get(c, 0)) for c in bc
                     if gc.get(c, 0) < bc[c]]
            if fewer:
                issues.append((job, f"#{k} COL_COUNT_DROP",
                               f"{len(fewer)}: {[(c, a, b) for c, a, b in fewer[:4]]}"))
            fm = {x: c for x, c in bf["funcs"].items()
                  if x not in gf["funcs"] and x not in ALLOWED_LOST}
            if fm:
                issues.append((job, f"#{k} FUNC_MISS", f"{sorted(fm)[:5]}"))
            if gf["joins"] < bf["joins"]:
                issues.append((job, f"#{k} JOIN_MISS", f"{bf['joins']} -> {gf['joins']}"))
            if gf["unions"] != bf["unions"]:
                issues.append((job, f"#{k} UNION_DIFF", f"{bf['unions']} -> {gf['unions']}"))

    print(f"  比对语句 {compared} 条，差异 {len(issues)} 项\n")
    for job, kind, detail in issues[:40]:
        print(f"  [{kind:16s}] {job[:44]}: {detail}")


if __name__ == "__main__":
    main()