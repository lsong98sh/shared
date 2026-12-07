"""Generate 09-orchestration for the legacy project: DAG, pipelines, trigger, manifests.

DAG = DataWorks `prerequisites` (declared) UNION table lineage (actual read->write),
restricted to the 92 legacy units. Levels from topological longest-path.
"""
from __future__ import annotations

import csv
import sys
import json
from collections import Counter, defaultdict
from pathlib import Path

HERE = Path(__file__).resolve()
ROOT = HERE.parents[2]
MSF = ROOT / "toolkit"
_W = sys.argv[1] if len(sys.argv) > 1 and sys.argv[1] in ("legacy", "sap", "new") else "legacy"
PROJ = (ROOT / "old" if _W == "sap"
        else ROOT / "new" if _W == "new"
        else ROOT / "old")
OUT = PROJ / "09-orchestration"

WORKSPACE = "@@WORKSPACE_ID@@"


def load() -> tuple[dict, dict, list[dict]]:
    lin = json.loads((ROOT.parent / "analasys/pams_dataworks_lineage.json").read_text(encoding="utf-8"))
    jobs = {j["job"]: j for j in lin["jobs"]}
    mp = list(csv.DictReader((PROJ / "10-mapping/mapping.csv").open(encoding="utf-8-sig")))
    return lin, jobs, mp


def table_writers(lin: dict, jobs: dict) -> dict[str, list[str]]:
    w: dict[str, list[str]] = defaultdict(list)
    for name, j in jobs.items():
        for o in (j.get("outputs") or []):
            w[o.lower()].append(name)
    return w


def table_readers(lin: dict, jobs: dict) -> dict[str, list[str]]:
    r: dict[str, list[str]] = defaultdict(list)
    for name, j in jobs.items():
        for i in (j.get("inputs") or []):
            if isinstance(i, str) and not i.startswith("mysql:"):
                r[i.lower()].append(name)
    return r


def build_dag(mp: list[dict], jobs: dict) -> tuple[dict[str, set[str]], dict[str, int], list[str]]:
    """Declared prerequisites first (authoritative, acyclic in DataWorks).

    Table-lineage edges are only added when they do not create a cycle: a few pairs
    read yesterday's snapshot of a table the other job writes, which DataWorks itself
    never declares. Those are reported as cross-run dependencies instead.
    """
    node_set = {r["job"] for r in mp}

    edges: dict[str, set[str]] = {n: set() for n in node_set}
    writers = table_writers(None, jobs)

    for n in node_set:
        for p in (jobs.get(n, {}).get("prerequisites") or []):
            if p in node_set and p != n:
                edges[n].add(p)

    def has_path(src: str, dst: str) -> bool:
        """True if dst is reachable from src by walking *upstream* (prerequisite) edges."""
        seen, stack = set(), [src]
        while stack:
            cur = stack.pop()
            if cur == dst:
                return True
            if cur in seen:
                continue
            seen.add(cur)
            stack.extend(adj.get(cur, ()))
        return False

    adj = edges
    cross_run: list[str] = []
    implied = 0
    for n in sorted(node_set):
        for t in (jobs.get(n, {}).get("inputs") or []):
            if not isinstance(t, str) or t.startswith("mysql:"):
                continue
            for w in writers.get(t.lower(), []):
                if w == n or w not in node_set or w in edges[n]:
                    continue
                if has_path(n, w):
                    # w is already an ancestor of n -> the declared graph covers it
                    implied += 1
                    continue
                if has_path(w, n):
                    # w runs after n -> adding n<-w would create a cycle: cross-run read
                    cross_run.append(f"{n} <- {w} (via {t})")
                    continue
                edges[n].add(w)
    edges["__implied__"] = set()
    edges.pop("__implied__", None)

    # longest-path level
    level: dict[str, int] = {}

    def lv(n: str, stack: set[str] | None = None) -> int:
        if n in level:
            return level[n]
        stack = stack or set()
        if n in stack:
            return 0
        stack.add(n)
        v = 0
        for p in edges[n]:
            v = max(v, lv(p, stack) + 1)
        stack.discard(n)
        level[n] = v
        return v

    for n in sorted(node_set):
        lv(n)
    return edges, level, cross_run


def act(name: str, deps: list[str], kind: str, ptype: str, notebook_key: str | None,
        params: dict | None = None) -> dict:
    a = {
        "name": name[:256],
        "type": "TridentNotebook" if kind == "notebook" else "InvokePipeline",
        "dependsOn": [
            {"activity": d, "dependencyConditions": ["Succeeded"]} for d in deps
        ],
        "policy": {
            "timeout": "0.12:00:00",
            "retry": 2,
            "retryIntervalInSeconds": 60,
            "secureOutput": False,
            "secureInput": False,
        },
        "userProperties": [],
    }
    if kind == "notebook":
        a["typeProperties"] = {
            "notebookId": f"@@NB_{notebook_key}@@",
            "workspaceId": WORKSPACE,
            "parameters": params or {},
        }
    else:
        a["typeProperties"] = {
            "operationType": "InvokeFabricPipeline",
            "pipelineId": f"@@PL_{ptype}@@",
            "workspaceId": WORKSPACE,
            "parameters": params or {},
        }
    return a


