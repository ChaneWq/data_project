# DataX-Sync-Scanner

## 项目简介

DataX-Sync-Scanner 是一个 DataX 同步脚本扫描工具，自动扫描 DataX 同步脚本（JSON 格式），提取源表、目标表、字段列表等关键信息，汇总输出为 Excel 文件，便于梳理和查阅数据同步链路。

## 目录结构

```
json同步脚本表梳理/
├── json/                          # DataX 同步脚本目录（支持递归子目录）
│   ├── ods_ck_gzqp_supply_stock_import_tmp.json
│   ├── re_run_stock/              # 子目录中的脚本也会被扫描
│   │   └── *_2_ck.json
│   └── data_warehouse/
│       └── ods/
│           └── */datax/*.json
├── parse_json.py                  # 主脚本
└── 同步脚本表梳理.xlsx            # 输出文件（运行后生成）
```

## 使用方式

```bash
# 安装依赖
pip install openpyxl

# 运行
python parse_json.py
```

运行后在当前目录生成 `同步脚本表梳理.xlsx`。

## 支持的同步方向

| 方向 | reader | writer | 说明 |
|------|--------|--------|------|
| DB → HDFS | clickhousereader / mysqlreader / oraclereader / postgresqlreader / sqlserverreader | hdfswriter | 从数据库同步到 HDFS |
| HDFS → DB | hdfsreader | clickhousewriter / mysqlwriter / oraclewriter / postgresqlwriter | 从 HDFS 同步到数据库 |

## 支持的配置模式

| 模式 | 说明 |
|------|------|
| table 模式 | `connection.table` 指定源表名，最常见 |
| querySql 模式 | `connection.querySql` 用自定义 SQL 查询，脚本会从 SQL 中提取源表名和 WHERE 条件 |

## 输出字段说明

| 列名 | 说明 |
|------|------|
| 脚本文件名 | JSON 文件名 |
| 同步方向 | 如 `clickhousereader → hdfswriter` |
| 源数据源类型 | reader 插件名 |
| 源表名 | 源端表名（table 模式直接取，querySql 模式从 SQL 解析） |
| 源JDBC连接 | 源端 JDBC URL（含变量占位符） |
| 目标存储类型 | writer 插件名 |
| 目标HDFS路径 | 目标 HDFS 路径 |
| 目标表名 | 目标端表名（从 HDFS 路径或 writer.connection 提取） |
| 字段数量 | 同步字段总数 |
| 字段列表 | 字段名:类型，逗号分隔 |
| WHERE条件 | 过滤条件（DB→HDFS 取 reader.where 或 querySql 中的 WHERE） |
| preSql | 写入前执行的 SQL（HDFS→DB 方向，如 DELETE 语句） |

## 运行时提示

- `[WARN] xxx: 源表名缺失` — 源表名提取为空，需检查该 JSON 的 reader 配置
- `[WARN] xxx: 目标表名缺失` — 目标表名提取为空，需检查该 JSON 的 writer 配置
- `[ERROR] 解析 xxx 失败: ...` — JSON 解析异常，需检查文件格式

## 依赖

- Python 3.6+
- openpyxl
