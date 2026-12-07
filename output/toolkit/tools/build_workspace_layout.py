"""Materialise a Fabric-workspace-shaped tree from the generated project.

磁盘布局是「DDL / 作业」分离的开发视图；这个脚本产出与 Fabric workspace 一一对应的视图：

  workspace/<WORKSPACE>/<FOLDER>/
      00-bootstrap/  10-bronze/  20-silver/  30-gold/  40-export/  90-orchestration/

同时把每个 notebook 的 default_lakehouse_name 填上（生成器只占了空串）。
"""
from __future__ import annotations

import json
import os
import shutil
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]

# 可用环境变量覆盖，默认对齐已确认的 workspace 树
ENV = os.environ.get("MSF_ENV", "SIT")
WORKSPACE = os.environ.get("MSF_WORKSPACE", f"EDH-NG-{ENV}-BT")
FOLDER = os.environ.get("MSF_FOLDER", f"PAMS_REPORT_{ENV}")
LAKEHOUSE = os.environ.get("MSF_LAKEHOUSE", f"PAMS_LH_{ENV}")

LAYERS = [
    # (磁盘目录, glob, workspace 子目录, 说明)
    ("00-bootstrap", "*.ipynb", "00-bootstrap", "一次性初始化"),
    ("02-bronze-jobs", "**/*.ipynb", "10-bronze", "入湖"),
    ("04-silver-jobs", "*.ipynb", "20-silver", "中间层"),
    ("06-gold-jobs", "*.ipynb", "30-gold", "报表层"),
    ("08-export-jobs", "*.ipynb", "40-export", "出湖"),
]


def patch_lakehouse(nb_path: Path, lakehouse: str) -> bool:
    try:
        nb = json.loads(nb_path.read_text(encoding="utf-8"))
    except Exception:
        return False
    meta = nb.setdefault("metadata", {})
    dep = meta.setdefault("dependencies", {}).setdefault("lakehouse", {})
    before = dep.get("default_lakehouse_name", "")
    dep["default_lakehouse_name"] = lakehouse
    dep.setdefault("default_lakehouse_workspace_id", "")
    if before != lakehouse:
        nb_path.write_text(json.dumps(nb, ensure_ascii=False, indent=1), encoding="utf-8")
        return True
    return False


def main() -> None:
    proj = Path(sys.argv[1]) if len(sys.argv) > 1 else ROOT / "new"
    if not proj.exists():
        print(f"project not found: {proj}")
        sys.exit(2)

    base = proj / "workspace" / WORKSPACE / FOLDER
    if (proj / "workspace").exists():
        shutil.rmtree(proj / "workspace")

    manifest = []
    for src_dir, pattern, dst_dir, desc in LAYERS:
        src = proj / src_dir
        if not src.exists():
            print(f"  ! 缺目录 {src_dir}")
            continue
        target = base / dst_dir
        target.mkdir(parents=True, exist_ok=True)
        n = 0
        for f in sorted(src.glob(pattern)):
            dst = target / f.name
            shutil.copy2(f, dst)
            promoted = patch_lakehouse(dst, LAKEHOUSE)
            manifest.append({
                "layer": dst_dir, "item": f.stem, "type": "Notebook",
                "path": str(dst.relative_to(proj)).replace("\\", "/"),
                "lakehouse": LAKEHOUSE, "lakehouse_patched": promoted,
            })
            n += 1
        print(f"  {dst_dir:18s} {n:3d} notebooks   ({desc})")

    # 编排：pipeline + trigger
    orch = base / "90-orchestration"
    orch.mkdir(parents=True, exist_ok=True)
    n_pl = n_tr = 0
    for f in sorted((proj / "09-orchestration/pipelines").glob("*.json")):
        shutil.copy2(f, orch / f.name)
        n_pl += 1
        manifest.append({"layer": "90-orchestration", "item": f.stem, "type": "DataPipeline",
                         "path": str((orch / f.name).relative_to(proj)).replace("\\", "/"),
                         "lakehouse": "", "lakehouse_patched": False})
    for f in sorted((proj / "09-orchestration/triggers").glob("*.json")):
        shutil.copy2(f, orch / f.name)
        n_tr += 1
    print(f"  {'90-orchestration':18s} {n_pl:3d} pipelines + {n_tr} trigger")

    # 清单
    import csv
    with (base / "_manifest.csv").open("w", encoding="utf-8-sig", newline="") as fh:
        w = csv.DictWriter(fh, fieldnames=["layer", "item", "type", "path", "lakehouse", "lakehouse_patched"])
        w.writeheader()
        w.writerows(manifest)

    # 说明
    (proj / "workspace" / "README.md").write_text(f"""# workspace/ —— 与 Fabric workspace 一一对应的视图

```
{WORKSPACE}/                ← workspace 名
└─ {FOLDER}/                ← 工程文件夹
   ├─ 00-bootstrap/        一次性初始化
   ├─ 10-bronze/           入湖
   ├─ 20-silver/           中间层
   ├─ 30-gold/             报表层
   ├─ 40-export/           出湖
   └─ 90-orchestration/    Data Pipeline + Schedule trigger
```

- 只放 **Fabric item**（Notebook / DataPipeline）。DDL、contracts、_parse、tools 不是 item，留在工程目录。
- 每个 notebook 的 `metadata.dependencies.lakehouse.default_lakehouse_name` 已填为 `{LAKEHOUSE}`。
- `_manifest.csv` 是导入清单：层、item 名、类型、相对路径、湖名。

生成参数可用环境变量覆盖：`MSF_ENV` / `MSF_WORKSPACE` / `MSF_FOLDER` / `MSF_LAKEHOUSE`。

重新生成：

```powershell
python ../../toolkit/tools/build_workspace_layout.py .
```
""", encoding="utf-8")

    total_nb = sum(1 for m in manifest if m["type"] == "Notebook")
    print(f"\nworkspace 树: {base.relative_to(proj)}")
    print(f"  notebook {total_nb} + pipeline {n_pl} + trigger {n_tr}")


if __name__ == "__main__":
    main()