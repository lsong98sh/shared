"""Fake SparkSession for running migration jobs without a cluster.

目的：验证作业的 **Python 控制流** —— 映射解析、水位读取、模式分发、写库分支 ——
不需要 Spark 集群，也不需要 MySQL。

设计：
  * spark.sql(...) 不真正执行，而是按「查询的是哪张框架表 + 哪个 key」返回种子行
  * 所有 DataFrame 操作返回链式对象，记录调用
  * 运行结束后可导出：执行过的 SQL、写操作、退出信号
"""
from __future__ import annotations

import re
from pathlib import Path


# --------------------------------------------------------------- Row
class Row:
    """同时支持 row[0] / row["name"] / row.name / 解包。"""

    def __init__(self, names: list[str], values: list):
        self._names = names
        self._values = list(values)

    def __getitem__(self, k):
        if isinstance(k, int):
            return self._values[k]
        return self._values[self._names.index(k)]

    def __getattr__(self, k):
        try:
            return self._values[self._names.index(k)]
        except ValueError as exc:
            raise AttributeError(k) from exc

    def __iter__(self):
        return iter(self._values)

    def __len__(self):
        return len(self._values)

    def asDict(self):
        return dict(zip(self._names, self._values))

    def __repr__(self):
        return f"Row({', '.join(f'{n}={v!r}' for n, v in zip(self._names, self._values))})"


class Result:
    """spark.sql(...) 的返回值。"""

    def __init__(self, rows: list[Row]):
        self._rows = rows

    def first(self):
        return self._rows[0] if self._rows else None

    def collect(self):
        return list(self._rows)

    def count(self):
        return len(self._rows)

    def __iter__(self):
        return iter(self._rows)


# --------------------------------------------------------------- DataFrame
class FakeDF:
    def __init__(self, session: "FakeSpark", label: str, columns: list[str] | None = None):
        self._s = session
        self._label = label
        self._cols = columns if columns is not None else ["id"]

    # --- 元信息
    @property
    def columns(self):
        return list(self._cols)

    def count(self):
        return self._s.next_count()

    # --- 链式变换
    def _chain(self, op: str, *a, **kw):
        self._s.calls.append((self._label, op, a, kw))
        return self

    def filter(self, *a, **kw): return self._chain("filter", *a, **kw)
    def where(self, *a, **kw): return self._chain("where", *a, **kw)
    def select(self, *a, **kw): return self._chain("select", *a, **kw)
    def selectExpr(self, *a, **kw): return self._chain("selectExpr", *a, **kw)
    def withColumn(self, *a, **kw): return self._chain("withColumn", *a, **kw)
    def withColumnRenamed(self, *a, **kw): return self._chain("withColumnRenamed", *a, **kw)
    def drop(self, *a, **kw): return self._chain("drop", *a, **kw)
    def dropDuplicates(self, *a, **kw): return self._chain("dropDuplicates", *a, **kw)
    def distinct(self): return self._chain("distinct")
    def join(self, *a, **kw): return self._chain("join", *a, **kw)
    def groupBy(self, *a, **kw): return self._chain("groupBy", *a, **kw)
    def agg(self, *a, **kw): return self._chain("agg", *a, **kw)
    def orderBy(self, *a, **kw): return self._chain("orderBy", *a, **kw)
    def sort(self, *a, **kw): return self._chain("sort", *a, **kw)
    def limit(self, *a, **kw): return self._chain("limit", *a, **kw)
    def union(self, *a, **kw): return self._chain("union", *a, **kw)
    def unionAll(self, *a, **kw): return self._chain("unionAll", *a, **kw)
    def dropna(self, *a, **kw): return self._chain("dropna", *a, **kw)
    def fillna(self, *a, **kw): return self._chain("fillna", *a, **kw)
    def cache(self): return self
    def persist(self): return self
    def unpersist(self): return self
    def repartition(self, *a, **kw): return self._chain("repartition", *a, **kw)
    def coalesce(self, *a, **kw): return self._chain("coalesce", *a, **kw)

    def createOrReplaceTempView(self, name):
        self._s.calls.append((self._label, "createOrReplaceTempView", (name,), {}))
        self._s.views[name] = self
        return None

    def toDF(self, *cols):
        if cols:
            self._cols = [str(c) for c in cols]
        self._s.calls.append((self._label, "toDF", cols, {}))
        return self

    def toPandas(self):
        self._s.calls.append((self._label, "toPandas", (), {}))
        return None

    def collect(self):
        self._s.calls.append((self._label, "collect", (), {}))
        return []

    def first(self):
        return self._s.next_row(self._label)

    def head(self, n=None):
        return self.first() if n is None else [self.first()]

    def take(self, n):
        return [self.first()]

    @property
    def schema(self):
        return None

    @property
    def write(self):
        return FakeWriter(self._s, self._label)

    @property
    def rdd(self):
        return FakeRDD(self._s, self._label)


