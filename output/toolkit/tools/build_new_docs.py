"""Build the Word plan + Excel detail sheets for the SAP migration project."""
from __future__ import annotations

import csv
import json
from collections import Counter
from pathlib import Path

from docx import Document
from docx.shared import Pt
from openpyxl import Workbook

ROOT = Path(__file__).resolve().parents[2]
P = ROOT / "new"
DOCX = P / "SAP版迁移方案.docx"
XLSX = P / "SAP版迁移方案-明细表.xlsx"

mp = list(csv.DictReader((P / "10-mapping/mapping.csv").open(encoding="utf-8-sig")))
exports = list(csv.DictReader((P / "contracts/exports.csv").open(encoding="utf-8-sig")))
ingest = list(csv.DictReader((P / "contracts/ingest.csv").open(encoding="utf-8-sig")))
closure = json.loads((P / "contracts/closure.json").read_text(encoding="utf-8"))
report_contract = json.loads((P / "contracts/report-contract.json").read_text(encoding="utf-8"))

layers = Counter(r["layer"] for r in mp)
bronze = [r for r in mp if r["layer"] == "bronze"]
by_schema = Counter(r["lakehouse_schema"] for r in bronze)
by_db = Counter(r["logical_db"] for r in bronze)
strategy = Counter(r["incremental_strategy"] for r in bronze)


def build_docx() -> None:
    doc = Document()
    st = doc.styles["Normal"]
    st.font.name = "Microsoft YaHei"
    st.font.size = Pt(10)

    doc.add_heading("SAP 版 PAMS 报表链路迁移方案（DataWorks → Microsoft Fabric）", 0)

    doc.add_heading("一、范围", 1)
    doc.add_paragraph(
        f"源为 dataworks-new（.dwma 工程导出），共 108 个节点。本次迁移 {len({r['job'] for r in mp})} 个作业："
        f"入湖 {layers['bronze']}、中间层 {layers['silver']}、报表层 {layers['gold']}、出湖 {layers['export']}。")
    doc.add_paragraph("只迁在用的 9 张报表（各含 TA 版）；4 张弃用报表不迁："
                      "Sales Incentive、Attendance Incentive、Attraction Transaction、Attraction Expired。")

    doc.add_heading("二、命名规则", 1)
    t = doc.add_table(rows=1, cols=3)
    t.style = "Light Grid Accent 1"
    for i, h in enumerate(("层", "规则", "示例")):
        t.rows[0].cells[i].text = h
    for layer, rule, ex in (
            ("bronze", "bronze_raw_<逻辑库>_<mysql表>", "parms.bronze_raw_agent_account_book"),
            ("silver", "silver_job_<DataWorks 节点名>", "parms.silver_job_pams_generate_finance_system_set"),
            ("gold", "gold_report_<目标库>_<目标表>", "parms.gold_report_bmereport_report_fixed_commission"),
            ("export", "<目标库>.<目标表>_mf", "bmereport.report_fixed_commission_mf")):
        row = t.add_row().cells
        row[0].text, row[1].text, row[2].text = layer, rule, ex
    doc.add_paragraph("表名不含环境串；物理库运行期由 framework.t_connection 解析。")

    doc.add_heading("三、规模", 1)
    tbl = doc.add_table(rows=1, cols=2)
    tbl.style = "Light Grid Accent 1"
    tbl.rows[0].cells[0].text, tbl.rows[0].cells[1].text = "项", "数量"
    for k, v in (
            ("mapping 行", len(mp)),
            ("入湖表", f"{layers['bronze']}（parms {by_schema.get('parms',0)} / bme {by_schema.get('bme',0)}）"),
            ("中间层作业", layers["silver"]),
            ("报表表 / 作业", f"{layers['gold']} / 5"),
            ("出湖表 / 作业", f"{layers['export']} / {layers['export']}"),
            ("作业总数", len({r["job"] for r in mp})),
            ("pipeline", "17（P1 6 + P2 9 + P3 1 + master 1）"),
            ("trigger", "1（挂 master，每天 00:20）")):
        row = tbl.add_row().cells
        row[0].text, row[1].text = k, str(v)

    doc.add_heading("四、入湖策略分布", 1)
    for k, v in strategy.most_common():
        doc.add_paragraph(f"{k}：{v} 张", style="List Bullet")
    doc.add_paragraph("入湖按逻辑库拆成 6 条 pipeline（agent / user / payment / product / transaction / report），"
                      "阶段内串行以限制并发。")

    doc.add_heading("五、三阶段编排", 1)
    doc.add_paragraph(
        "pl_pams_daily_master 是唯一挂 schedule 的 pipeline，按 P1 同步 → P2 计算 → P3 出报表 顺序 Invoke。"
        "P1 内 6 条入库串行；P2 按血缘分 9 层，层内并行、层间串行；P3 等 P2 全部成功后并行出 16 张 _mf。")

    doc.add_heading("六、SAP 相关改造", 1)
    doc.add_paragraph(
        "报表链路上新增 has_psft / has_sap 双系统分支：PSFT 分支保持原表达式，SAP 分支并行产出，"
        "由 UNION ALL 合并。新增节点 pams_generate_finance_system_set 负责判定每条流水/每个订单/每天属于哪个系统，"
        "5 个报表节点依赖它。")
    doc.add_paragraph("新增 5 列：agent_code、invoice_fee_amount、source_system、commission_invoice_no、fliptopup_invoice_no。")

    doc.add_heading("七、已知差异", 1)
    for s in (
            "报表列类型由 MaxCompute DDL 反推（STRING→varchar、DOUBLE→double），没有 UAT MySQL DDL 对照，上线前需复核。",
            "含 ${bizdate} 的临时表名变静态，每天覆盖写，不再按日分区。",
            "参考表沿用旧工程的 6 张，新工程可能需要增减。",
            "尚未做逐作业复核（复核进行中）。"):
        doc.add_paragraph(s, style="List Bullet")

    doc.save(DOCX)
    print(f"written {DOCX.relative_to(ROOT)}")


