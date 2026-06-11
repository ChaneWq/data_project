CREATE EXTERNAL TABLE ads_onlineinventoryupdate_listing_sku_bundle
(
    dt                STRING,
    item_id           STRING COMMENT 'itemId',
    platform          STRING,
    shop_name         STRING,
    shop_sku          STRING,
    source_shop       STRING,
    source_sku        STRING,
    parent_sku        STRING,
    supply_attr       STRING,
    bundle_components STRING,
    bundle_new        STRING,
    product_line      STRING,
    brand             STRING,
    part_type         STRING,
    published_source  STRING,
    data_source       STRING,
    published_status  STRING,
    removal_reason    STRING,
    collating_batch   STRING,
    registrant        STRING,
    remark            STRING,
    weight            STRING,
    bundle_new_s      STRING,
    brands            STRING,
    part_type_s       STRING,
    create_time       STRING,
    shop_id           BIGINT COMMENT '店铺id',
    platform_code     STRING COMMENT '平台编号'

) COMMENT 'sku_bundle-同步到ck'
    PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES ('orc.compress' = 'SNAPPY');

CREATE EXTERNAL TABLE ads_onlineinventoryupdate_listing_sku_bundle_tmp
(
    dt                STRING,
    item_id           STRING COMMENT 'itemId',
    platform          STRING,
    shop_name         STRING,
    shop_sku          STRING,
    source_shop       STRING,
    source_sku        STRING,
    parent_sku        STRING,
    supply_attr       STRING,
    bundle_components STRING,
    bundle_new        STRING,
    product_line      STRING,
    brand             STRING,
    part_type         STRING,
    published_source  STRING,
    data_source       STRING,
    published_status  STRING,
    removal_reason    STRING,
    collating_batch   STRING,
    registrant        STRING,
    remark            STRING,
    weight            STRING,
    bundle_new_s      STRING,
    brands            STRING,
    part_type_s       STRING,
    create_time       STRING,
    shop_id           BIGINT COMMENT '店铺id',
    platform_code     STRING COMMENT '平台编号'

) COMMENT 'sku_bundle-同步到ck'
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES ('orc.compress' = 'SNAPPY');



CREATE EXTERNAL TABLE ads_onlineinventoryupdate_listing_listing_inventory_result_all
(
    dt                STRING COMMENT 'dt',
    platform          STRING COMMENT '平台名称',
    platform_code     STRING COMMENT '平台编码',
    shop_name         STRING COMMENT '店铺名称',
    shop_sku          STRING COMMENT 'sku',
    item_id           STRING COMMENT 'itemId',
    sale_price        DECIMAL(10, 2) COMMENT '销售价格',
    online_inventory  INT COMMENT '线上库存',
    bundle_components STRING,
    bundle_new        STRING,
    data_source       STRING COMMENT '数据来源',
    brand             STRING COMMENT 'brand',
    product_line      STRING,
    published_source  STRING COMMENT '刊登来源',
    supply_name       STRING COMMENT '供应商',
    cost_price        DECIMAL(10, 2) COMMENT '销售价格',
    stock             INT COMMENT '真实库存',
    price_change      DECIMAL(10, 2) COMMENT '价格异动',
    stock_change      DECIMAL(10, 2) COMMENT '库存异动',
    weight            STRING,
    sold_quantity     INT COMMENT '已售数量',
    published_status  STRING COMMENT '刊登状态',
    bundle_new_s      STRING,
    brands            STRING,
    part_type_s       STRING,
    listing_time      TIMESTAMP,
    create_time       TIMESTAMP,
    real_stock        INT COMMENT '真实库存',
    part_type         STRING COMMENT 'part_type',
    shop_id           BIGINT COMMENT '店铺id',
    supplier          STRING COMMENT '供应商名称'

) COMMENT 'sku_bundle-同步到ck'
    PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES ('orc.compress' = 'SNAPPY');


CREATE EXTERNAL TABLE ads_onlineinventoryupdate_listing_listing_inventory_result_all_tmp
(
    dt                STRING COMMENT 'dt',
    platform          STRING COMMENT '平台名称',
    platform_code     STRING COMMENT '平台编码',
    shop_name         STRING COMMENT '店铺名称',
    shop_sku          STRING COMMENT 'sku',
    item_id           STRING COMMENT 'itemId',
    sale_price        DOUBLE COMMENT '销售价格',
    online_inventory  DOUBLE COMMENT '线上库存',
    bundle_components STRING,
    bundle_new        STRING,
    data_source       STRING COMMENT '数据来源',
    brand             STRING COMMENT 'brand',
    product_line      STRING,
    published_source  STRING COMMENT '刊登来源',
    supply_name       STRING COMMENT '供应商',
    cost_price        DOUBLE COMMENT '销售价格',
    stock             DOUBLE COMMENT '真实库存',
    price_change      DOUBLE COMMENT '价格异动',
    stock_change      DOUBLE COMMENT '库存异动',
    weight            STRING,
    sold_quantity     DOUBLE COMMENT '已售数量',
    published_status  STRING COMMENT '刊登状态',
    bundle_new_s      STRING,
    brands            STRING,
    part_type_s       STRING,
    listing_time      STRING,
    create_time       STRING,
    real_stock        DOUBLE COMMENT '真实库存',
    part_type         STRING COMMENT 'part_type',
    shop_id           DOUBLE COMMENT '店铺id',
    supplier          STRING COMMENT '供应商名称'

) COMMENT 'sku_bundle-同步到ck'
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES ('orc.compress' = 'SNAPPY');


CREATE EXTERNAL TABLE ads_onlineinventoryupdate_goods_bundle_stock
(
    bundle          STRING COMMENT '排序后的bundle',
    bundle_original STRING COMMENT '原始的bundle',
    stock           INT COMMENT '实际库存',
    cost            DECIMAL(19, 5) COMMENT '成本',
    weight          DECIMAL(19, 5) COMMENT '重量',
    weight_unit     STRING COMMENT '重量单位'
) COMMENT 'bundle库存表'
    PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES ('orc.compress' = 'SNAPPY');



CREATE EXTERNAL TABLE ads_onlineinventoryupdate_listing_sku_bundle_init
(
    dt                STRING,
    item_id           STRING COMMENT 'itemId',
    platform          STRING,
    shop_name         STRING,
    shop_sku          STRING,
    source_shop       STRING,
    source_sku        STRING,
    parent_sku        STRING,
    supply_attr       STRING,
    bundle_components STRING,
    bundle_new        STRING,
    product_line      STRING,
    brand             STRING,
    part_type         STRING,
    published_source  STRING,
    data_source       STRING,
    published_status  STRING,
    removal_reason    STRING,
    collating_batch   STRING,
    registrant        STRING,
    remark            STRING,
    weight            STRING,
    bundle_new_s      STRING,
    brands            STRING,
    part_type_s       STRING,
    create_time       STRING,
    shop_id           BIGINT COMMENT '店铺id',
    platform_code     STRING COMMENT '平台编号'

) COMMENT 'sku_bundle初始化数据,用于补充sku_bundle-不会修改,只跑一次'
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES ('orc.compress' = 'SNAPPY');


CREATE EXTERNAL TABLE ads_onlineinventoryupdate_goods_bundle_stock_tmp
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
    weight_unit                   DOUBLE COMMENT '重量单位|0:LB;1:KG',
    dt                            STRING COMMENT '数据日期'
) COMMENT '系统商品bundle明细表'
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');
