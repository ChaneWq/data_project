CREATE EXTERNAL TABLE dwd_inventoryupdate_listing_stock_detail
(
    platform_code  STRING COMMENT 't_platform_shop 平台编号',
    platform_name  STRING COMMENT 't_platform_shop 平台名称',
    shop_code      STRING COMMENT 't_platform_shop 店铺编号',
    shop_name      STRING COMMENT 't_platform_shop 店铺名称',
    sku            STRING COMMENT 'sku',
    bundle         STRING COMMENT '参考编码',
    inventory_cal_status INT COMMENT '库存计算状态|1:需要计算库存;0:无需计算库存',
    online_stock   INT COMMENT '在线库存',
    real_stock     INT COMMENT '真实库存',
    shop_max_stock INT COMMENT '店铺最大库存'
) COMMENT 'listing库存明细表'
    PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');
