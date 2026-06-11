#!/bin/bash

# 获取今天的日期和时间，格式化为 YYYYMMDD_HHMMSS，确保 LABEL 的唯一性
# doris 数据库名称
table_name="ads_amazon_autopublish_choose_statistics"
timestamp=$(date +%Y%m%d_%H%M%S)
# 获取今天的日期和时间，格式化为 YYYYMMDD_HHMMSS，确保 LABEL 的唯一性
label="$table_name$timestamp"
# 获取昨天的日期
# date_sub_1=$(date -d "1 day ago" +%Y-%m-%d)
# 获取今天日期,格式化为 YYYY-MM-DD
date_today=$(date +%Y-%m-%d)
# 定义数据库连接信息
host="%doris_gzqp_bigdata_host%"
port="%doris_gzqp_bigdata_port%"
user="%doris_gzqp_bigdata_username%"
password="%doris_gzqp_bigdata_password%"
database="%doris_gzqp_bigdata_dbname%"

# 构造SQL命令
doris_sql="
delete from $table_name where dt = date_sub(current_date(),1);
delete from $table_name where dt = current_date();

LOAD LABEL $label
(
    DATA INFILE('hdfs://%hdfs_host%/warehouse/tablespace/external/hive/bigdata_prod.db/ads_amazon_autopublish_choose_statistics_tmp/*')
    INTO TABLE $table_name
    COLUMNS TERMINATED BY '\u0001'
    FORMAT AS 'ORC'
    (shop_name,bundle,categorythirdname,brand,source,isvalid,price_real,ebay_shop_cnt,ebay_listing_cnt,ebay_smart_shop_cnt,ebay_smart_listing_cnt,stock_real,amazon_shop_cnt,amazon_listing_cnt,sale_order_cnt,return_order_cnt,exist_amazon_image,max_sale_date,max_return_date,fitment_code_cnt,prohibited_categories,min_sale_quantity,before_1970
)SET (dt='$date_today')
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