def build_xlsx() -> None:
    wb = Workbook()

    ws = wb.active
    ws.title = "01-出湖表"
    ws.append(["#", "作业", "湖内源表", "MySQL 目标表", "列数"])
    for i, e in enumerate(exports, 1):
        ws.append([i, e["job"], e["source_table"], f"{e['target_table']}_mf", e["column_count"]])

    ws2 = wb.create_sheet("02-入湖表")
    ws2.append(["#", "作业", "MySQL 表", "湖内表", "列数"])
    for i, e in enumerate(ingest, 1):
        ws2.append([i, e["job"], e["mysql_table"], e["lake_table"], e["column_count"]])

    ws3 = wb.create_sheet("03-mapping")
    ws3.append(["key", "层", "作业", "逻辑库", "湖内 schema", "湖内表", "主键", "水位列", "策略"])
    for r in mp:
        ws3.append([r["key"], r["layer"], r["job"], r["logical_db"], r["lakehouse_schema"],
                    r["lakehouse_table"], r["primary_keys"], r["watermark_column"],
                    r["incremental_strategy"]])

    ws4 = wb.create_sheet("04-报表列契约")
    ws4.append(["报表表", "列序号", "列名", "类型"])
    for t, cols in report_contract["mapping"].items():
        for c in cols:
            ws4.append([t, c[1], c[0], c[2]])

    ws5 = wb.create_sheet("05-闭包")
    ws5.append(["作业", "类型", "种类", "目录", "输出"])
    for j in closure["jobs"]:
        ws5.append([j["name"], j["type"], j.get("kind") or "", j.get("folder", ""),
                    ",".join(j.get("outputs", [])[:3])])

    ws6 = wb.create_sheet("06-不迁清单")
    ws6.append(["作业", "类型", "原因"])
    for j in closure["not_in_closure"]:
        ws6.append([j["name"], j["type"], "闭包外（弃用报表 / 校验监控 / 未使用）"])
    for e in closure.get("excluded_exports", []):
        ws6.append([e["job"], "DI", f"弃用报表：{e['target']}"])

    for s in wb.worksheets:
        s.freeze_panes = "A2"
    wb.save(XLSX)
    print(f"written {XLSX.relative_to(ROOT)}  sheets={len(wb.worksheets)}")


if __name__ == "__main__":
    build_docx()
    build_xlsx()
