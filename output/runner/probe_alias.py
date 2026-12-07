"""Test the gst_rate alias rule."""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "toolkit/tools"))
import aliasfix

BARE = "concat(cast(cast(c.gst_rate * 100 as bigint) as int), '%')"
ALIASED = BARE + " AS gst_rate"

for s in (BARE, ALIASED):
    out, n = aliasfix.alias_gst_rate(s)
    print(f"  n={n}  in : {s}")
    print(f"         out: {out}")