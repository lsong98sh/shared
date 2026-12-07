"""Probe starexpand_v2."""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "toolkit/tools"))
import starexpand_v2 as S

REG = {"t1": ["a", "b", "c"], "t2": ["x", "y"]}
CASES = [
    "select * from t1",
    "select a.* from t1 a",
    "select * from (select * from t1) z",
    "select z.* from (select * from t1) z",
    "select count(*) from t1",
    "select * from (select * from t1 a where a.a > 1) z",
]

for c in CASES:
    out, n = S.expand(c, REG)
    flat = out.replace("\n", " ")
    print(f"  in : {c}")
    print(f"  out: {flat}   (n={n})")
    print()