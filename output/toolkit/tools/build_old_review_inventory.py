"""Build a full review inventory for output/old (every artifact, including docs)."""
from __future__ import annotations

import csv
import json
from collections import Counter
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]      # output/
P = ROOT / "old"


def rel(p: Path) -> str:
    return str(p.relative_to(ROOT)).replace("\\", "/")


def main() -> None:
    items: list[dict] = []
    seen: set[str] = set()

    def add(layer: str, name: str, files: list[Path], note: str = "") -> None:
        files = [f for f in files if f.exists()]
        if not files:
            return
        k = f"{layer}/{name}"
        if k in seen:
            return
        seen.add(k)
        items.append({"id": k, "layer": layer, "name": name,
                      "files": [rel(f) for f in files], "note": note})

    # ---- bronze：DDL + 作业成对，按作业分组（3 个一组，控制代理数）
    mp = list(csv.DictReader((P / "10-mapping/mapping.csv").open(encoding="utf-8-sig")))
    bronze = [r for r in mp if r["layer"] == "bronze"]
    for i in range(0, len(bronze), 3):
        grp = bronze[i:i + 3]
        files: list[Path] = []
        for r in grp:
            files += list((P / "01-bronze-ddl").rglob(f"{r['key']}__*.sql"))
            files += list((P / "02-bronze-jobs").rglob(f"{r['key']}__*.py"))
        add("bronze", "B%02d" % (i // 3 + 1), files,
            "入湖：" + ", ".join(f"{r['key']} {r['mysql_table']}" for r in grp))

    # ---- silver：一个作业一个
    for r in [x for x in mp if x["layer"] == "silver"]:
        files = list((P / "04-silver-jobs").glob(f"{r['key']}__*"))
        files += list((P / "03-silver-ddl").glob(f"silver_job_*.sql"))[:0]  # DDL 太多，按需看
        add("silver", r["key"], files, f"中间层 {r['job']}")

    # ---- gold：5 个作业 + 其产出的 DDL
    for r in [x for x in mp if x["layer"] == "gold"]:
        files = list((P / "06-gold-jobs").glob(f"{r['key']}__*"))
        files += list((P / "05-gold-ddl").glob(f"{r['key']}__*.sql"))
        add("gold", r["key"], files, f"报表 {r['lakehouse_table']}")

    # ---- export：4 个一组
    exp = [r for r in mp if r["layer"] == "export"]
    for i in range(0, len(exp), 4):
        grp = exp[i:i + 4]
        files: list[Path] = []
        for r in grp:
            files += list((P / "08-export-jobs").glob(f"{r['key']}__*"))
            files += list((P / "07-export-ddl").glob(f"{r['key']}__*.sql"))
        files.append(P / "07-export-ddl/00-CREATE-ALL-MF.sql")
        add("export", "G%02d" % (i // 4 + 1), files,
            "出湖：" + ", ".join(r["target_mysql_table"] for r in grp))

    # ---- 编排：3 条 pipeline 一组 + DAG/trigger
    pls = sorted((P / "09-orchestration/pipelines").glob("*.json"))
    for i in range(0, len(pls), 3):
        grp = pls[i:i + 3]
        add("orchestration", "P%02d" % (i // 3 + 1), grp,
            "pipeline：" + ", ".join(x.stem for x in grp))
    add("orchestration", "dag", [
        P / "09-orchestration/00-dag.md",
        P / "09-orchestration/triggers/trg_pams_daily_0020.json",
        P / "09-orchestration/manifests/item-map.csv",
        P / "09-orchestration/README.md",
    ], "DAG / trigger / item-map")

    # ---- 文档
    for md in sorted(P.glob("*.md")):
        add("doc", md.stem, [md], "文档")
    add("doc", "mapping", [P / "10-mapping/mapping.csv",
                           P / "10-mapping/excluded.csv"], "映射与不迁清单")
    add("doc", "bootstrap", sorted((P / "00-bootstrap").glob("*")), "初始化脚本")
    add("doc", "schema", [P / "01-bronze-ddl/00-create-schema.sql",
                          P / "01-bronze-ddl/01-seed-connection.sql",
                          P / "01-bronze-ddl/02-seed-table-mapping.sql",
                          P / "07-export-ddl/00-seed-export-mapping.sql",
                          P / "03-silver-ddl/00-seed-reference.sql"], "schema/种子")

    out = P / "contracts/review-full-inventory.json"
    out.parent.mkdir(exist_ok=True)
    out.write_text(json.dumps(items, ensure_ascii=False, indent=1), encoding="utf-8")

    print(f"items {len(items)} -> {rel(out)}")
    print(" by layer:", dict(Counter(i["layer"] for i in items)))
    print(" ids:", ",".join(i["id"] for i in items))


if __name__ == "__main__":
    main()