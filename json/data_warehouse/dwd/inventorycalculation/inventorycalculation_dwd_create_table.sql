CREATE EXTERNAL TABLE dwd_inventorycalculation_bundle_parts_detail
(
    parts         STRING COMMENT 'bundle拆开后的零件',
    lc_part_no    STRING COMMENT 'LC+PartNo',
    part_no       STRING COMMENT 'PartNo',
    supplier_code STRING COMMENT '零件的供应商编码',
    supplier_name STRING COMMENT '零件的供应商名称',
    inventory     DECIMAL(19, 5) COMMENT '库存(剩余库存)',
    price         DECIMAL(19, 5) COMMENT '价格'
) COMMENT 'bundle零件明细表'
    PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');