"""把 gold 表列也加进 STAR_REGISTRY，让 select * from <gold> 能展开。"""
from __future__ import annotations

from pathlib import Path

p = Path(__file__).resolve().parents[1] / "toolkit/tools/gen_silver_gold.py"
t = p.read_text(encoding="utf-8")

OLD = '''    reg: dict[str, list[str]] = {}
    reg.update(starexpand.load_bronze_columns(PROJ / "01-bronze-ddl"))'''

NEW = '''    reg: dict[str, list[str]] = {}
    reg.update(starexpand.load_bronze_columns(PROJ / "01-bronze-ddl"))
    # gold 表：报表契约 + 05-gold-ddl（self-rewrite 的 select * 需要）
    try:
        _c = realign_gold.load_contract(MSF / "contracts/report-contract.json")
        for _k, _v in _c.items():
            reg[f"gold_report_{_k.split('report_')[-1]}"] = _v
            reg[_k] = _v
    except Exception:
        pass
    import ddlcols_shim  # noqa: F401''' ''.replace("    import ddlcols_shim  # noqa: F401", "")

if OLD in t:
    t = t.replace(OLD, NEW, 1)
    p.write_text(t, encoding="utf-8")
    print("gold registry: ok")
else:
    print("gold registry: MISS")