def pipeline(name: str, acts: list[dict], desc: str) -> dict:
    return {
        "name": name,
        "properties": {
            "description": desc,
            "parameters": {"env": {"type": "string", "defaultValue": "sit"}},
            "activities": acts,
            "annotations": ["legacy", "generated"],
            "concurrency": 1,
            "policy": {"timeout": "1.00:00:00", "cancelAfterDuration": "1.00:00:00"},
        },
    }


def main() -> None:
    lin, jobs, mp = load()
    edges, level, cross_run = build_dag(mp, jobs)

    by_layer = defaultdict(list)
    for row in mp:
        by_layer[row["layer"]].append(row)

    OUT.mkdir(parents=True, exist_ok=True)
    # 清掉上一轮的产物，避免残留孤儿 pipeline
    for _sub in ("pipelines", "triggers"):
        for _f in (OUT / _sub).glob("*.json"):
            _f.unlink()
    (OUT / "pipelines").mkdir(exist_ok=True)
    (OUT / "triggers").mkdir(exist_ok=True)

    # ---------- L00: ingest split by logical db ----------
    by_db = defaultdict(list)
    for r in by_layer["bronze"]:
        by_db[r["logical_db"]].append(r)

    master_steps = []
    for db in sorted(by_db):
        rows = sorted(by_db[db], key=lambda x: x["key"])
        local = {r["job"] for r in rows}
        acts, _seen1 = [], set()
        for r in rows:
            if r["job"] in _seen1:
                continue
            _seen1.add(r["job"])
            deps = [f"{p_key}_{p}" for p in sorted(edges.get(r["job"], ()))
                    if p in local
                    for p_key in [next(x["key"] for x in rows if x["job"] == p)]]
            acts.append(act(f"{r['key']}_{r['job']}", deps, "notebook", "", r["key"],
                            {"ENV": {"value": "@pipeline().parameters.env", "type": "Expression"}}))
        pl = pipeline(f"pl_P1_ingest_{db}", acts,
                      f"【阶段1 同步】{db}：{len(acts)} 张表，无依赖的并行，有依赖的串行")
        (OUT / "pipelines" / f"pl_P1_ingest_{db}.json").write_text(
            json.dumps(pl, ensure_ascii=False, indent=1), encoding="utf-8")
        master_steps.append(f"pl_P1_ingest_{db}")

    # ---------- 阶段2：计算（silver + gold，按血缘分层）----------
    compute = [r for r in mp if r["layer"] in ("silver", "gold")]
    cset = {r["job"] for r in compute}
    clevel: dict[str, int] = {}

    def clv(n: str, stack: set[str] | None = None) -> int:
        if n in clevel:
            return clevel[n]
        stack = stack or set()
        if n in stack:
            return 0
        stack.add(n)
        v = 0
        for p in edges.get(n, ()):
            if p in cset:
                v = max(v, clv(p, stack) + 1)
        stack.discard(n)
        clevel[n] = v
        return v

    for r in compute:
        clv(r["job"])

    lvls = defaultdict(list)
    for r in compute:
        lvls[clevel.get(r["job"], 0)].append(r)
    for lv, rs in sorted(lvls.items()):
        kinds = Counter(r["layer"] for r in rs)
        name = f"pl_P2_L{lv:02d}_compute"
        _seen2, _uniq = set(), []
        for r in sorted(rs, key=lambda x: x["key"]):
            if r["job"] in _seen2:
                continue
            _seen2.add(r["job"])
            _uniq.append(r)
        acts = [act(f"{r['key']}_{r['job']}", [], "notebook", "", r["key"],
                    {"ENV": {"value": "@pipeline().parameters.env", "type": "Expression"}})
                for r in _uniq]
        if not acts:
            continue
        pl = pipeline(name, acts,
                      f"【阶段2 计算】L{lv:02d}：{len(acts)} 个作业（{dict(kinds)}），层内并行")
        (OUT / "pipelines" / f"{name}.json").write_text(
            json.dumps(pl, ensure_ascii=False, indent=1), encoding="utf-8")
        master_steps.append(name)

    # ---------- 阶段3：出报表（等全部计算完成，22 个并行）----------
    exports = [r for r in mp if r["layer"] == "export"]
    if exports:
        _seen3, _uniq3 = set(), []
        for r in sorted(exports, key=lambda x: x["key"]):
            if r["job"] in _seen3:
                continue
            _seen3.add(r["job"])
            _uniq3.append(r)
        acts = [act(f"{r['key']}_{r['job']}", [], "notebook", "", r["key"],
                    {"ENV": {"value": "@pipeline().parameters.env", "type": "Expression"}})
                for r in _uniq3]
        pl = pipeline("pl_P3_export", acts,
                      f"【阶段3 出报表】{len(acts)} 张 _mf 并行写 MySQL（阶段屏障：等全部计算完成）")
        (OUT / "pipelines" / "pl_P3_export.json").write_text(
            json.dumps(pl, ensure_ascii=False, indent=1), encoding="utf-8")
        master_steps.append("pl_P3_export")

    # ---------- master ----------
    acts, prev = [], None
    for name in master_steps:
        safe = name.replace(".", "_")
        acts.append(act(safe, [prev] if prev else [], "pipeline", name, None,
                        {"env": {"value": "@pipeline().parameters.env", "type": "Expression"}}))
        prev = safe
    pl = pipeline("pl_pams_daily_master", acts,
                  f"每日总控：阶段1 同步 → 阶段2 计算 → 阶段3 出报表，共 {len(master_steps)} 段串行（规范 R-1.10 / R-6.3）")
    pl["properties"]["parameters"] = {"env": {"type": "string", "defaultValue": "sit"}}
    (OUT / "pipelines" / "pl_pams_daily_master.json").write_text(
        json.dumps(pl, ensure_ascii=False, indent=1), encoding="utf-8")

    # ---------- trigger ----------
    trigger = {
        "name": "trg_pams_daily_0020",
        "properties": {
            "type": "ScheduleTrigger",
            "typeProperties": {
                "recurrence": {
                    "frequency": "Day",
                    "interval": 1,
                    "startTime": "2026-12-01T00:20:00+08:00",
                    "timeZone": "Asia/Singapore",
                }
            },
            "pipelines": [{
                "pipelineName": "pl_pams_daily_master",
                "pipelineId": "@@PL_pl_pams_daily_master@@",
                "parameters": {"env": {"value": "sit", "type": "string"}},
            }],
        },
        "description": "全链路唯一 cron（规范 R-6.6）：00:20 触发 master",
    }
    (OUT / "triggers" / "trg_pams_daily_0020.json").write_text(
        json.dumps(trigger, ensure_ascii=False, indent=1), encoding="utf-8")

    # ---------- item manifest (fill IDs after deployment) ----------
    rows = []
    for row in mp:
        rows.append({
            "key": row["key"], "layer": row["layer"], "job": row["job"],
            "notebook_name": f"{row['key']}__{row['job']}",
            "notebook_id": "", "workspace_id": "",
            "env_param": "uat", "level": level.get(row["job"], ""),
            "source": row["lakehouse_table"],
        })
    (OUT / "manifests").mkdir(exist_ok=True)
    with (OUT / "manifests" / "item-map.csv").open("w", encoding="utf-8-sig", newline="") as fh:
        w = csv.DictWriter(fh, fieldnames=list(rows[0]))
        w.writeheader()
        w.writerows(rows)

    # ---------- DAG doc ----------
    lvls = Counter(level.get(r["job"], 0) for r in mp)
    doc = ["# 09-orchestration · legacy DAG", "",
           f"节点 {len(mp)}，层级 {len(lvls_all := {level.get(r['job'], 0) for r in mp})}"
           f"（L00–L{max(lvls_all)}），边 {sum(len(v) for v in edges.values())}。", "",
           "依赖来源：DataWorks `prerequisites`（权威）+ 表血缘（仅在不成环时补充）。", "",
           "| 层 | 作业数 | 构成 |", "|---:|---:|---|"]
    for lv in sorted(lvls_all):
        kinds = Counter(r["layer"] for r in mp if level.get(r["job"], 0) == lv)
        doc.append(f"| L{lv:02d} | {sum(kinds.values())} | " +
                   "、".join(f"{k} {v}" for k, v in sorted(kinds.items())) + " |")
    if cross_run:
        doc += ["", f"## 跨轮依赖（{len(cross_run)} 条，血缘上成环、DataWorks 未声明）", "",
                "这些边读的是**上一轮**的表快照，不能再加同轮依赖，否则成环：", ""]
        doc += [f"- `{c}`" for c in cross_run[:40]]
        doc += ["", "> 处理：这些表在 Spark 里读的是上一轮结果，与 MaxCompute 的 `ds` 单分区语义一致。",
                "> 若需要同轮一致，应改成把该表拆成两份（本轮/上轮）或在作业内显式取上一轮快照。"]
    (OUT / "00-dag.md").write_text("\n".join(doc) + "\n", encoding="utf-8")

    print(f"pipelines : {len(list((OUT/'pipelines').glob('*.json')))}")
    print(f"levels    : {len(lvls_all)}  L00..L{max(lvls_all)}")
    print(f"nodes     : {len(mp)}  edges: {sum(len(v) for v in edges.values())}")
    print("by level  : " + "  ".join(
        f"L{k}={sum(1 for r in mp if level.get(r['job'], 0) == k)}" for k in sorted(lvls_all)))
    if cross_run:
        print(f"cross-run : {len(cross_run)} (血缘成环，已排除，详见 00-dag.md)")


if __name__ == "__main__":
    main()