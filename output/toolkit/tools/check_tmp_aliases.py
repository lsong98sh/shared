"""Check whether the three DW temp-table columns now carry aliases."""
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
COLS = ("order_date_special_define", "created_by", "offer_commission_gst_amount")

for proj in ("old", "new"):
    print(f"=== {proj} ===")
    for d in ("04-silver-jobs", "06-gold-jobs"):
        for f in sorted((ROOT / proj / d).glob("*attractions*.sql")):
            t = f.read_text(encoding="utf-8")
            hits = {c: len(re.findall(rf"(?i)AS\s+`?{c}\b", t)) for c in COLS}
            if any(hits.values()):
                print(f"  {f.stem.split('__')[0]}: {hits}")

# 统计 realign 的跳过情况
print("\n=== 列数不匹配（跳过）===")
n = 0
for proj in ("old", "new"):
    for f in list((ROOT / proj / "04-silver-jobs").glob("*.sql")) + list((ROOT / proj / "06-gold-jobs").glob("*.sql")):
        t = f.read_text(encoding="utf-8")
        for m in re.finditer(r"([\w]+): 列数不匹配 (\d+) vs (\d+)，跳过", t):
            n += 1
            if n <= 8:
                print(f"  {proj}/{f.stem.split('__')[0]}: {m.group(1)} {m.group(2)} vs {m.group(3)}")
print(f"  合计 {n} 处")
