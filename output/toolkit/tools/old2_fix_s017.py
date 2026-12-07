"""修 S017：把 FROM (select <83 列>) 里的列清单改成 tmp0 的真实 73 列。

83 列来自 SAP 版 DataWorks 的建表 DDL（因为生成时 ROOT.parent 下存在 dataworks-new），
legacy 作业不该用它。这里按同文件 tmp0 的 CTAS 投影重建列清单。
"""
from __future__ import annotations

import json
import re
from pathlib import Path

PROJ = Path(__file__).resolve().parents[2] / "old2"
STEM = "S017__pams_generate_ticket_pre_tables_2.1.1"


def split_top(s: str) -> list[str]:
    out, buf, depth, q = [], [], 0, None
    for ch in s:
        if q:
            buf.append(ch)
            if ch == q:
                q = None
            continue
        if ch in "'\"":
            q = ch
            buf.append(ch)
        elif ch == "(":
            depth += 1
            buf.append(ch)
        elif ch == ")":
            depth -= 1
            buf.append(ch)
        elif ch == "," and depth == 0:
            out.append("".join(buf).strip())
            buf = []
        else:
            buf.append(ch)
    if "".join(buf).strip():
        out.append("".join(buf).strip())
    return out


def find_kw(s: str, word: str, start: int = 0) -> int:
    pat = re.compile(rf"(?i)\b{word}\b")
    depth, q, i = 0, None, start
    while i < len(s):
        ch = s[i]
        if q:
            if ch == q:
                q = None
            i += 1
            continue
        if ch in "'\"":
            q = ch
            i += 1
            continue
        if ch == "(":
            depth += 1
        elif ch == ")":
            depth -= 1
        elif depth == 0 and pat.match(s, i) and (i == 0 or not (s[i - 1].isalnum() or s[i - 1] == "_")):
            return i
        i += 1
    return -1


def main() -> None:
    f = PROJ / "04-silver-jobs" / f"{STEM}.sql"
    t = f.read_text(encoding="utf-8")

    # tmp0 的 CTAS 投影 -> 真实列名
    m = re.search(r"(?is)CREATE\s+OR\s+REPLACE\s+TABLE\s+parms\.silver_job_sit_dws_fixed_commission_rws_tmp0\b"
                  r"[^\n]*?USING\s+DELTA\s+AS", t)
    if not m:
        raise SystemExit("找不到 tmp0 的 CTAS")
    body = t[m.end():]
    sel = find_kw(body, "select")
    frm = find_kw(body, "from", sel + 6)
    items = split_top(body[sel + 6:frm])
    cols = []
    for it in items:
        mm = re.search(r"(?i)\bas\s+`?(\w+)`?\s*$", it.strip())
        if not mm:
            raise SystemExit(f"无法取列名: {it[:60]}")
        cols.append(mm.group(1))
    print(f"tmp0 真实列数: {len(cols)}")

    # 目标语句：FROM (select <列清单> FROM ...tmp0...)
    pat = re.compile(
        r"(?is)FROM\s*\(\s*select\s+((?:`\w+`\s*,\s*)*`\w+`)\s+FROM\s+parms\.silver_job_sit_dws_fixed_commission_rws_tmp0")
    mm = pat.search(t)
    if not mm:
        raise SystemExit("找不到目标语句的列清单")
    old_cols = re.findall(r"`(\w+)`", mm.group(1))
    print(f"原列清单: {len(old_cols)}  多出: {[c for c in old_cols if c not in cols]}")

    new_list = ", ".join(f"`{c}`" for c in cols)
    t2 = t[:mm.start(1)] + new_list + t[mm.end(1):]
    f.write_text(t2, encoding="utf-8")
    print("已替换为 73 列")

    # notebook 同步
    nb = PROJ / "04-silver-jobs" / f"{STEM}.ipynb"
    d = json.loads(nb.read_text(encoding="utf-8"))
    n = 0
    for c in d["cells"]:
        if c["cell_type"] != "code":
            continue
        src = "".join(c["source"])
        if "silver_job_sit_dws_fixed_commission_rws_tmp0" in src and "`order_no`" in src:
            m2 = pat.search(src)
            if m2:
                c["source"] = (src[:m2.start(1)] + new_list + src[m2.end(1):]).splitlines(keepends=True)
                n += 1
    if n:
        nb.write_text(json.dumps(d, ensure_ascii=False, indent=1), encoding="utf-8")
    print(f"notebook 同步 {n} 个 cell")


if __name__ == "__main__":
    main()