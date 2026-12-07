"""重写 old2 的 DAG 文档。"""
from __future__ import annotations

import json
from pathlib import Path

PROJ = Path(__file__).resolve().parents[2] / "old2"
PL = PROJ / "09-orchestration/pipelines"

master = json.loads((PL / "pl_pams_daily_master.json").read_text(encoding="utf-8"))

lines = [
    "# 每日 DAG（old2）",
    "",
    "入湖由外部 **EDH_RAW** 链路完成；本工程从**更正层**启动。",
    "",
    "```",
]
for a in master["properties"]["activities"]:
    lines.append(a["name"])
lines += ["```", "", "## 各段作业数", "", "| pipeline | 层 | 作业数 |", "|---|---|---|"]

LAYER = {"pl_P2_L00_correct": "更正", "pl_P3_export": "出湖"}
for f in sorted(PL.glob("*.json")):
    if f.stem == "pl_pams_daily_master":
        continue
    x = json.loads(f.read_text(encoding="utf-8"))
    n = len(x["properties"]["activities"])
    if f.stem.startswith("pl_P2_L"):
        layer = "计算 L" + f.stem.split("_L")[1][:2]
    else:
        layer = LAYER.get(f.stem, "-")
    lines.append(f"| {f.stem} | {layer} | {n} |")

lines += [
    "",
    "## 更正层说明",
    "",
    "原来下沉到入湖作业的 3 处修改，改为 silver 更正表 + UPDATE/DELETE：",
    "",
    "| 作业 | 更正表 | 动作 |",
    "|---|---|---|",
    "| S031 | `silver_corrected_trans_order` | 6 条 UPDATE 订正 trans_time |",
    "| S032 | `silver_corrected_agent_buyer_created_tax_invoice` | DELETE status='stop' |",
    "| S033 | `silver_corrected_paymt_payment_mpgs_trans_record` | DELETE id=355049 |",
    "",
]

(PROJ / "09-orchestration/00-dag.md").write_text("\n".join(lines), encoding="utf-8")
print(f"写出 00-dag.md（{len(lines)} 行）")