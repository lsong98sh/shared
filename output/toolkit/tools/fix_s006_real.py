"""真正修 S006：把注释掉的 3+1 个取值恢复，与 14/12 列 schema 对齐。

两处都要改：shared 与 pams 的模板、以及已生成的 old / old2 作业与 notebook。
"""
from __future__ import annotations

import json
import re
from pathlib import Path

TARGETS = [
    Path(r"E:\XJPprojects\shared\output\toolkit\templates\S006__decode_json.py"),
    Path(r"E:\XJPprojects\pams-dataworks\output\toolkit\templates\S006__decode_json.py"),
    Path(r"E:\XJPprojects\shared\output\old\04-silver-jobs\S006__decode_json.py"),
    Path(r"E:\XJPprojects\shared\output\old2\04-silver-jobs\S006__decode_json.py"),
    Path(r"E:\XJPprojects\pams-dataworks\output\old\04-silver-jobs\S006__decode_json.py"),
    Path(r"E:\XJPprojects\pams-dataworks\output\new\04-silver-jobs\S020__decode_json.py"),
]

REPS = [
    (
        '            # 差值 a：目标表无以下 3 列，保留表达式备查\n'
        '            # check_empty_list(get_target_value("barcode", val, [])),\n'
        '            # safe_decimal(check_empty_list(get_target_value("unitTaxAmount", val, []))),\n'
        '            # safe_decimal(check_empty_list(get_target_value("taxAmount", val, []))),\n',
        '            check_empty_list(get_target_value("barcode", val, [])),\n'
        '            safe_decimal(check_empty_list(get_target_value("unitTaxAmount", val, []))),\n'
        '            safe_decimal(check_empty_list(get_target_value("taxAmount", val, []))),\n',
    ),
    (
        '            # 差值 a：目标表无 barcode 列\n'
        '            # check_empty_list(get_target_value("barCode", val, [])),\n',
        '            check_empty_list(get_target_value("barCode", val, [])),\n',
    ),
]


def apply_py(f: Path) -> int:
    if not f.exists():
        return -1
    t = f.read_text(encoding="utf-8")
    n = 0
    for old, new in REPS:
        if old in t:
            t = t.replace(old, new)
            n += 1
    if n:
        f.write_text(t, encoding="utf-8")
    return n


def apply_ipynb(f: Path) -> int:
    if not f.exists():
        return -1
    nb = json.loads(f.read_text(encoding="utf-8"))
    changed = 0
    for c in nb["cells"]:
        if c["cell_type"] != "code":
            continue
        src = "".join(c["source"])
        new = src
        for a, b in REPS:
            if a in new:
                new = new.replace(a, b)
        if new != src:
            c["source"] = new.splitlines(keepends=True)
            changed += 1
    if changed:
        f.write_text(json.dumps(nb, ensure_ascii=False, indent=1), encoding="utf-8")
    return changed


def main() -> None:
    for f in TARGETS:
        n = apply_py(f)
        mark = "缺" if n < 0 else ("已修" if n else "无需改")
        print(f"  {mark:6s} {f}")
    print()
    for pat in (
        r"E:\XJPprojects\shared\output\old\04-silver-jobs\S006__decode_json.ipynb",
        r"E:\XJPprojects\shared\output\old2\04-silver-jobs\S006__decode_json.ipynb",
        r"E:\XJPprojects\pams-dataworks\output\old\04-silver-jobs\S006__decode_json.ipynb",
        r"E:\XJPprojects\pams-dataworks\output\new\04-silver-jobs\S020__decode_json.ipynb",
    ):
        f = Path(pat)
        n = apply_ipynb(f)
        print(f"  ipynb {'缺' if n < 0 else n} 处: {f.name} ({f.parent.parent.name})")

if __name__ == '__main__':
    main()