class FakeRDD:
    def __init__(self, s, label):
        self._s, self._label = s, label

    def map(self, *a, **kw): return self
    def flatMap(self, *a, **kw): return self
    def collect(self): return []
    def count(self): return 0


class FakeWriter:
    def __init__(self, s, label):
        self._s, self._label = s, label
        self._mode = "append"
        self._opts: dict = {}

    def mode(self, m):
        self._mode = m
        return self

    def format(self, f):
        self._s.calls.append((self._label, "write.format", (f,), {}))
        return self

    def option(self, k, v):
        self._opts[k] = v
        return self

    def options(self, **kw):
        self._opts.update(kw)
        return self

    def partitionBy(self, *a):
        return self

    def saveAsTable(self, name):
        self._s.writes.append({
            "label": self._label, "kind": "saveAsTable",
            "target": name, "mode": self._mode, "options": dict(self._opts),
        })

    def insertInto(self, name, **kw):
        self._s.writes.append({
            "label": self._label, "kind": "insertInto",
            "target": name, "mode": self._mode, "options": dict(self._opts),
        })

    def save(self, path=None):
        self._s.writes.append({
            "label": self._label, "kind": "save",
            "target": path or self._opts.get("dbtable", "?"),
            "mode": self._mode, "options": dict(self._opts),
        })

    def json(self, path=None):
        return self.save(path)


# --------------------------------------------------------------- SparkSession
SELECT_HEAD = re.compile(r"(?is)^\s*select\s+(.*?)\s+from\s", re.S)


def _select_names(query: str) -> list[str]:
    m = SELECT_HEAD.search(query)
    if not m:
        return []
    out = []
    for part in m.group(1).split(","):
        part = part.strip()
        mm = re.search(r"(?i)\bas\s+[`\"]?(\w+)[`\"]?\s*$", part)
        if mm:
            out.append(mm.group(1))
        else:
            out.append(part.split(".")[-1].strip("`\" "))
    return out


