"""给作业注入假 pyspark 包（只够跑通控制流，不执行真计算）。

作业里有 `from pyspark.sql import functions as F` / `from pyspark.sql.types import ...`，
没有集群时这些模块不存在。这里注册占位实现。
"""
from __future__ import annotations

import sys
import types


class _Expr:
    """F.col(...) 这类表达式：可继续调用、可比较、可参与运算。"""

    def __init__(self, text: str = ""):
        self._text = text

    def __getattr__(self, k):
        if k.startswith("_"):
            raise AttributeError(k)
        return lambda *a, **kw: _Expr(f"{self._text}.{k}")

    def __call__(self, *a, **kw):
        args = ", ".join(str(x) for x in a)
        return _Expr(f"{self._text}({args})")

    # 比较/算术：作业里常写 F.col("a") == 'x'
    def __eq__(self, o): return _Expr("eq")
    def __ne__(self, o): return _Expr("ne")
    def __lt__(self, o): return _Expr("lt")
    def __le__(self, o): return _Expr("le")
    def __gt__(self, o): return _Expr("gt")
    def __ge__(self, o): return _Expr("ge")
    def __and__(self, o): return _Expr("and")
    def __or__(self, o): return _Expr("or")
    def __invert__(self): return _Expr("not")
    def __add__(self, o): return _Expr("add")
    def __sub__(self, o): return _Expr("sub")
    def __mul__(self, o): return _Expr("mul")
    def __truediv__(self, o): return _Expr("div")

    def __repr__(self):
        return self._text or "Expr"


def _any(*a, **kw):
    return _Expr("expr")


class _Functions(types.ModuleType):
    def __getattr__(self, k):
        if k.startswith("_"):
            raise AttributeError(k)
        return _any


class _Type:
    def __init__(self, *a, **kw):
        self.args = a

    @classmethod
    def fromDDL(cls, *a, **kw):
        return cls()

    @classmethod
    def fromJson(cls, *a, **kw):
        return cls()

    def __repr__(self):
        return "Type"


class _Types(types.ModuleType):
    def __getattr__(self, k):
        if k.startswith("_"):
            raise AttributeError(k)
        return _Type


class _Module(types.ModuleType):
    """任意未知子模块都返回占位类型。"""

    def __getattr__(self, k):
        if k.startswith("_"):
            raise AttributeError(k)
        return _Type


def install() -> None:
    """把假 pyspark 注册到 sys.modules（幂等）。"""
    if getattr(sys, "_pyspark_stub_ready", False):
        return

    pyspark = types.ModuleType("pyspark")
    sql = types.ModuleType("pyspark.sql")
    sql.functions = _Functions("pyspark.sql.functions")
    sql.types = _Types("pyspark.sql.types")
    sql.SparkSession = _Type
    sql.DataFrame = _Type
    sql.Row = _Type
    sql.Window = _Type

    for name, mod in {
        "pyspark": pyspark,
        "pyspark.sql": sql,
        "pyspark.sql.functions": sql.functions,
        "pyspark.sql.types": sql.types,
        "pyspark.sql.window": _Module("pyspark.sql.window"),
        "pyspark.sql.utils": _Module("pyspark.sql.utils"),
        "pyspark.storagelevel": _Module("pyspark.storagelevel"),
    }.items():
        sys.modules[name] = mod

    pyspark.sql = sql
    sys._pyspark_stub_ready = True