"""old2 改造第 3 步：删除入湖产物，重建编排（更正层 -> 计算 -> 出湖）。

做法：
  1. 删 01-bronze-ddl / 02-bronze-jobs
  2. 删 pl_P1_ingest_*.json
  3. 新增 pl_P2_L00_correct.json（3 个更正作业）
  4. master：去掉 6 个 P1，把 correct 放在最前，其余串行不变
  5. trigger 描述改为「从数据处理开始」
  6. mapping / item-map 去掉 bronze 行，补 3 行更正表
"""
from __future__ import annotations

import csv
import json
import shutil
from pathlib import Path

OUT = Path(__file__).resolve().parents[2]
PROJ = OUT / "old2"
PL = PROJ / "09-orchestration/pipelines"
CORR = [
    ("S031", "correct_trans_order"),
    ("S032", "correct_agent_buyer_created_tax_invoice"),
    ("S033", "correct_paymt_payment_mpgs_trans_record"),
]


def act(name: str, notebook_key: str, deps: list[str]) -> dict:
    return {
        "name": name,
        "type": "TridentNotebook",
        "dependsOn": [{"activity": d, "dependencyConditions": ["Succeeded"]} for d in deps],
        "policy": {"timeout": "0.12:00:00", "retry": 2, "retryIntervalInSeconds": 60,
                   "secureOutput": False, "secureInput": False},
        "userProperties": [],
        "typeProperties": {
            "notebookId": f"@@NB_{notebook_key}@@",
            "workspaceId": "@@WORKSPACE_ID@@",
            "parameters": {"ENV": {"value": "@pipeline().parameters.env", "type": "Expression"}},
        },
    }


