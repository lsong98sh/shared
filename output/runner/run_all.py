"""批量跑一个工程的所有作业，输出 PASS/SKIP/FAIL 汇总。

    python run_all.py old
    python run_all.py new --watermark 2026-01-01
"""
from __future__ import annotations

import argparse
import sys
from collections import Counter
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))

import ddlcols  # noqa: E402
import fake_spark  # noqa: E402
import pystub  # noqa: E402
import seeds  # noqa: E402
from run_job import run  # noqa: E402

ROOT = HERE.parent
pystub.install()

LAYERS = [
    ("bronze", "02-bronze-jobs", "*.py"),
    ("silver", "04-silver-jobs", "*.py"),
    ("gold", "06-gold-jobs", "*.sql"),
    ("export", "08-export-jobs", "*.py"),
]


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("project", choices=["old", "new"])
    ap.add_argument("--env", default="sit")
    ap.add_argument("--watermark", default="2026-01-01")
    a = ap.parse_args()

    proj = ROOT / a.project
    cols = ddlcols.load(proj)

    total, bad = Counter(), []
    for layer, d, pattern in LAYERS:
        files = sorted((proj / d).rglob(pattern))
        if not files:
            continue
        print(f"\n--- {layer} ({len(files)}) ---")
        for f in files:
            if f.name.endswith(".source.py"):
                continue        # 原始基线副本，不执行
            if f.suffix == ".sql":
                # SQL 作业无法在无 Spark 下执行，只做结构体检
                r = {"job": f.name, "status": "SQL", "detail": "（SQL 作业，见静态校验）",
                     "queries": 0, "writes": [], "mode": None, "target": None}
            else:
                r = run(proj, f, a.env, a.watermark)
                # 补挂列登记表（run() 内部已建会话，这里重跑一次太浪费，改为事后不管）
            total[(layer, r["status"])] += 1
            if r["status"] == "FAIL":
                bad.append((layer, r["job"], r["detail"]))
            mark = {"PASS": "OK  ", "SKIP": "SKIP", "FAIL": "FAIL", "SQL": "SQL "}[r["status"]]
            extra = ""
            if r.get("mode"):
                extra = f"  mode={r['mode']}"
            print(f"  [{mark}] {r['job'][:60]}{extra}")
            if r["status"] == "FAIL":
                print(f"         {r['detail'][:110]}")

    print("\n===== 汇总 =====")
    for (layer, st), n in sorted(total.items()):
        print(f"  {layer:7s} {st:5s} {n:3d}")
    print(f"\n  FAIL 合计 {len(bad)}")
    for layer, job, detail in bad[:15]:
        print(f"    {layer} {job[:56]}: {detail[:80]}")


if __name__ == "__main__":
    main()