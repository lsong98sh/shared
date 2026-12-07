"""Classify the silver/gold column-count mismatches.

对每张「跳过」的表，比较三个数字：
  ours  : 我们生成的 CTAS 投影项数
  base  : DataWorks 基线同一张表的 insert 语句投影项数
  dw    : DataWorks 建表 DDL 列数（已排除 ds）
从而判断是「翻译丢列」还是「DW 表本身多一列（如 id）」。
"""
from __future__ import annotations

import re
import sys
from collections import Counter
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "toolkit/tools"))
import realign_gold as R  # noqa: E402
import dwtables  # noqa: E402

DW = dwtables.load(ROOT.parent / "dataworks-new/src/tables")
BASE_DIR = ROOT / "toolkit/_baseline/prd_dataworks"

CTAS = re.compile(r"CREATE\s+OR\s+REPLACE\s+TABLE\s+([\w.]+)[^\n]*?USING\s+DELTA\s+AS", re.I | re.S)
SKIP = re.compile(r"([\w]+): 列数不匹配 (\d+) vs (\d+)，跳过")


def proj_count(sql: str, start: int) -> int:
    seg = sql[start:]
    sel = R._find_top_keyword(seg, "select")
    if sel < 0:
        return -1
    frm = R._find_top_keyword(seg, "from", sel + 6)
    if frm < 0:
        return -1
    return len(R._split_top(seg[sel + 6:frm]))


def baseline_counts() -> dict[str, list[int]]:
    """DW 表名 -> 基线里各 insert 语句的投影项数。"""
    out: dict[str, list[int]] = {}
    pat = re.compile(r"(?is)insert\s+(?:overwrite|into)\s+(?:table\s+)?[\w`\".]*?\b(\w+)\b\s*"
                     r"(?:partition\s*\([^)]*\))?\s*(select\b)")
    for f in BASE_DIR.glob("*.sql"):
        t = f.read_text(encoding="utf-8", errors="replace")
        for m in pat.finditer(t):
            tbl = m.group(1).lower()
            n = proj_count(t, m.start(2))
            if n > 0:
                out.setdefault(tbl, []).append(n)
    return out


def main() -> None:
    base = baseline_counts()
    rows = []
    for proj in ("old", "new"):
        for d in ("04-silver-jobs", "06-gold-jobs"):
            for f in sorted((ROOT / proj / d).glob("*.sql")):
                t = f.read_text(encoding="utf-8")
                skips = {m.group(1): (int(m.group(2)), int(m.group(3))) for m in SKIP.finditer(t)}
                if not skips:
                    continue
                for m in CTAS.finditer(t):
                    tbl = m.group(1).split(".")[-1].lower()
                    if tbl not in skips:
                        continue
                    ours, dw = skips[tbl]
                    key = tbl.replace("silver_job_sit_", "")
                    dw_n = len(DW.get(key, []))
                    b = base.get(key, [])
                    rows.append({
                        "proj": proj, "job": f.stem.split("__")[0], "table": key,
                        "ours": ours, "dw": dw_n or dw,
                        "base": b[0] if b else None,
                    })

    print(f"跳过总数 {len(rows)}\n")
    print(f"{'工程':<5}{'作业':<7}{'表':<58}{'ours':>5}{'base':>6}{'dw':>5}  判断")
    for r in rows:
        if r["base"] is None:
            verdict = "基线无对应语句"
        elif r["ours"] == r["base"] and r["dw"] == r["base"] + 1:
            verdict = "DW 多 1 列"
        elif r["ours"] < r["base"]:
            verdict = f"翻译丢 {r['base'] - r['ours']} 列"
        elif r["ours"] > r["base"]:
            verdict = "比基线多列"
        else:
            verdict = "与基线一致、DW 不符"
        print(f"{r['proj']:<5}{r['job']:<7}{r['table'][:56]:<58}{r['ours']:>5}"
              f"{(r['base'] if r['base'] is not None else '-'):>6}{r['dw']:>5}  {verdict}")

    print("\n分类汇总:", dict(Counter(
        ("翻译丢列" if (r["base"] and r["ours"] < r["base"]) else
         "DW 多列" if (r["base"] and r["ours"] == r["base"]) else
         "基线无" if r["base"] is None else "其它") for r in rows)))


if __name__ == "__main__":
    main()
