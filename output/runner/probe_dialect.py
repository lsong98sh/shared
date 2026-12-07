"""Which dialect parses `CREATE OR REPLACE TABLE ... USING DELTA AS SELECT`?"""
import sqlglot
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
f = ROOT / "old/06-gold-jobs/S023__pams_reports_attractions_sales_3.2.sql"
t = f.read_text(encoding="utf-8", errors="replace")
sql = t.split("-- ---------------------------------------------------------------------------\n", 2)[-1][:800]

CASES = [
    "CREATE OR REPLACE TABLE db.t USING DELTA AS SELECT 1 AS a, 2 AS b",
    "CREATE OR REPLACE TABLE db.t (a INT) USING DELTA AS SELECT 1 AS a",
    "SELECT 1 AS a UNION ALL SELECT 1 AS a",
]

for dialect in ("spark", "databricks", "hive", "mysql"):
    print(f"--- {dialect} ---")
    for s in CASES:
        try:
            sqlglot.parse_one(s, read=dialect)
            print(f"  OK   {s[:60]}")
        except Exception as e:
            print(f"  FAIL {s[:60]} -> {type(e).__name__}: {str(e)[:80]}")