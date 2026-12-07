"""把生成的工程部署到 Fabric workspace —— 只创建，绝不删除或覆盖。

用法（在 output/toolkit/tools/ 下）：

    $PY deploy_fabric.py plan     --project ../../new --workspace < GUID >
    $PY deploy_fabric.py notebooks --project ../../new --workspace < GUID > --token <TOKEN>
    $PY deploy_fabric.py pipelines --project ../../new --workspace < GUID > --token <TOKEN>

安全约定（对应"不要动已有实验对象"的要求）：
  * 只调 POST（创建），从不调 DELETE / PATCH
  * 目标名已存在 -> 记为 CONFLICT 并跳过，不覆盖、不改名
  * 拿到 id 后写入 output/<proj>/09-orchestration/manifests/item-map.csv 的 notebook_id 列
  * plan 模式完全离线，不发任何请求

Token 获取：
    az account get-access-token --resource https://api.fabric.microsoft.com --query accessToken -o tsv
"""
from __future__ import annotations

import argparse
import base64
import csv
import json
import sys
import time
import urllib.error
import urllib.parse
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]      # output/
API = "https://api.fabric.microsoft.com/v1"


# ---------------------------------------------------------------- http
def call(method: str, url: str, token: str, body: dict | None = None) -> tuple[int, dict, dict]:
    data = json.dumps(body).encode("utf-8") if body is not None else None
    req = urllib.request.Request(url, data=data, method=method)
    req.add_header("Authorization", f"Bearer {token}")
    req.add_header("Content-Type", "application/json")
    try:
        with urllib.request.urlopen(req, timeout=120) as r:
            raw = r.read().decode("utf-8") or "{}"
            return r.status, dict(r.headers), (json.loads(raw) if raw.strip().startswith("{") else {})
    except urllib.error.HTTPError as e:
        raw = e.read().decode("utf-8", "replace")
        try:
            payload = json.loads(raw)
        except Exception:
            payload = {"raw": raw}
        return e.code, dict(e.headers), payload


def wait_lro(location: str, token: str, timeout: int = 600) -> dict:
    """Fabric 的创建是长任务：202 + Location，轮询到 Succeeded。"""
    deadline = time.time() + timeout
    while time.time() < deadline:
        code, headers, payload = call("GET", location, token)
        status = (payload.get("status") or "").lower()
        if status in ("succeeded", "completed"):
            return payload
        if status in ("failed", "cancelled"):
            raise RuntimeError(f"LRO 失败: {json.dumps(payload, ensure_ascii=False)[:400]}")
        time.sleep(3)
    raise TimeoutError(f"LRO 超时: {location}")


def list_items(ws: str, token: str, type_: str) -> list[dict]:
    out, url = [], f"{API}/workspaces/{ws}/items?type={urllib.parse.quote(type_)}"
    while url:
        code, headers, payload = call("GET", url, token)
        if code != 200:
            raise RuntimeError(f"列 item 失败 {code}: {json.dumps(payload, ensure_ascii=False)[:300]}")
        out += payload.get("value", [])
        url = payload.get("continuationUri")
        if url and not url.startswith("http"):
            url = API + url
    return out


# ---------------------------------------------------------------- project model
def load_manifest(proj: Path) -> list[dict]:
    for p in (proj / "workspace").rglob("_manifest.csv"):
        return list(csv.DictReader(p.open(encoding="utf-8-sig")))
    raise SystemExit(f"{proj} 下找不到 workspace/**/_manifest.csv，先跑 build_workspace_layout.py")


def load_item_map(proj: Path) -> tuple[Path, list[dict]]:
    p = proj / "09-orchestration/manifests/item-map.csv"
    if not p.exists():
        return p, []
    return p, list(csv.DictReader(p.open(encoding="utf-8-sig")))


def detect_conflicts(proj: Path) -> None:
    """离线检查：同一批里有没有重名（Fabric item 名在 workspace 内唯一）。"""
    man = load_manifest(proj)
    seen: dict[tuple[str, str], str] = {}
    bad = []
    for m in man:
        k = (m["type"], m["item"])
        if k in seen:
            bad.append((m["type"], m["item"], seen[k], m["path"]))
        seen[k] = m["path"]
    print(f"  待部署 item {len(man)} 个：", end="")
    from collections import Counter
    print(dict(Counter(m["type"] for m in man)))
    if bad:
        print("  [冲突] 批内重名：")
        for t, n, a, b in bad[:10]:
            print(f"    {t} {n}\n      {a}\n      {b}")
    else:
        print("  [OK] 批内无重名")


def plan(proj: Path) -> None:
    print(f"== plan: {proj} ==")
    detect_conflicts(proj)

    # 占位符覆盖检查
    missing = 0
    for f in sorted((proj / "09-orchestration/pipelines").glob("*.json")):
        t = f.read_text(encoding="utf-8")
        nb = t.count("@@NB_")
        pl = t.count("@@PL_")
        ws = t.count("@@WORKSPACE_ID@@")
        en = t.count("@@ENV@@")
        print(f"  {f.stem:34s} NB={nb:3d} PL={pl:2d} WS={ws:d} ENV={en:d}")
        missing += pl  # 只有 pipeline-invoke 的 PL 占位符要先有 pipeline id
    print(f"\n  需要先解析的 pipeline 引用：{missing} 处（建完全部 pipeline 后回填）")
    print("  notebook 引用由 item-map.csv 的 notebook_id 提供")


