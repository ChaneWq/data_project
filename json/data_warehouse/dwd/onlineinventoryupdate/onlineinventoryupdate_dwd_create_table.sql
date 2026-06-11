CREATE EXTERNAL TABLE dwd_onlineinventoryupdate_bundle_parts_detail
(
    parts         STRING COMMENT 'bundle拆开后的零件',
    lc_part_no    STRING COMMENT 'LC+PartNo',
    part_no       STRING COMMENT 'PartNo',
    supplier_code STRING COMMENT '零件的供应商编码',
    supplier_name STRING COMMENT '零件的供应商名称',
    inventory     DECIMAL(19, 5) COMMENT '库存(剩余库存)',
    price         DECIMAL(19, 5) COMMENT '价格'
) COMMENT 'bundle零件明细表-库存更新'
    PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');


CREATE EXTERNAL TABLE dwd_onlineinventoryupdate_all_bundle
(
    bundle          STRING COMMENT '排序后的bundle',
    bundle_original STRING COMMENT '原始的bundle',
    brand           STRING COMMENT 'brand多个brand用|隔开',
    part_type       STRING COMMENT 'part_type(三级类目),多个part_type取排序后的第一个'

) COMMENT '所有的bundle(商品系统+线上编码)'
    PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');

CREATE EXTERNAL TABLE dwd_onlineinventoryupdate_sku_bundle
(
    sku             STRING COMMENT 'sku',
    bundle          STRING COMMENT '排序后的bundle',
    bundle_original STRING COMMENT '原始的bundle',
    brand           STRING COMMENT 'brand多个brand用|隔开',
    part_type       STRING COMMENT 'part_type(三级类目),多个part_type取排序后的第一个'


) COMMENT '所有的sku-bundle对照'
    PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');