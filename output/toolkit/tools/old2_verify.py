"""old2 最终验收：结构、引用、悬空表、SQL 解析、编排一致性。"""
from __future__ import annotations

import json
import re
from collections import Counter
from pathlib import Path

PROJ = Path(__file__).resolve().parents[2] / "old2"


def main() -> None:
    print("=== 1. 目录（入湖层应已消失）===")
    for d in sorted(x for x in PROJ.iterdir() if x.is_dir()):
        print(f"  {d.name:20s} {len(list(d.rglob('*')))} 项")
    print(f"  01-bronze-ddl 存在: {(PROJ / '01-bronze-ddl').exists()}")
    print(f"  02-bronze-jobs 存在: {(PROJ / '02-bronze-jobs').exists()}")

    print("\n=== 2. SQL 里是否还有未映射的旧 bronze 名 ===")
    MAP = json.loads((PROJ / "contracts/bronze-replace.json").read_text(encoding="utf-8"))
    left = Counter()
    for d in ("04-silver-jobs", "06-gold-jobs"):
        for f in (PROJ / d).glob("*.sql"):
            t = f.read_text(encoding="utf-8")
            for ours in MAP:
                n = len(re.findall(rf"(?<![\w.]){re.escape(ours)}(?![\w])", t, re.I))
                if n:
                    left[f.stem.split("__")[0]] += n
    print(f"  旧名残留: {sum(left.values())} 处 {dict(left)}")

    print("\n=== 3. 悬空表 ===")
    produced = set()
    for d in ("03-silver-ddl", "05-gold-ddl", "07-export-ddl"):
        for f in (PROJ / d).glob("*.sql"):
            t = f.read_text(encoding="utf-8")
            for m in re.finditer(r"CREATE TABLE IF NOT EXISTS (?:parms|bme)?\.?`?(\w+)`?", t):
                produced.add(m.group(1).lower())
    for d in ("04-silver-jobs", "06-gold-jobs"):
        for f in (PROJ / d).glob("*.sql"):
            t = f.read_text(encoding="utf-8")
            for m in re.finditer(r"CREATE OR REPLACE TABLE (?:parms|bme)?\.?`?(\w+)`?", t):
                produced.add(m.group(1).lower())
    reads = set()
    for d in ("04-silver-jobs", "06-gold-jobs"):
        for f in (PROJ / d).glob("*.sql"):
            t = f.read_text(encoding="utf-8")
            for m in re.finditer(r"(?i)\bparms\.(\w+)", t):
                reads.add(m.group(1).lower())
    dang = sorted(reads - produced)
    print(f"  parms 表产出 {len(produced)} / 读取 {len(reads)}，悬空 {len(dang)}: {dang[:5]}")

    print("\n=== 4. 编排一致性 ===")
    PL = PROJ / "09-orchestration/pipelines"
    pls = {f.stem for f in PL.glob("*.json")}
    master = json.loads((PL / "pl_pams_daily_master.json").read_text(encoding="utf-8"))
    acts = [a["name"] for a in master["properties"]["activities"]]
    print(f"  pipeline 总数 {len(pls)}，master 引用 {len(acts)}")
    print(f"  master 引用但不存在: {sorted(set(acts) - pls)}")
    print(f"  存在但没被引用: {sorted(pls - set(acts) - {'pl_pams_daily_master'})}")
    p1 = [p for p in pls if "P1_ingest" in p]
    print(f"  入湖 pipeline 残留: {p1}")

    # activity 重名 / parameters
    dup = noparam = 0
    for f in PL.glob("*.json"):
        d = json.loads(f.read_text(encoding="utf-8"))
        names = [a["name"] for a in d["properties"]["activities"]]
        dup += sum(1 for _, c in Counter(names).items() if c > 1)
        if "parameters" not in d["properties"]:
            noparam += 1
    print(f"  activity 重名 {dup}，缺 parameters {noparam}")

    print("\n=== 5. trigger ===")
    tr = json.loads((PROJ / "09-orchestration/triggers/trg_pams_daily_0020.json").read_text(encoding="utf-8"))
    print(f"  挂载: {[p['pipelineName'] for p in tr['properties']['pipelines']]}")
    print(f"  cron: {tr['properties']['typeProperties']['recurrence']}")
    print(f"  desc: {tr['description']}")

    print("\n=== 6. mapping / item-map ===")
    import csv
    m = list(csv.DictReader((PROJ / "10-mapping/mapping.csv").open(encoding="utf-8-sig")))
    print(f"  mapping {len(m)} 行 {dict(Counter(r['layer'] for r in m))}")
    im = list(csv.DictReader((PROJ / "09-orchestration/manifests/item-map.csv").open(encoding="utf-8-sig")))
    print(f"  item-map {len(im)} 行 {dict(Counter(r['layer'] for r in im))}")


if __name__ == "__main__":
    main()