def main() -> None:
    # 1) 删入湖产物
    for d in ("01-bronze-ddl", "02-bronze-jobs"):
        p = PROJ / d
        if p.exists():
            shutil.rmtree(p)
            print(f"  删除 {d}/")
    # 2) 删 P1 pipeline
    n = 0
    for f in PL.glob("pl_P1_ingest_*.json"):
        f.unlink()
        n += 1
    print(f"  删除 {n} 条入湖 pipeline")

    # 3) 更正层 pipeline
    acts = []
    prev = None
    for key, name in CORR:
        a = act(f"{key}_{name}", key, [prev] if prev else [])
        acts.append(a)
        prev = f"{key}_{name}"
    pl = {
        "name": "pl_P2_L00_correct",
        "properties": {
            "description": "【阶段1 更正】把原先下沉到入湖的过滤/订正，改为 silver 更正表（3 个串行）",
            "parameters": {"env": {"type": "string", "defaultValue": "sit"}},
            "activities": acts,
            "annotations": ["legacy", "generated"],
            "concurrency": 1,
            "policy": {"timeout": "1.00:00:00", "cancelAfterDuration": "1.00:00:00"},
        },
    }
    (PL / "pl_P2_L00_correct.json").write_text(
        json.dumps(pl, ensure_ascii=False, indent=1), encoding="utf-8")
    print("  新增 pl_P2_L00_correct.json（3 个更正作业，串行）")

    # 4) master 重建
    m = json.loads((PL / "pl_pams_daily_master.json").read_text(encoding="utf-8"))
    old_acts = m["properties"]["activities"]
    keep = [a for a in old_acts if not a["name"].startswith("pl_P1_ingest_")]
    corr_act = {
        "name": "pl_P2_L00_correct",
        "type": "InvokePipeline",
        "dependsOn": [],
        "policy": {"timeout": "0.12:00:00", "retry": 1, "retryIntervalInSeconds": 60,
                   "secureOutput": False, "secureInput": False},
        "userProperties": [],
        "typeProperties": {
            "operationType": "InvokeFabricPipeline",
            "pipelineId": "@@PL_pl_P2_L00_correct@@",
            "workspaceId": "@@WORKSPACE_ID@@",
            "parameters": {"env": {"value": "@pipeline().parameters.env", "type": "Expression"}},
        },
    }
    new_acts = [corr_act]
    prev = "pl_P2_L00_correct"
    for a in keep:
        a = dict(a)
        a["dependsOn"] = [{"activity": prev, "dependencyConditions": ["Succeeded"]}]
        new_acts.append(a)
        prev = a["name"]
    m["properties"]["activities"] = new_acts
    m["properties"]["description"] = (
        f"每日总控：更正（3 张 silver 更正表） -> 计算 -> 出湖，共 {len(new_acts)} 段串行。"
        "入湖由外部 EDH_RAW 链路完成，本工程不再执行。")
    (PL / "pl_pams_daily_master.json").write_text(
        json.dumps(m, ensure_ascii=False, indent=1), encoding="utf-8")
    print(f"  master: {len(old_acts)} -> {len(new_acts)} 段（去掉 6 个入湖）")

    # 5) trigger
    tf = PROJ / "09-orchestration/triggers/trg_pams_daily_0020.json"
    tr = json.loads(tf.read_text(encoding="utf-8"))
    tr["description"] = ("全链路唯一 cron（规范 R-6.6）：00:20 触发 master，"
                         "入口为更正层（入湖由 EDH_RAW 链路前置完成）")
    tf.write_text(json.dumps(tr, ensure_ascii=False, indent=1), encoding="utf-8")
    print("  trigger 描述已更新")

    # 6) mapping
    mf = PROJ / "10-mapping/mapping.csv"
    rows = list(csv.DictReader(mf.open(encoding="utf-8-sig")))
    fields = list(rows[0].keys())
    kept = [r for r in rows if r["layer"] != "bronze"]
    added = []
    for (key, name), corr_src in zip(CORR, (
            "bme.bronze_raw_bme_transaction_migration_test__trans_order",
            "pams.bronze_raw_rwsdb_sit_agent__agent_buyer_created_tax_invoice",
            "bme.bronze_raw_bmepaymentsit__payment_mpgs_trans_record")):
        r = {f: "" for f in fields}
        r.update({
            "key": key, "variant": "legacy", "layer": "silver", "job": name,
            "logical_db": "", "mysql_db": "", "mysql_table": "",
            "lakehouse_schema": "parms",
            "lakehouse_table": f"silver_corrected_{name.replace('correct_', '')}",
            "primary_keys": "", "watermark_column": "",
            "incremental_strategy": "FULL_ONLY_NO_TS",
            "source_baseline": corr_src, "is_enabled": "true",
        })
        added.append(r)
    out = kept + added
    with mf.open("w", encoding="utf-8-sig", newline="") as fh:
        w = csv.DictWriter(fh, fieldnames=fields, extrasaction="ignore")
        w.writeheader()
        w.writerows(out)
    print(f"  mapping: {len(rows)} -> {len(out)} 行（去 {len(rows)-len(kept)} 条 bronze，加 3 条更正）")

    # 7) item-map
    im = PROJ / "09-orchestration/manifests/item-map.csv"
    irows = list(csv.DictReader(im.open(encoding="utf-8-sig")))
    ifields = list(irows[0].keys())
    ikept = [r for r in irows if r["layer"] != "bronze"]
    iadd = []
    for (key, name), r0 in zip(CORR, added):
        ir = {f: "" for f in ifields}
        ir.update({
            "key": key, "layer": "silver", "job": name,
            "notebook_name": f"{key}__{name}", "notebook_id": "",
            "workspace_id": "", "env_param": "sit", "level": "correct",
            "source": r0["lakehouse_table"],
        })
        iadd.append(ir)
    with im.open("w", encoding="utf-8-sig", newline="") as fh:
        w = csv.DictWriter(fh, fieldnames=ifields, extrasaction="ignore")
        w.writeheader()
        w.writerows(ikept + iadd)
    print(f"  item-map: {len(irows)} -> {len(ikept)+len(iadd)} 行")


if __name__ == "__main__":
    main()