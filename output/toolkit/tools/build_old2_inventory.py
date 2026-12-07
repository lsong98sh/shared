"""old2 的逐项复核清单。"""
from __future__ import annotations

import csv
import json
from collections import Counter
from pathlib import Path

PROJ = Path(__file__).resolve().parents[2] / "old2"


def rel(p: Path) -> str:
    return str(p.relative_to(PROJ.parent)).replace("\\", "/")


def main() -> None:
    items: list[dict] = []
    mp = list(csv.DictReader((PROJ / "10-mapping/mapping.csv").open(encoding="utf-8-sig")))

    def add(layer: str, name: str, files: list[Path], note: str = "") -> None:
        files = [f for f in files if f.exists()]
        if not files:
            return
        items.append({"id": f"{layer}/{name}", "layer": layer, "name": name,
                      "files": [rel(f) for f in files], "note": note})

    # 更正层：一个一个
    for r in mp:
        if "correct_" in r["lakehouse_table"]:
            fs = list((PROJ / "04-silver-jobs").glob(f"{r['key']}__*"))
            fs += list((PROJ / "03-silver-ddl").glob(f"{r['lakehouse_table']}.sql"))
            add("correct", r["key"], fs, f"更正表 {r['lakehouse_table']}")

    # silver：按作业
    sil = [r for r in mp if r["layer"] == "silver" and "correct_" not in r["lakehouse_table"]]
    seen = set()
    for r in sil:
        if r["key"] in seen:
            continue
        seen.add(r["key"])
        fs = list((PROJ / "04-silver-jobs").glob(f"{r['key']}__*.sql"))
        fs += list((PROJ / "04-silver-jobs").glob(f"{r['key']}__*.py"))
        add("silver", r["key"], fs, f"silver {r['job']}")

    # gold：按作业
    gseen = set()
    for r in [x for x in mp if x["layer"] == "gold"]:
        if r["job"] in gseen:
            continue
        gseen.add(r["job"])
        fs = list((PROJ / "06-gold-jobs").glob(f"*{r['job']}*.sql"))
        fs += list((PROJ / "05-gold-ddl").glob(f"{r['key']}__*.sql"))
        add("gold", r["key"], fs, f"gold {r['job']}")

    # export：4 组
    exp = [r for r in mp if r["layer"] == "export"]
    for i in range(0, len(exp), 4):
        grp = exp[i:i + 4]
        fs: list[Path] = []
        for r in grp:
            fs += list((PROJ / "08-export-jobs").glob(f"{r['key']}__*.py"))
            fs += list((PROJ / "07-export-ddl").glob(f"{r['key']}__*.sql"))
        fs.append(PROJ / "07-export-ddl/00-CREATE-ALL-MF.sql")
        add("export", f"G{i//4+1:02d}", fs, "出湖 " + ", ".join(r["target_mysql_table"] for r in grp))

    # 编排
    add("orchestration", "master", [
        PROJ / "09-orchestration/pipelines/pl_pams_daily_master.json",
        PROJ / "09-orchestration/pipelines/pl_P2_L00_correct.json",
        PROJ / "09-orchestration/triggers/trg_pams_daily_0020.json",
        PROJ / "09-orchestration/00-dag.md",
        PROJ / "09-orchestration/manifests/item-map.csv",
    ], "总控 + 更正层 + trigger")
    add("orchestration", "compute", sorted((PROJ / "09-orchestration/pipelines").glob("pl_P2_L0*.json")),
        "计算层 pipeline")
    add("orchestration", "export", [PROJ / "09-orchestration/pipelines/pl_P3_export.json"],
        "出湖 pipeline")

    # 框架与契约
    add("doc", "framework", sorted((PROJ / "01-framework-ddl").glob("*.sql")), "framework 建表 + 连接种子")
    add("doc", "mapping", [PROJ / "10-mapping/mapping.csv", PROJ / "10-mapping/excluded.csv"],
        "映射与不迁清单")
    add("doc", "bronze-map", [PROJ / "contracts/bronze-replace.json"], "bronze 名映射")
    add("doc", "readme", sorted(PROJ.glob("*.md")), "文档")

    out = PROJ / "contracts/review-old2.json"
    out.write_text(json.dumps(items, ensure_ascii=False, indent=1), encoding="utf-8")
    print(f"items {len(items)} -> {out.name}")
    print(" by layer:", dict(Counter(i["layer"] for i in items)))
    print(" ids:", ",".join(i["id"] for i in items))


if __name__ == "__main__":
    main()