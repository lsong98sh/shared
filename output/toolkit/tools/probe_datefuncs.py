"""Quick probe of the date-function converter."""
import datefuncs as D

CASES = [
    "to_char(to_date(create_time,'yyyy-mm-dd hh:mi:ss'),'yyyymm')",
    "dateadd(a.invoice_date, 1, 'dd')",
    "to_date(x,'yyyy-mm-dd')",
    "to_char(t,'yyyymmdd')",
    "select a, to_char(b,'yyyymm') c from t",
]

for c in CASES:
    out, n = D.convert_date_functions(c)
    print(f"  in : {c}")
    print(f"  out: {out}   (n={n})")
    print()
