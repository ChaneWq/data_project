CREATE EXTERNAL TABLE ads_inventoryupdate_sku_stock_update
(
    platform_code       STRING COMMENT 't_platform_shop 平台编号',
    shop_code           STRING COMMENT 't_platform_shop 店铺编号',
    sku                 STRING COMMENT 'sku',
    reference_code      STRING COMMENT '参考编码',
    real_stock          INT COMMENT '真实库存',
    original_stock      INT COMMENT '更新前的在线库存库存',
    online_stock_update INT COMMENT '在线库存需要更新为这个值,不用更新的sku该字段为-1',
    stock_update_reason INT COMMENT '库存更新原因|0:真实库存>=店铺最大库存;1:真实库存<店铺最大库存;-1:无需更新库存'
) COMMENT 'sku库存更新表'
    PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES ('orc.compress' = 'SNAPPY');


CREATE EXTERNAL TABLE ads_inventoryupdate_sku_stock_update_tmp
(
    platform_code       STRING COMMENT 't_platform_shop 平台编号',
    shop_code           STRING COMMENT 't_platform_shop 店铺编号',
    sku                 STRING COMMENT 'sku',
    reference_code      STRING COMMENT '参考编码',
    real_stock          DOUBLE COMMENT '真实库存',
    original_stock      DOUBLE COMMENT '更新前的在线库存库存',
    online_stock_update DOUBLE COMMENT '在线库存需要更新为这个值,不用更新的sku该字段为-1',
    stock_update_reason DOUBLE COMMENT '库存更新原因|0:真实库存>=店铺最大库存;1:真实库存<店铺最大库存;-1:无需更新库存'
) COMMENT 'sku库存更新表'
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES ('orc.compress' = 'SNAPPY');



CREATE EXTERNAL TABLE ads_inventoryupdate_sku_stock_update_bi
(
    platform_name       STRING COMMENT '平台名称',
    shop_name           STRING COMMENT '店铺名',
    sku                 STRING COMMENT 'sku',
    reference_code      STRING COMMENT '参考编码',
    real_stock          DOUBLE COMMENT '真实库存',
    original_stock      DOUBLE COMMENT '更新前的在线库存库存',
    online_stock_update DOUBLE COMMENT '在线库存需要更新为这个值,不用更新的sku该字段为-1',
    stock_update_reason DOUBLE COMMENT '库存更新原因|0:真实库存>=店铺最大库存;1:真实库存<店铺最大库存;-1:无需更新库存'
) COMMENT 'sku库存更新表'
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES ('orc.compress' = 'SNAPPY');




