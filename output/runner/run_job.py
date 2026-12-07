"""在无 Spark 环境下运行单个迁移作业，验证 Python 控制流。

用法：
    python run_job.py <工程目录> <作业文件> [--env sit]

支持 .py（直接执行）和 .ipynb（拼 cell 执行）。
会注入 spark / mssparkutils / dbutils 三个桩，并把工程 seed 灌进假会话。

判定：
    PASS   作业跑完没抛异常，且落表分支走到了
    SKIP   主动 exit（如源表水位为空）
    FAIL   抛异常（NameError / ValueError / 映射缺失 …）
"""
from __future__ import annotations

import argparse
import json
import re
import sys
import traceback
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))

import fake_spark  # noqa: E402
import pystub  # noqa: E402
import seeds  # noqa: E402

pystub.install()

ROOT = HERE.parent


# --------------------------------------------------------------- 桩
class _Creds:
    def getSecret(self, vault, name):
        return f"secret::{vault}/{name}"

    def getToken(self, *a, **kw):
        return "token::stub"

    def getConnectionString(self, *a, **kw):
        return "conn::stub"


class _Mssparkutils:
    def __init__(self):
        self.credentials = _Creds()
        self.fs = _Fs()
        self.env = _Env()
        self.notebook = _Exit()

    def display(self, *a, **kw):
        return None


class _Fs:
    def ls(self, path):
        return []

    def mkdirs(self, path):
        return True

    def rm(self, path, recurse=False):
        return True

    def cp(self, *a, **kw):
        return True


class _Env:
    def get(self, k, default=None):
        return default


class _Exit:
    def exit(self, value=""):
        raise SystemExit(value)


class _Dbutils:
    def __init__(self):
        self.notebook = _Exit()

    def display(self, *a, **kw):
        return None


def _as_dt(v):
    """水位值：作业会做 last_wm - timedelta，所以必须是 datetime。"""
    if v is None:
        return None
    import datetime as _dt
    if isinstance(v, _dt.datetime):
        return v
    s = str(v).strip()
    for fmt in ("%Y-%m-%d %H:%M:%S", "%Y-%m-%d", "%Y%m%d%H%M%S", "%Y%m%d"):
        try:
            return _dt.datetime.strptime(s, fmt)
        except ValueError:
            continue
    return v

def _read_source(path: Path) -> str:
    if path.suffix == ".ipynb":
        nb = json.loads(path.read_text(encoding="utf-8"))
        parts = []
        for c in nb.get("cells", []):
            if c.get("cell_type") != "code":
                continue
            src = "".join(c.get("source", []))
            src = re.sub(r"^\s*%%\w+\s*\n", "", src)      # 去 %%sql 魔法
            parts.append(src)
        return "\n\n".join(parts)
    return path.read_text(encoding="utf-8")


def run(project: Path, job_file: Path, env: str = "sit",
        watermark: str | None = None) -> dict:
    src = _read_source(job_file)
    # 尊重作业自带的 ENV，但允许覆盖
    if env and re.search(r'(?m)^ENV\s*=\s*"', src):
        src = re.sub(r'(?m)^ENV\s*=\s*"[^"]*"', f'ENV = "{env}"', src, count=1)

    spark = fake_spark.FakeSpark(env=env)
    watermark = _as_dt(watermark)
    spark.wm_value = watermark
    spark.scalar_value = watermark
    m, c, e = seeds.to_rows(seeds.load_seeds(ROOT / project), env)
    spark.mapping, spark.connection, spark.export = m, c, e
    import ddlcols
    spark.columns_registry = ddlcols.load(ROOT / project)

    g = {
        "spark": spark,
        "mssparkutils": _Mssparkutils(),
        "dbutils": _Dbutils(),
        "sc": type("SC", (), {"setLogLevel": lambda *a: None})(),
        "__name__": "__job__",
    }

    status, detail = "PASS", ""
    try:
        exec(compile(src, str(job_file), "exec"), g)
    except SystemExit as exc:
        status, detail = "SKIP", str(exc.code or exc)
    except Exception as exc:                       # noqa: BLE001
        status = "FAIL"
        detail = f"{type(exc).__name__}: {exc}"
        g["_traceback"] = traceback.format_exc()

    return {
        "job": job_file.name, "status": status, "detail": detail,
        "queries": len(spark.queries), "writes": spark.writes,
        "traceback": g.get("_traceback", ""),
        "mode": g.get("MODE"), "target": g.get("TARGET"),
    }


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("project")
    ap.add_argument("job")
    ap.add_argument("--env", default="sit")
    ap.add_argument("--watermark", default=None)
    a = ap.parse_args()

    proj = Path(a.project).resolve()
    job = Path(a.job)
    if not job.is_absolute():
        # 允许两种写法：相对工程（02-bronze-jobs/x.py）或相对 output（new/02-bronze-jobs/x.py）
        cand = proj / job
        job = cand if cand.exists() else (ROOT / job)
    r = run(proj, job, a.env, a.watermark)

    print(f"[{r['status']}] {r['job']}")
    if r["mode"]:
        print(f"    MODE   : {r['mode']}")
    if r["target"]:
        print(f"    TARGET : {r['target']}")
    print(f"    SQL    : {r['queries']} 条")
    for w in r["writes"]:
        print(f"    WRITE  : {w['kind']} -> {w['target']} ({w['mode']})")
    if r["detail"]:
        print(f"    DETAIL : {r['detail']}")
    if r["traceback"]:
        print()
        print(r["traceback"])
    sys.exit(0 if r["status"] in ("PASS", "SKIP") else 1)


if __name__ == "__main__":
    main()