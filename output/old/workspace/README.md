# workspace/ —— 与 Fabric workspace 一一对应的视图

```
EDH-NG-SIT-BT/                ← workspace 名
└─ PAMS_REPORT_SIT/                ← 工程文件夹
   ├─ 00-bootstrap/        一次性初始化
   ├─ 10-bronze/           入湖
   ├─ 20-silver/           中间层
   ├─ 30-gold/             报表层
   ├─ 40-export/           出湖
   └─ 90-orchestration/    Data Pipeline + Schedule trigger
```

- 只放 **Fabric item**（Notebook / DataPipeline）。DDL、contracts、_parse、tools 不是 item，留在工程目录。
- 每个 notebook 的 `metadata.dependencies.lakehouse.default_lakehouse_name` 已填为 `PAMS_LH_SIT`。
- `_manifest.csv` 是导入清单：层、item 名、类型、相对路径、湖名。

生成参数可用环境变量覆盖：`MSF_ENV` / `MSF_WORKSPACE` / `MSF_FOLDER` / `MSF_LAKEHOUSE`。

重新生成：

```powershell
python ../../toolkit/tools/build_workspace_layout.py .
```
