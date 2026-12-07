"""Classify every trunc() call: numeric vs date."""
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
PAT = re.compile(r"(?i)\btrunc\s*\(")

seen = {}
for proj in ("old", "new"):
    for d in ("04-silver-jobs", "06-gold-jobs"):
        for f in (ROOT / proj / d).glob("*.sql"):
            t = f.read_text(encoding="utf-8", errors="replace")
            for m in PAT.finditer(t):
                # 取到配对右括号
                depth, q, j = 0, None, m.end() - 1
                while j < len(t):
                    ch = t[j]
                    if q:
                        if ch == q:
                            q = None
                    elif ch in "'\"":
                        q = ch
                    elif ch == "(":
                        depth += 1
                    elif ch == ")":
                        depth -= 1
                        if depth == 0:
                            break
                    j += 1
                inner = t[m.end():j]
                # 顶层逗号判断参数个数
                depth2, q2, parts, buf = 0, None, [], []
                for ch in inner:
                    if q2:
                        buf.append(ch)
                        if ch == q2:
                            q2 = None
                    elif ch in "'\"":
                        q2 = ch
                        buf.append(ch)
                    elif ch == "(":
                        depth2 += 1
                        buf.append(ch)
                    elif ch == ")":
                        depth2 -= 1
                        buf.append(ch)
                    elif ch == "," and depth2 == 0:
                        parts.append("".join(buf).strip())
                        buf = []
                    else:
                        buf.append(ch)
                parts.append("".join(buf).strip())
                kind = f"{len(parts)}arg"
                second = parts[1] if len(parts) > 1 else ""
                if len(parts) == 1:
                    looks_date = bool(re.search(r"(?i)to_date|to_timestamp|date_format|_date\b|_time\b", parts[0]))
                    kind += "/date" if looks_date else "/numeric?"
                elif second.startswith(("'", '"')):
                    kind += "/date"
                else:
                    kind += "/numeric"
                seen.setdefault(kind, []).append(inner[:90].replace("\n", " "))

for k, v in sorted(seen.items()):
    print(f"{k}: {len(v)}")
    for x in v[:2]:
        print(f"   {x}")