class FakeSpark:
    def __init__(self, env: str = "sit"):
        self.env = env
        self.queries: list[str] = []
        self.calls: list[tuple] = []
        self.writes: list[dict] = []
        self.views: dict[str, FakeDF] = {}
        self.exits: list[str] = []
        self.errors: list[str] = []
        self._count_queue: list[int] = []
        self._row_queue: list[Row] = []
        self._conf = {"ds_batch_id": "manual-testsession"}
        self.mapping: dict[str, Row] = {}
        self.connection: dict[str, Row] = {}
        self.export: dict[str, Row] = {}
        self.state: dict[tuple, Row] = {}
        self.columns_registry: dict[str, list[str]] = {}
        self.scalar_value = None      # 标量桩（水位）
        self.count_value = 0          # 标量桩（行数）
        self.wm_value = None          # MAX()/MIN() 的返回值；None 表示源表为空
        self.conf = FakeConf(self)
        self.catalog = FakeCatalog(self)
        self._jvm = FakeJvm()

    # --- 计数桩：按需排队，默认 0
    def next_count(self) -> int:
        return self._count_queue.pop(0) if self._count_queue else 0

    # --- 标量桩：DataFrame.first() 用
    def next_row(self, label: str = "") -> "Row":
        if self._row_queue:
            return self._row_queue.pop(0)
        # 标量：COUNT(*) 给行数，MAX/MIN 给水位
        low = label.lower()
        if "count(" in low:
            return Row(["c"], [self.count_value])
        if self.scalar_value is not None and ("max(" in low or "min(" in low):
            return Row(["v"], [self.scalar_value])
        return Row(["v"], [None])

    # --- spark.sql
    def sql(self, query: str, *a, **kw):
        self.queries.append(query)
        q = query
        names = _select_names(q)

        if "framework.t_table_mapping" in q:
            key = _grab(q, "mapping_key")
            row = self.mapping.get(key)
            return Result([self._project(row, names)] if row else [])

        if "framework.t_export_mapping" in q:
            key = _grab(q, "mapping_key")
            row = self.export.get(key)
            return Result([self._project(row, names)] if row else [])

        if "framework.t_connection" in q:
            lg = _grab(q, "logical_db")
            row = self.connection.get(lg)
            return Result([self._project(row, names)] if row else [])

        if "framework.control_t_ingestion_state" in q:
            schema = _grab(q, "lakehouse_schema")
            table = _grab(q, "table_name")
            row = self.state.get((schema, table))
            return Result([self._project(row, names)] if row else [])

        # COUNT(*) / MAX(col) / MIN(col) 之类标量
        if re.search(r"(?i)\bcount\s*\(", q):
            return Result([Row(["c"], [self.next_count()])])
        if re.search(r"(?i)\b(max|min)\s*\(", q):
            if self.wm_value is not None:
                return Result([Row(["wm"], [self.wm_value])])
            return Result([Row(["wm"], [None])])

        return Result([])

    @staticmethod
    def _project(row: Row | None, names: list[str]) -> Row:
        if row is None:
            return Row(names, [None] * len(names))
        d = row.asDict()
        return Row(names, [d.get(n) for n in names])

    # --- 读
    @property
    def read(self):
        return FakeReader(self)

    def table(self, name):
        self.calls.append(("table", name, (), {}))
        return self._df(name)

    def _df(self, label: str) -> "FakeDF":
        s = str(label)
        key = s.split(".")[-1].lower()
        cols = self.columns_registry.get(key)
        if cols:
            return FakeDF(self, label, cols)
        # JDBC 读的 label 是 SQL 片段：按后缀匹配 bronze 表名
        import re as _re
        names = _re.findall(r"[`\"]?(\w+)[`\"]?\s*(?:\bAS\b|\bWHERE\b|\bfrom\b|$)", s, _re.I)
        for nm in reversed(names):
            nm = nm.lower()
            if nm in ("select", "as", "t", "q", "from", "where"):
                continue
            for reg, rcols in self.columns_registry.items():
                if reg == nm or reg.endswith("_" + nm):
                    return FakeDF(self, label, rcols)
        return FakeDF(self, label, None)

    def createDataFrame(self, data, schema=None, *a, **kw):
        self.calls.append(("createDataFrame", str(schema)[:60], (), {}))
        return self._df(getattr(schema, "__name__", "createDataFrame"))

    @property
    def range(self):
        return lambda *a, **kw: FakeDF(self, "range")

    def stop(self):
        return None

    def conf_get(self, k, default=None):
        return self._conf.get(k, default)


def _grab(q: str, field: str) -> str:
    m = re.search(rf"(?i){field}\s*=\s*'([^']*)'", q)
    return m.group(1) if m else ""


class FakeConf:
    def __init__(self, s: FakeSpark):
        self._s = s

    def get(self, k, default=None):
        return self._s._conf.get(k, default)

    def set(self, k, v):
        self._s._conf[k] = v

    def setAll(self, pairs):
        for k, v in pairs:
            self._s._conf[k] = v


class FakeCatalog:
    def __init__(self, s: FakeSpark):
        self._s = s

    def tableNames(self, db=None):
        return []

    def databaseExists(self, db):
        return True

    def listDatabases(self):
        return []

    def dropTempView(self, name):
        self._s.views.pop(name, None)


class FakeJvm:
    """spark._jvm.java.sql.DriverManager 这类占位调用。"""

    def __getattr__(self, k):
        return FakeJvm()


class FakeReader:
    def __init__(self, s: FakeSpark):
        self._s = s
        self._fmt = ""
        self._opts: dict = {}

    def format(self, f):
        self._fmt = f
        return self

    def option(self, k, v):
        self._opts[k] = v
        return self

    def options(self, **kw):
        self._opts.update(kw)
        return self

    def schema(self, *a, **kw):
        return self

    def load(self, path=None):
        target = path or self._opts.get("dbtable") or self._opts.get("url", "")
        self._s.calls.append(("read.load", str(target)[:160], (), {}))
        return self._s._df(str(target))

    def table(self, name):
        return self._s.table(name)

    def json(self, path, **kw):
        return self.load(path)

    def csv(self, path, **kw):
        return self.load(path)