CREATE EXTERNAL TABLE ads_ebaysale_listing_ebay_online_sale_statistics
(
    platform        STRING COMMENT '平台',
    shop_name       STRING COMMENT '店铺名称',
    sku             STRING COMMENT 'sku',
    item_id         STRING COMMENT 'item id',
    reference_code          STRING COMMENT '参考编码',
    publish_time    DATE COMMENT '刊登时间',
    sale_cnt        INT COMMENT '已售数量',
    sale_cnt_30_day INT COMMENT '30天销量',
    no_sale_day     INT COMMENT '未售天数'
) COMMENT 'ebay在线单销售统计表'
    PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');