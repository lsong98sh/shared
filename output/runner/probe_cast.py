"""Isolate which construct databricks dialect rejects."""
import sqlglot

CASES = [
    "select concat(cast(cast(c.gst_rate * 100 as bigint) as int), '%') AS gst_rate",
    "select cast(cast(x as bigint) as int) AS y",
    "select concat(cast(x as bigint), '%') AS y",
    "select `a`, concat(cast(cast(c.gst_rate * 100 as bigint) as int), '%') AS gst_rate from t",
]

for d in ("databricks", "spark", "hive"):
    print(f"--- {d} ---")
    for s in CASES:
        try:
            sqlglot.parse_one(s, read=d)
            print(f"  OK   {s[:64]}")
        except Exception as e:
            print(f"  FAIL {s[:64]} -> {type(e).__name__}: {str(e).splitlines()[0][:70]}")