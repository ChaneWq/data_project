CREATE EXTERNAL TABLE ads_data_integration_goods_systemproduct_detail
(
    system_product_id             INT COMMENT '系统商品Id',
    multi_brand_system_product_id INT COMMENT '多品牌系统商品Id',
    bundle                        STRING COMMENT 'bundle',
    bundle_system_product         STRING COMMENT '商品系统原始bundle',
    category                      STRING COMMENT '品类:一级分类 > 二级分类 > 三级分类',
    category_first_name           STRING COMMENT '一级分类名称',
    category_second_name          STRING COMMENT '二级分类名称',
    category_third_name           STRING COMMENT '三级分类名称',
    stock                         INT COMMENT '库存数量',
    price                         DECIMAL(19, 5) COMMENT '成本价',
    weight                        DECIMAL(19, 5) COMMENT '重量',
    weight_unit                   STRING COMMENT '重量单位|0:LB;1:KG'
) COMMENT '系统商品bundle明细表'
    PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');


CREATE EXTERNAL TABLE ads_data_integration_goods_systemproduct_detail_tmp
(
    system_product_id             DOUBLE COMMENT '系统商品Id',
    multi_brand_system_product_id DOUBLE COMMENT '多品牌系统商品Id',
    bundle                        STRING COMMENT 'bundle',
    bundle_system_product         STRING COMMENT '商品系统原始bundle',
    category                      STRING COMMENT '品类:一级分类 > 二级分类 > 三级分类',
    category_first_name           STRING COMMENT '一级分类名称',
    category_second_name          STRING COMMENT '二级分类名称',
    category_third_name           STRING COMMENT '三级分类名称',
    stock                         DOUBLE COMMENT '库存数量',
    price                         DOUBLE COMMENT '成本价',
    weight                        DOUBLE COMMENT '重量',
    weight_unit                   DOUBLE COMMENT '重量单位|0:LB;1:KG'
) COMMENT '系统商品bundle明细表'
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');



CREATE EXTERNAL TABLE ads_data_integration_goods_vcdb_fitment_detail
(
    reference_code STRING,
    fitment_code   STRING,
    year           INT,
    make           STRING,
    model          STRING,
    trim           STRING,
    engine         STRING,
    note           STRING,
    position_name  STRING
) COMMENT '系统商品vcdb_fitment详情表'
    PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');


CREATE EXTERNAL TABLE ads_data_integration_goods_vcdb_fitment_detail_tmp
(
    reference_code STRING,
    fitment_code   STRING,
    year           double,
    make           STRING,
    model          STRING,
    trim           STRING,
    engine         STRING,
    note           STRING,
    position_name  STRING
) COMMENT '系统商品vcdb_fitment详情表'
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');


