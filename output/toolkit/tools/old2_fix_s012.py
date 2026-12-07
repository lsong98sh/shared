"""修 S012：列清单里去掉 edh_raw 源里不存在的 sap_source_account_book_id / finance_system。

这两列是 SAP 版新增列，legacy 的 edh_raw account_book_flow 没有；
它们只出现在 FROM 子查询的列清单里（SAP 生成器残留），外层逻辑未引用。
"""
from __future__ import annotations

import json
import re
from pathlib import Path

PROJ = Path(__file__).resolve().parents[2] / "old2"
STEM = "S012__pams_generate_acctbookflow_fct_tables_1.2"
DROP = ["sap_source_account_book_id", "finance_system"]


def main() -> None:
    f = PROJ / "04-silver-jobs" / f"{STEM}.sql"
    t = f.read_text(encoding="utf-8")
    n_total = 0
    for col in DROP:
        pat = re.compile(rf",?\s*`{col}`(?=\s*,|\s+from)", re.I)
        t, n = pat.subn(lambda m: ("," if m.group(0).startswith(",") else ""), t)
        n_total += n
        print(f"  {col}: 删除 {n} 处")
    f.write_text(t, encoding="utf-8")

    nb = PROJ / "04-silver-jobs" / f"{STEM}.ipynb"
    d = json.loads(nb.read_text(encoding="utf-8"))
    n_nb = 0
    for c in d["cells"]:
        if c["cell_type"] != "code":
            continue
        src = "".join(c["source"])
        s2 = src
        k = 0
        for col in DROP:
            pat = re.compile(rf",?\s*`{col}`(?=\s*,|\s+from)", re.I)
            s2, n2 = pat.subn(lambda m: ("," if m.group(0).startswith(",") else ""), s2)
            k += n2
        if k:
            c["source"] = s2.splitlines(keepends=True)
            n_nb += k
    if n_nb:
        nb.write_text(json.dumps(d, ensure_ascii=False, indent=1), encoding="utf-8")
    print(f"notebook 删除 {n_nb} 处")

    # 复验
    t = f.read_text(encoding="utf-8")
    for col in DROP:
        print(f"  残留 {col}: {len(re.findall(col, t, re.I))}")
    # 括号平衡
    bal, q = 0, None
    for ch in t:
        if q:
            if ch == q:
                q = None
            continue
        if ch in "'\"":
            q = ch
        elif ch == "(":
            bal += 1
        elif ch == ")":
            bal -= 1
    print(f"  括号差: {bal}")


if __name__ == "__main__":
    main()