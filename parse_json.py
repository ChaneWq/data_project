import json
import os
import re
import openpyxl
from openpyxl.styles import Font, Alignment, Border, Side

JSON_DIR = os.path.join(os.path.dirname(os.path.abspath(__file__)), "json")
OUTPUT_FILE = os.path.join(os.path.dirname(os.path.abspath(__file__)), "同步脚本表梳理.xlsx")


def extract_info(filepath):
    """从单个 DataX JSON 配置文件中提取表级信息，兼容两种同步方向"""
    with open(filepath, "r", encoding="utf-8") as f:
        data = json.load(f)

    content = data["job"]["content"][0]
    reader_name = content["reader"]["name"]
    writer_name = content["writer"]["name"]
    reader = content["reader"]["parameter"]
    writer = content["writer"]["parameter"]

    # 识别同步方向
    sync_direction = f"{reader_name} → {writer_name}"

    # 根据同步方向分别提取源表/目标表信息
    if reader_name in ("clickhousereader", "mysqlreader", "oraclereader", "postgresqlreader", "sqlserverreader"):
        # DB → HDFS：源表在 reader.connection，目标在 writer.path
        conn = reader["connection"][0]
        if "table" in conn:
            source_table = conn["table"][0]
            where_clause = reader.get("where", "")
        else:
            # querySql 模式：从 SQL 中提取源表名
            query_sql = conn.get("querySql", [""])[0]
            from_match = re.search(r'\bFROM\s+(\w+)', query_sql, re.IGNORECASE)
            source_table = from_match.group(1) if from_match else "(querySql)"
            # 从 SQL 中提取 WHERE 子句
            where_match = re.search(r'\bWHERE\s+(.+?)(?:\bORDER\b|\bGROUP\b|\bLIMIT\b|$)', query_sql, re.IGNORECASE)
            where_clause = where_match.group(1).strip() if where_match else ""
        jdbc_url = conn.get("jdbcUrl", [""])[0]
        hdfs_path = writer.get("path", "")
        target_table = os.path.basename(hdfs_path) if hdfs_path else ""
        pre_sql = ""
    elif writer_name in ("clickhousewriter", "mysqlwriter", "oraclewriter", "postgresqlwriter"):
        # HDFS → DB：源从 reader.path，目标表在 writer.connection
        hdfs_path = reader.get("path", "")
        source_table = os.path.basename(hdfs_path) if hdfs_path else ""
        jdbc_url = writer["connection"][0].get("jdbcUrl", "")
        target_table = writer["connection"][0]["table"][0]
        where_clause = reader.get("where", "")
        pre_sql = "; ".join(writer.get("preSql", []))
    else:
        # 通用兜底
        source_table = ""
        jdbc_url = ""
        hdfs_path = writer.get("path", reader.get("path", ""))
        target_table = os.path.basename(hdfs_path) if hdfs_path else ""
        where_clause = reader.get("where", "")
        pre_sql = ""

    # 字段列表：统一为 name:type 格式
    reader_columns = reader.get("column", [])
    writer_columns = writer.get("column", [])

    if writer_name in ("clickhousewriter", "mysqlwriter", "oraclewriter", "postgresqlwriter"):
        # HDFS → DB：writer.column 是字段名列表，reader.column 是 {index, type}
        # 按 index 位置配对还原 name:type
        if writer_columns and isinstance(writer_columns[0], str):
            # reader 按 index 排序
            indexed_types = {}
            for c in reader_columns:
                idx = int(c.get("index", 0))
                indexed_types[idx] = c.get("type", "string")
            field_list = ", ".join(
                f"{name}:{indexed_types.get(i, 'string')}"
                for i, name in enumerate(writer_columns)
            )
            field_count = len(writer_columns)
        elif writer_columns and isinstance(writer_columns[0], dict):
            field_list = ", ".join(f"{c['name']}:{c['type']}" for c in writer_columns)
            field_count = len(writer_columns)
        else:
            field_list = ""
            field_count = 0
    else:
        # DB → HDFS：writer.column 是 {name, type}
        if writer_columns and isinstance(writer_columns[0], dict):
            field_list = ", ".join(f"{c['name']}:{c['type']}" for c in writer_columns)
            field_count = len(writer_columns)
        else:
            field_list = ", ".join(writer_columns)
            field_count = len(writer_columns)

    return {
        "脚本文件名": os.path.basename(filepath),
        "同步方向": sync_direction,
        "源数据源类型": reader_name,
        "源表名": source_table,
        "源JDBC连接": jdbc_url,
        "目标存储类型": writer_name,
        "目标HDFS路径": hdfs_path,
        "目标表名": target_table,
        "字段数量": field_count,
        "字段列表": field_list,
        "WHERE条件": where_clause,
        "preSql": pre_sql,
    }


def main():
    rows = []
    for dirpath, _dirnames, filenames in os.walk(JSON_DIR):
        for filename in sorted(filenames):
            if filename.endswith(".json"):
                filepath = os.path.join(dirpath, filename)
                try:
                    info = extract_info(filepath)
                    if not info.get("源表名"):
                        print(f"[WARN] {filename}: 源表名缺失")
                    if not info.get("目标表名"):
                        print(f"[WARN] {filename}: 目标表名缺失")
                    rows.append(info)
                except Exception as e:
                    print(f"[ERROR] 解析 {filename} 失败: {e}")

    # 写入 Excel
    wb = openpyxl.Workbook()
    ws = wb.active
    ws.title = "同步脚本表梳理"

    headers = [
        "脚本文件名", "同步方向", "源数据源类型", "源表名", "源JDBC连接",
        "目标存储类型", "目标HDFS路径", "目标表名",
        "字段数量", "字段列表", "WHERE条件", "preSql",
    ]

    # 表头样式
    header_font = Font(bold=True, size=11)
    header_alignment = Alignment(horizontal="center", vertical="center", wrap_text=True)
    thin_border = Border(
        left=Side(style="thin"),
        right=Side(style="thin"),
        top=Side(style="thin"),
        bottom=Side(style="thin"),
    )

    # 写表头
    for col_idx, header in enumerate(headers, 1):
        cell = ws.cell(row=1, column=col_idx, value=header)
        cell.font = header_font
        cell.alignment = header_alignment
        cell.border = thin_border

    # 写数据
    cell_alignment = Alignment(vertical="center", wrap_text=True)
    for row_idx, row_data in enumerate(rows, 2):
        for col_idx, header in enumerate(headers, 1):
            cell = ws.cell(row=row_idx, column=col_idx, value=row_data.get(header, ""))
            cell.alignment = cell_alignment
            cell.border = thin_border

    # 列宽
    col_widths = {
        "A": 55, "B": 30, "C": 18, "D": 25, "E": 55,
        "F": 15, "G": 50, "H": 45,
        "I": 10, "J": 80, "K": 35, "L": 50,
    }
    for col_letter, width in col_widths.items():
        ws.column_dimensions[col_letter].width = width

    # 冻结首行
    ws.freeze_panes = "A2"

    wb.save(OUTPUT_FILE)
    print(f"已生成: {OUTPUT_FILE}")
    print(f"共处理 {len(rows)} 个同步脚本")


if __name__ == "__main__":
    main()