# ---------------------------------------------------------------- deploy
def b64(path: Path) -> str:
    return base64.b64encode(path.read_bytes()).decode("ascii")


def create_items(proj: Path, ws: str, token: str, type_: str, part_name: str, dry: bool) -> dict[str, str]:
    """创建某一类 item，返回 {显示名: id}。已存在同名则跳过。"""
    man = [m for m in load_manifest(proj) if m["type"] == type_]
    if not man:
        return {}
    existing = {i["displayName"]: i["id"] for i in list_items(ws, token, type_)} if not dry else {}
    if existing:
        print(f"  目标 workspace 已有 {len(existing)} 个 {type_}，同名的会跳过")

    ids: dict[str, str] = {}
    created = skipped = failed = 0
    for m in man:
        name = m["item"]
        if name in existing:
            ids[name] = existing[name]
            skipped += 1
            continue
        if dry:
            print(f"    [plan] 将创建 {type_} {name}")
            continue
        body = {
            "displayName": name,
            "type": type_,
            "definition": {"parts": [{
                "path": part_name,
                "payload": b64(ROOT / m["path"] if not Path(m["path"]).is_absolute() else Path(m["path"])),
                "payloadType": "InlineBase64",
            }]},
        }
        code, headers, payload = call("POST", f"{API}/workspaces/{ws}/items", token, body)
        if code in (200, 201):
            ids[name] = payload.get("id", "")
            created += 1
        elif code == 202:
            loc = headers.get("Location") or headers.get("location")
            res = wait_lro(loc, token)
            ids[name] = res.get("id") or (res.get("result") or {}).get("id", "")
            created += 1
        elif code == 409:
            print(f"    [conflict] {name} 已存在，跳过")
            skipped += 1
        else:
            print(f"    [fail {code}] {name}: {json.dumps(payload, ensure_ascii=False)[:200]}")
            failed += 1
    print(f"  创建 {created}，跳过 {skipped}，失败 {failed}")
    return ids


def write_ids(proj: Path, nb_ids: dict[str, str]) -> None:
    p, rows = load_item_map(proj)
    if not rows:
        print("  ! item-map.csv 不存在，跳过回填")
        return
    fields = list(rows[0].keys())
    n = 0
    for r in rows:
        iid = nb_ids.get(r["notebook_name"])
        if iid and not r.get("notebook_id"):
            r["notebook_id"] = iid
            n += 1
    with p.open("w", encoding="utf-8-sig", newline="") as fh:
        w = csv.DictWriter(fh, fieldnames=fields)
        w.writeheader()
        w.writerows(rows)
    print(f"  回填 notebook_id {n} 行 -> {p.relative_to(ROOT)}")


def resolve_placeholders(text: str, ws: str, env: str, nb: dict[str, str], pl: dict[str, str]) -> str:
    import re
    text = text.replace("@@WORKSPACE_ID@@", ws).replace("@@ENV@@", env)
    text = re.sub(r"@@NB_(\w+)@@", lambda m: nb.get(m.group(1), m.group(0)), text)
    text = re.sub(r"@@PL_(\w+)@@", lambda m: pl.get(m.group(1), m.group(0)), text)
    return text


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("action", choices=["plan", "notebooks", "pipelines"])
    ap.add_argument("--project", required=True)
    ap.add_argument("--workspace", default="")
    ap.add_argument("--token", default="")
    ap.add_argument("--env", default="sit")
    ap.add_argument("--dry-run", action="store_true")
    a = ap.parse_args()

    proj = Path(a.project).resolve()
    if not proj.exists():
        raise SystemExit(f"project not found: {proj}")

    if a.action == "plan":
        plan(proj)
        return

    if not a.workspace or not a.token:
        raise SystemExit("需要 --workspace <GUID> 和 --token <TOKEN>（见文件头）")

    print(f"== {a.action}: {proj.name} -> workspace {a.workspace}{' (dry-run)' if a.dry_run else ''} ==")
    if a.action == "notebooks":
        ids = create_items(proj, a.workspace, a.token, "Notebook", "notebook-content.ipynb", a.dry_run)
        if not a.dry_run and ids:
            write_ids(proj, ids)
        print("\n下一步：pipelines（需要 notebook id 已回填）")
    else:
        _, rows = load_item_map(proj)
        nb = {r["key"]: r["notebook_id"] for r in rows if r.get("notebook_id")}
        missing = [r["key"] for r in rows if not r.get("notebook_id")]
        if missing:
            print(f"  ! 还有 {len(missing)} 个 notebook 没 id，先跑 notebooks：{missing[:8]}")
            sys.exit(2)
        # pipeline 之间互相引用的 id：先建不含 PL 引用的，再建含的
        pl_ids: dict[str, str] = {}
        for _round in range(3):
            man = [m for m in load_manifest(proj) if m["type"] == "DataPipeline"]
            todo = []
            for m in man:
                src = (ROOT / m["path"]).read_text(encoding="utf-8")
                if "@@PL_" in src and not all(
                        f"@@PL_{p}@@" in src and p in pl_ids
                        for p in __import__("re").findall(r"@@PL_(\w+)@@", src)):
                    continue
                todo.append(m)
            if not todo:
                break
            got = create_items(proj, a.workspace, a.token, "DataPipeline", "pipeline-content.json", a.dry_run)
            pl_ids.update({k: v for k, v in got.items()})
            if a.dry_run:
                break
        print(f"  pipeline id 已知 {len(pl_ids)} 个")


if __name__ == "__main__":
    main()
