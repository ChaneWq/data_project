CREATE EXTERNAL TABLE dws_onlineinventoryupdate_bundle_parts_result
(
    parts         STRING COMMENT 'bundle拆开后的零件',
    supplier_code STRING COMMENT '零件的供应商编码',
    supplier_name STRING COMMENT '零件的供应商名称',
    inventory     DECIMAL(19, 5) COMMENT '库存(剩余库存)',
    price         DECIMAL(19, 5) COMMENT '价格',
    weight        DECIMAL(19, 5) COMMENT '重量',
    wey           STRING COMMENT '重量单位'
) COMMENT 'bundle零件明库存结果表-库存更新'
    PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');