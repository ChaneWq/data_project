CREATE EXTERNAL TABLE dim_pricefix_supply_supplier_freight
(
    supplier_name STRING COMMENT '供应商名称',
    freight_free  INT COMMENT '是否免运费|0:不免费;1:免费'
) COMMENT '供应商运费免费表(优先级1)'
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');




