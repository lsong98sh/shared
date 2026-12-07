"""Static validator for the generated migration artefacts.

Checks every job in the ledger against the rules in 00-约定/01-翻译与SAP口径.md.
Emits _ledger/validation.json and a human summary.

Usage:
  python task-ms-fabric/tools/validate.py           # all jobs
  python task-ms-fabric/tools/validate.py S059 B007 # selected keys
  python task-ms-fabric/tools/validate.py --strict  # non-zero exit on any HIGH
"""
from __future__ import annotations

import json
import re
import sys
from datetime import datetime, timezone
from pathlib import Path

HERE = Path(__file__).resolve()
MSF = HERE.parents[1]
LEDGER = MSF / "_ledger" / "tasks.json"
OUT = MSF / "_ledger" / "validation.json"

FORBIDDEN = [
    (re.compile(r"insert\s+overwrite", re.I), "FORBIDDEN insert overwrite"),
    (re.compile(r"partition\s*\(\s*ds\b", re.I), "FORBIDDEN partition(ds)"),
    (re.compile(r"\bds\s*=\s*'100031'", re.I), "FORBIDDEN ds='100031'"),
    (re.compile(r"\bmapjoin\b", re.I), "FORBIDDEN mapjoin hint"),
    (re.compile(r"\bwm_concat\b", re.I), "FORBIDDEN wm_concat"),
]

# bronze is allowed (and expected) to SELECT * — automatic schema evolution.
# silver / gold must list columns explicitly.
SELECT_STAR = (re.compile(r"\bselect\s+\*\s+from\s+", re.I),
               "FORBIDDEN select * (silver/gold must list columns explicitly)")

WARN = [
    (re.compile(r"cast\s*\([^)]*\bas\s+decimal\s*\)", re.I), "WARN decimal without precision"),
    (re.compile(r"\bnvl\s*\(", re.I), "WARN nvl() — prefer coalesce()"),
]

PIPE_OR = re.compile(r"(?<!')\|\|(?!')")
DECODE_MULTI = re.compile(r"\bdecode\s*\(([^()]*)\)", re.I)
TABLE_REF = re.compile(r"\b(?:from|join)\s+([a-z_][a-z0-9_]*)", re.I)
ALLOWED_PREFIX = ("bronze_", "silver_", "gold_", "framework.", "framework_t_", "framework_control_",
                  "framework_audit_")
SOURCE_PREFIX = ("rwsdb_", "bme", "mysql", "odps_")   # bronze sources / external systems


def read_job_files(entry: dict) -> dict[str, Path]:
    found = {}
    for layer in ("bronze", "silver", "gold"):
        for ext in (".sql", ".py"):
            p = MSF / layer / f"{entry['key']}__{entry['job']}{ext}"
            if p.exists():
                found[ext] = p
    return found


def lint_sql(text: str, full: bool = True, layer: str = "") -> list[dict]:
    """full=True for .sql (checks table refs too); full=False for .py (patterns only)."""
    issues: list[dict] = []
    code_only = re.sub(r"--[^\n]*", "", text)          # drop line comments
    rules = FORBIDDEN + ([] if layer == "bronze" else [SELECT_STAR])
    for rx, msg in rules:
        if rx.search(code_only):
            issues.append({"level": "HIGH", "rule": msg, "detail": _ctx(code_only, rx)})
    for rx, msg in WARN:
        if rx.search(code_only):
            issues.append({"level": "LOW", "rule": msg, "detail": _ctx(code_only, rx)})

    if not full:
        return issues

    for m in PIPE_OR.finditer(code_only):
        issues.append({"level": "HIGH", "rule": "FORBIDDEN || concatenation (Spark: logical OR)",
                       "detail": code_only[max(0, m.start() - 40):m.start() + 40].replace("\n", " ")})

    for m in DECODE_MULTI.finditer(code_only):
        args = m.group(1).count(",")
        if args >= 2:
            issues.append({"level": "HIGH", "rule": "FORBIDDEN multi-arg decode()",
                           "detail": m.group(0)[:80].replace("\n", " ")})

    for m in TABLE_REF.finditer(code_only):
        name = m.group(1).lower()
        if name in ("select", "lateral", "table", "values", "unnest"):
            continue
        if not (name.startswith(ALLOWED_PREFIX) or name.startswith(SOURCE_PREFIX)):
            issues.append({"level": "HIGH", "rule": f"non-conforming table reference: {name}",
                           "detail": name})
    return issues


def _ctx(text: str, rx: re.Pattern) -> str:
    m = rx.search(text)
    if not m:
        return ""
    return text[max(0, m.start() - 40):m.start() + 60].replace("\n", " ")


def main(argv: list[str]) -> int:
    strict = "--strict" in argv
    only = {a for a in argv[1:] if not a.startswith("--")}

    ledger = json.loads(LEDGER.read_text(encoding="utf-8"))
    results, counts = [], {"HIGH": 0, "LOW": 0, "ok": 0, "missing": 0}

    for entry in ledger["jobs"]:
        if only and entry["key"] not in only:
            continue
        files = read_job_files(entry)
        expected = entry["outputs_expected"]
        missing = [e for e in expected if not (MSF / e).exists()]

        issues: list[dict] = []
        for ext, path in files.items():
            if ext in (".sql", ".py"):
                issues += lint_sql(path.read_text(encoding="utf-8"), full=(ext == ".sql"),
                                   layer=entry["layer"])

        if entry["sap_required"]:
            blob = "".join(p.read_text(encoding="utf-8") for p in files.values())
            if not re.search(r"has_psft|has_sap|source_system", blob, re.I):
                issues.append({"level": "HIGH", "rule": "SAP required but no has_psft/has_sap branch",
                               "detail": entry["job"]})

        if missing:
            counts["missing"] += 1
        high = sum(1 for i in issues if i["level"] == "HIGH")
        low = sum(1 for i in issues if i["level"] == "LOW")
        counts["HIGH"] += high
        counts["LOW"] += low
        if not issues and not missing:
            counts["ok"] += 1

        results.append({"key": entry["key"], "job": entry["job"], "layer": entry["layer"],
                        "files": sorted(p.name for p in files.values()),
                        "missing": missing, "high": high, "low": low, "issues": issues})

    report = {"ran_at": datetime.now(timezone.utc).isoformat(timespec="seconds"),
              "counts": counts, "results": results}
    OUT.write_text(json.dumps(report, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")

    print(f"validated {len(results)} jobs -> {OUT.relative_to(MSF).as_posix()}")
    print(f"  clean={counts['ok']}  high={counts['HIGH']}  low={counts['LOW']}  incomplete={counts['missing']}")
    for r in results:
        if r["high"]:
            print(f"  HIGH {r['key']} {r['job']}: " + "; ".join(i["rule"] for i in r["issues"] if i["level"] == "HIGH")[:160])

    return 1 if (strict and counts["HIGH"]) else 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv))
