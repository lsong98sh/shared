"""Compare old vs new on: shared lakehouse table names, and report _mf column counts."""
import csv
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
O = ROOT / "old"
N = ROOT / "new"

om = list(csv.DictReader((O / "10-mapping/mapping.csv").open(encoding="utf-8-sig")))
nm = list(csv.DictReader((N / "10-mapping/mapping.csv").open(encoding="utf-8-sig")))

ot = {r["lakehouse_table"] for r in om if r["layer"] in ("bronze", "silver", "gold")}
nt = {r["lakehouse_table"] for r in nm if r["layer"] in ("bronze", "silver", "gold")}
print(f"old 湖内表 {len(ot)}，new 湖内表 {len(nt)}")
print(f"  同名 {len(ot & nt)} 张  （old 独有 {len(ot - nt)}，new 独有 {len(nt - ot)}）")
print("  同名样例:", sorted(ot & nt)[:6])

print()
print("=== 出湖 _mf 列数对比 ===")
def exp_cols(p):
    d = json.loads((p / "contracts/report-contract.json").read_text(encoding="utf-8"))
    m = d.get("mapping")
    if isinstance(m, dict):
        return {k: len(v) for k, v in m.items()}
    return {}

oe, ne = exp_cols(O), exp_cols(N)
print(f"{'表':<48}{'old':>6}{'new':>6}{'差':>5}")
for t in sorted(set(oe) & set(ne)):
    a, b = oe[t], ne[t]
    print(f"{t:<48}{a:>6}{b:>6}{b-a:>+5}")
print(f"  仅 old 有: {sorted(set(oe)-set(ne))}")
print(f"  仅 new 有: {sorted(set(ne)-set(oe))}")
