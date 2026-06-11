CREATE EXTERNAL TABLE ads_inventorycalculation_goods_bundle_stock_detail_tmp
(
    system_product_id             INT COMMENT '系统商品Id',
    multi_brand_system_product_id INT COMMENT '多品牌系统商品Id',
    bundle                        STRING COMMENT 'bundle',
    bundle_system_product         STRING COMMENT '商品系统原始bundle',
    category_third_name           STRING COMMENT '三级分类名称',
    stock                         INT COMMENT '库存数量',
    price                         DECIMAL(19, 5) COMMENT '成本价',
    weight                        DECIMAL(19, 5) COMMENT '重量',
    weight_unit                   STRING COMMENT '重量单位|0:LB;1:KG'
) COMMENT 'bundle库存明细表-库存更新'
    PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');


CREATE EXTERNAL TABLE ads_inventorycalculation_goods_bundle_stock_detail_tmp
(
    system_product_id             DOUBLE COMMENT '系统商品Id',
    multi_brand_system_product_id DOUBLE COMMENT '多品牌系统商品Id',
    bundle                        STRING COMMENT 'bundle',
    bundle_system_product         STRING COMMENT '商品系统原始bundle',
    category_third_name           STRING COMMENT '三级分类名称',
    stock                         DOUBLE COMMENT '库存数量',
    price                         DOUBLE COMMENT '成本价',
    weight                        DOUBLE COMMENT '重量',
    weight_unit                   double COMMENT '重量单位|0:LB;1:KG'
) COMMENT 'bundle库存明细表-库存更新'
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');