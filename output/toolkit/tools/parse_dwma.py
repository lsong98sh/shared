"""Decode a DataWorks .dwma workflow.xml into jobs with real SQL / DataX JSON."""
from __future__ import annotations

import html
import json
import re
import xml.etree.ElementTree as ET
from collections import Counter
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
SRC = ROOT / "dataworks-new/src/workflows/BUSINESS_PAMS/workflow.xml"
OUT = ROOT / "new/_parse"


def decode_code(raw: str) -> str:
    """Code 是 JSON 字符串字面量；CDATA 里的真实换行要先转义再交给 json。"""
    s = html.unescape(raw)
    s2 = s.replace("\r\n", "\n").replace("\n", "\\n").replace("\t", "\\t")
    try:
        return json.loads('"' + s2 + '"')
    except Exception:
        pass
    try:
        return json.loads('"' + s2.replace('"', '\\"') + '"')
    except Exception:
        out = s.replace("\\n", "\n").replace("\\t", "\t").replace('\\"', '"').replace("\\'", "'")
        return re.sub(r"\\u([0-9a-fA-F]{4})", lambda m: chr(int(m.group(1), 16)), out)


def classify_di(code: str) -> dict:
    """Return {'kind': ingest|export|unknown, 'reader': ..., 'writer': ..., 'table':..., 'columns':[...]}"""
    try:
        spec = json.loads(code)
    except Exception:
        return {"kind": "unparsed"}
    steps = spec.get("steps") or []
    reader = next((s for s in steps if s.get("category") == "reader"), {})
    writer = next((s for s in steps if s.get("category") == "writer"), {})
    rp = reader.get("parameter") or {}
    wp = writer.get("parameter") or {}
    rtype = reader.get("stepType")
    wtype = writer.get("stepType")

    def table_of(p, is_reader):
        if "table" in p:
            t = p["table"]
            return t[0] if isinstance(t, list) else t
        conn = p.get("connection")
        if isinstance(conn, list) and conn:
            t = conn[0].get("table")
            return t[0] if isinstance(t, list) else t
        return None

    kind = "unknown"
    if rtype == "mysql" and wtype == "odps":
        kind = "ingest"
    elif rtype == "odps" and wtype == "mysql":
        kind = "export"
    def ds_of(p):
        if p.get("datasource"):
            return p["datasource"]
        conn = p.get("connection")
        if isinstance(conn, list) and conn:
            return conn[0].get("datasource")
        return None

    return {
        "kind": kind,
        "reader": rtype,
        "writer": wtype,
        "src_table": table_of(rp, True),
        "dst_table": table_of(wp, False),
        "src_ds": ds_of(rp),
        "dst_ds": ds_of(wp),
        "partition": rp.get("partition") if kind == "export" else wp.get("partition"),
        "columns": (rp.get("column") or wp.get("column") or []),
        "pre_sql": wp.get("preSql"),
        "post_sql": wp.get("postSql"),
    }


def main() -> None:
    root = ET.parse(SRC).getroot()
    nodes = root.findall(".//Node")
    jobs = []
    for n in nodes:
        code_el = n.find("Code")
        code = decode_code(code_el.text or "") if code_el is not None else ""
        job = {
            "name": n.get("name"),
            "type": n.get("type"),
            "cron": n.get("cronExpress"),
            "folder": (n.get("folder") or "").split("/")[-1],
            "pause": n.get("pauseSchedule"),
            "inputs": [i.get("data", "") for i in n.findall("./Inputs/Input")],
            "outputs": [o.get("data", "") for o in n.findall("./Outputs/Output")],
            "code_len": len(code),
        }
        if job["type"] == "DI":
            job.update(classify_di(code))
        jobs.append(job)

    print(f"nodes={len(jobs)}  by type={dict(Counter(j['type'] for j in jobs))}")
    print("DI kinds:", dict(Counter(j.get("kind") for j in jobs if j["type"] == "DI")))
    ing = [j for j in jobs if j.get("kind") == "ingest"]
    exp = [j for j in jobs if j.get("kind") == "export"]
    print(f"  入库 {len(ing)}  出湖 {len(exp)}")

    print("\n入库样例:")
    for j in ing[:5]:
        print(f"  {j['name'][:52]:52s} {j.get('src_table')} -> {j.get('dst_table')}  cols={len(j.get('columns') or [])}")
    print("\n出湖样例:")
    for j in exp[:5]:
        print(f"  {j['name'][:52]:52s} {j.get('src_table')} -> {j.get('dst_table')}  cols={len(j.get('columns') or [])}")

    sql = [j for j in jobs if j["type"] == "ODPS_SQL"]
    print(f"\nSQL 节点 {len(sql)} 个:")
    for j in sql[:8]:
        print(f"  {j['name'][:58]:58s} folder={j['folder']} code={j['code_len']}B")

    py = [j for j in jobs if j["type"] == "PYODPS3"]
    print(f"\nPYODPS 节点 {len(py)} 个: {[j['name'] for j in py]}")

    OUT.mkdir(parents=True, exist_ok=True)
    (OUT / "jobs.json").write_text(json.dumps(jobs, ensure_ascii=False, indent=1), encoding="utf-8")

    # 源码单独落盘，供翻译器按作业名读取
    codedir = OUT / "code"
    codedir.mkdir(exist_ok=True)
    for n in nodes:
        name = n.get("name") or "unnamed"
        el = n.find("Code")
        txt = decode_code(el.text or "") if el is not None else ""
        safe = re.sub(r"[^\\w.-]", "_", name)
        (codedir / f"{safe}.txt").write_text(txt, encoding="utf-8")
    print(f"  代码 {len(nodes)} 份 -> {codedir.relative_to(ROOT)}")
    print(f"\n-> {OUT.relative_to(ROOT)}/jobs.json")


if __name__ == "__main__":
    main()