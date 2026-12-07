# runner —— 无集群验证作业

验证**单个作业**，不验证编排。

```
runner/
├─ run_job.py      跑一个 Python 作业（假 Spark 会话）
├─ run_all.py      跑一个工程的全部作业
├─ sqlcheck.py     用 sqlglot 解析全部 SQL（语法 + UNION 列数 + 残留函数）
├─ sqlcompare.py   基线 vs 生成物的 AST 语义比对
├─ fake_spark.py   假 SparkSession
├─ pystub.py       假 pyspark 包
├─ seeds.py        工程 seed 灌成可查字典
├─ ddlcols.py      从 DDL 取列清单
└─ README.md
```

## 三种验证

### 1. Python 作业：真跑

```powershell
$PY runner/run_all.py old --watermark 2026-01-01
```

假 Spark 会话按「查哪张框架表 + 哪个 key」返回工程里**真实的 seed 值**，
映射解析、策略分发、水位运算、写库分支都被真正执行。

```
old  bronze 38 / export 16 / silver 1 PASS，FAIL 0
new  bronze 50 / export 16 / silver 1 PASS，FAIL 0
```

### 2. SQL 语法：真解析

```powershell
$PY runner/sqlcheck.py old
$PY runner/sqlcheck.py new
```

以 `databricks` 方言（Spark + Delta）逐条解析，抓语法错、UNION 两侧列数不等、
残留 MaxCompute 函数（`to_char` / `dateadd` / `wm_concat`）、`select *`。

```
old  106 条语句，失败 0
new  167 条语句，失败 0
```

### 3. SQL 语义一致性：AST 比对

```powershell
$PY runner/sqlcompare.py old
$PY runner/sqlcompare.py new
```

按「作业文件 + 语句序号」把基线 SQL 和生成物配对，比对 AST 特征：

| 检查 | 含义 |
|---|---|
| `MISSING_COL` | 基线引用了、生成物没有的列（最严重） |
| `COL_COUNT_DROP` | 同一列引用次数变少（丢了一处引用） |
| `FUNC_MISS` | 基线的函数在生成物里消失（白名单外的） |
| `JOIN_MISS` | JOIN 数变少 |
| `UNION_DIFF` | UNION 分支数变了 |
| `NOTE_STMT_COUNT` | 语句条数不同（须有合理解释） |

比对的是**列引用计数**而不是文本——因为 `decode`→`CASE`、`||`→`concat`、
`ds` 剥离都会让文本大变，但语义没变。列引用才是真正的语义内容。

## 这个方法能证明什么

**能证明**：

- 没有整列丢失（`MISSING_COL`）
- 没有某处引用被悄悄删掉（`COL_COUNT_DROP` 计数比对）
- 没有丢 JOIN、没有改 UNION 结构
- 没有丢聚合 / 关键函数

**不能证明**：

- 完整的 SQL 等价性（一般不可判定）
- 谓词内部的细微改动（如 `>` 变 `>=`），只要列引用没变就发现不了
- 数据类型隐式转换是否与原先一致
- 结果集是否真的相同

所以它是**兜底网**，不是证明。真正的等价只能靠跑数比对。

## 靠这个工具抓到的真 bug

| 问题 | 表现 |
|---|---|
| **gold 列整体右移一位** | `transaction_date AS id, transaction_month AS transaction_date` —— `COL_COUNT_DROP` 先报出来，检查后发现定位规则把契约首列 `id` 直接套给了源第 1 项 |
| `trunc(number, 1)` | Spark 的 `trunc` 只接 `(date, fmt)`；MaxCompute 是数值截断。sqlcheck 报 `Required keyword 'unit' missing for DateTrunc` |
| `select *` 落在 UNION 分支 | 列数不可静态判定，顺带暴露 `select *` 违反 R-3.5 |

列错位这条尤其说明问题：**列名检查（check_gold_columns）抓不到**，因为它只验列名存在、
不验位置；只有 AST 比对才会发现「同一个列名出现了两次、另一个消失了」。

## 反向验证

确认不是橡皮图章（`probe_cmp_sanity.py`）：把某个列引用替换成常量后，工具报
`MISSING_COL: ['a.order_no']`。

## 依赖

`sqlglot` 30.38.0。本机 pip 直连 PyPI 不通，走清华镜像下 wheel 再本地装：

```powershell
$PY -m pip install .\sqlglot-30.38.0-py3-none-any.whl --no-index
```