"""Render Fabric notebooks from the authored .sql / .py artefacts.

silver : <key>__<job>.sql  -> <key>__<job>.ipynb   (one cell per statement block)
bronze : <key>__<job>.sql + .py -> .ipynb          (python cell = PySpark JDBC load)
gold   : <key>__<job>.sql + .py -> .ipynb          (python cell = PySpark JDBC write)

Usage:
  python task-ms-fabric/tools/render.py            # render everything that exists
  python task-ms-fabric/tools/render.py S059       # render one key
"""
from __future__ import annotations

import json
import sys
from pathlib import Path

HERE = Path(__file__).resolve()
MSF = HERE.parents[1]
LAYERS = ("bronze", "silver", "gold")

NOTEBOOK_META = {
    "kernelspec": {"display_name": "Synapse PySpark", "name": "synapse_pyspark",
                   "language": "Python"},
    "language_info": {"name": "python"},
    "dependencies": {"lakehouse": {"default_lakehouse_name": "", "default_lakehouse_workspace_id": ""}},
}


def cell(source: str, kind: str = "code") -> dict:
    return {
        "cell_type": kind,
        "metadata": {},
        "source": source.splitlines(keepends=True),
        **({"outputs": [], "execution_count": None} if kind == "code" else {}),
    }


def notebook(*cells: dict) -> dict:
    return {"cells": list(cells), "metadata": NOTEBOOK_META, "nbformat": 4, "nbformat_minor": 5}


def split_sql(text: str, max_lines: int = 400) -> list[str]:
    """Split a script on blank-line-separated statements; keep each block <= max_lines."""
    blocks, cur = [], []
    for line in text.splitlines(keepends=True):
        cur.append(line)
        stripped = line.strip()
        if stripped.endswith(";") or (stripped == "" and len(cur) > max_lines):
            blocks.append("".join(cur))
            cur = []
    if cur and "".join(cur).strip():
        blocks.append("".join(cur))
    return [b for b in blocks if b.strip()]


def build(source: Path, layer: str) -> dict | None:
    sql = source.with_suffix(".sql")
    py = source.with_suffix(".py")
    key = source.name.split("__", 1)[0]

    if layer == "silver" and sql.exists():
        text = sql.read_text(encoding="utf-8")
        cells = [cell(f"# {source.name}  (rendered from {sql.name})\n")]
        cells += [cell(b) for b in split_sql(text)]
        return notebook(*cells)

    if layer in ("bronze", "gold") and py.exists():
        cells = [cell(f"# {source.name}  (PySpark, rendered from {py.name})\n")]
        if sql.exists():
            cells.append(cell(
                "# ---------------------------------------------------------------\n"
                "# Projection contract (kept in sync with the .sql companion)\n"
                "# ---------------------------------------------------------------\n"
                + sql.read_text(encoding="utf-8")))
        cells.append(cell(py.read_text(encoding="utf-8")))
        return notebook(*cells)

    return None


def main(argv: list[str]) -> int:
    only = set(argv[1:])
    made = skipped = 0
    for layer in LAYERS:
        d = MSF / layer
        if not d.is_dir():
            continue
        stems = sorted({src.stem for src in d.iterdir() if src.suffix in (".sql", ".py")})
        for stem in stems:
            key = stem.split("__", 1)[0]
            if only and key not in only:
                continue
            nb = build(d / f"{stem}.sql", layer)
            if nb is None:
                continue
            out = d / f"{stem}.ipynb"
            out.write_text(json.dumps(nb, indent=1, ensure_ascii=False) + "\n", encoding="utf-8")
            made += 1
            print(f"  rendered {out.relative_to(MSF).as_posix()}")
    print(f"notebooks rendered: {made}, skipped: {skipped}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv))
