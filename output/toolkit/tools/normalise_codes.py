"""Normalise the decoded node sources: turn \\uXXXX and \\n escapes into real text."""
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
CODE = ROOT / "new/_parse/code"


def unescape(s: str) -> str:
    s = re.sub(r"\\u([0-9a-fA-F]{4})", lambda m: chr(int(m.group(1), 16)), s)
    s = re.sub(r"\\U([0-9a-fA-F]{8})", lambda m: chr(int(m.group(1), 16)), s)
    return (s.replace("\\r\\n", "\n").replace("\\n", "\n").replace("\\t", "\t")
             .replace('\\"', '"').replace("\\'", "'"))


def main() -> None:
    n = changed = 0
    for p in sorted(CODE.glob("*.txt")):
        raw = p.read_text(encoding="utf-8")
        out = unescape(raw)
        n += 1
        if out != raw:
            p.write_text(out, encoding="utf-8")
            changed += 1
    print(f"normalised {changed}/{n} files")

    sample = CODE / "pams_generate_finance_system_set.txt"
    if sample.exists():
        print("\n--- 抽样 ---")
        for line in sample.read_text(encoding="utf-8").splitlines()[:8]:
            print("  ", line[:100])


if __name__ == "__main__":
    main()