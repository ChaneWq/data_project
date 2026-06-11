CREATE EXTERNAL TABLE dwd_ebaysale_order_ebay_sale_detail
(
    order_date STRING COMMENT '订单日期',
    sku        STRING COMMENT 'sku',
    qty        INT COMMENT '已售数量'
) COMMENT 'ebay销售明细表'
    PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');

CREATE EXTERNAL TABLE dwd_ebaysale_listing_ebay_online_detail
(
    sku          STRING COMMENT 'sku',
    bundle       STRING COMMENT 'bundle',
    shop_name    STRING COMMENT '店铺名',
    item_id      STRING COMMENT 'itemid',
    publish_time DATE COMMENT '刊登时间'
) COMMENT 'ebay在线明细表'
    PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');