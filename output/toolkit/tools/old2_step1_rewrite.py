"""old2 改造第 1 步：silver/gold 里的 bronze 引用 -> edh_raw 的真实表名。

只改 SQL 与 notebook 文本，不动逻辑。
"""
from __future__ import annotations

import json
import re
from collections import Counter
from pathlib import Path

OUT = Path(__file__).resolve().parents[2]      # shared/output
PROJ = OUT / "old2"
MAP = json.loads((PROJ / "contracts/bronze-replace.json").read_text(encoding="utf-8"))


def rewrite(text: str) -> tuple[str, Counter]:
    cnt: Counter = Counter()
    # 长的优先，避免前缀互相覆盖
    for ours in sorted(MAP, key=len, reverse=True):
        target = MAP[ours]
        # 带 schema 前缀的写法
        pat = re.compile(rf"(?<![\w.])(?:parms|bme)\s*\.\s*{re.escape(ours)}(?![\w])", re.I)
        text, n1 = pat.subn(target, text)
        # 裸表名
        pat2 = re.compile(rf"(?<![\w.]){re.escape(ours)}(?![\w])", re.I)
        text, n2 = pat2.subn(target, text)
        n = n1 + n2
        if n:
            cnt[ours] = n
    return text, cnt


def main() -> None:
    total: Counter = Counter()
    touched = []
    for d in ("04-silver-jobs", "06-gold-jobs"):
        for f in sorted((PROJ / d).glob("*.sql")):
            t = f.read_text(encoding="utf-8")
            new, cnt = rewrite(t)
            if cnt:
                f.write_text(new, encoding="utf-8")
                total.update(cnt)
                touched.append((f"{d}/{f.name}", sum(cnt.values())))

    # notebook 同步（job 实际执行的是 ipynb）
    nb_counts = []
    for d in ("04-silver-jobs", "06-gold-jobs"):
        for f in sorted((PROJ / d).glob("*.ipynb")):
            raw = f.read_text(encoding="utf-8")
            new, cnt = rewrite(raw)
            if cnt:
                f.write_text(new, encoding="utf-8")
                total.update(cnt)
                nb_counts.append((f.name, sum(cnt.values())))

    print(f"改写引用 {sum(total.values())} 处，涉及 {len(touched)} 个 SQL / {len(nb_counts)} 个 notebook")
    for name, n in touched[:10]:
        print(f"  {name[:56]:58s} {n}")
    print("\n按表统计（前 10）:")
    for k, v in total.most_common(10):
        print(f"  {k:56s} {v}")

    # 残留检查
    left = 0
    for d in ("04-silver-jobs", "06-gold-jobs"):
        for f in (PROJ / d).glob("*.sql"):
            t = f.read_text(encoding="utf-8")
            for ours in MAP:
                left += len(re.findall(rf"(?<![\w.]){re.escape(ours)}(?![\w])", t, re.I))
    print(f"\n残留旧 bronze 名: {left}")


if __name__ == "__main__":
    main()