#!/bin/bash

# 获取今天的日期和时间，格式化为 YYYYMMDD_HHMMSS，确保 LABEL 的唯一性
# doris 数据库名称
table_name="ads_data_integration_goods_systemproduct_detail"
timestamp=$(date +%Y%m%d_%H%M%S)
echo $timestamp
# 获取今天的日期和时间，格式化为 YYYYMMDD_HHMMSS，确保 LABEL 的唯一性
label="${table_name}_${timestamp}"
echo $label
# 获取昨天的日期
date_sub_1=$(date -d "1 day ago" +%Y-%m-%d)
# 定义数据库连接信息
host="%doris_gzqp_bigdata_host%"
port="%doris_gzqp_bigdata_port%"
user="%doris_gzqp_bigdata_username%"
password="%doris_gzqp_bigdata_password%"
database="%doris_gzqp_bigdata_dbname%"
echo $database
# 构造SQL命令
doris_sql="
delete from ${table_name} where dt = date_sub(current_date(),1);
LOAD LABEL $label
(
    DATA INFILE('hdfs://%hdfs_host%/warehouse/tablespace/external/hive/bigdata_prod.db/${table_name}_tmp/*')
    INTO TABLE ${table_name}
    COLUMNS TERMINATED BY '\u0001'
    FORMAT AS 'ORC'
    (system_product_id,multi_brand_system_product_id,bundle,bundle_system_product,category,category_first_name,category_second_name,category_third_name,stock,price,weight,weight_unit
)SET (dt='${date_sub_1}')
)
WITH HDFS
(
    'fs.defaultFS' = 'hdfs://%hdfs_host%',
    'hadoop.username' = 'root'
)
PROPERTIES
(
    'timeout' = '3600'
);
"

# 使用mysql命令行工具执行SQL命令
mysql -h $host -P $port -u $user -p$password $database -e "$doris_sql"