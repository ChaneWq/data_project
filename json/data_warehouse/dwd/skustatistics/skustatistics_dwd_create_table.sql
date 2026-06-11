CREATE EXTERNAL TABLE dwd_skustatistics_listing_sku_info_ebay
(
    sku                 STRING COMMENT 'sku',
    shop_name           STRING COMMENT '店铺名称',
    online_status       STRING COMMENT '在线状态;1:在线;0:不在线',
    listing_status      SMALLINT COMMENT '刊登单状态|0:暂存,1:预约刊登,2:在线单,3:停单',
    listing_sync_status SMALLINT COMMENT '同步状态|0:待同步,1:已同步,2:同步失败',
    sale_order_cnt      INT COMMENT '历史售动数量(销售单数量)',
    publish_time        TIMESTAMP COMMENT '上架时间[北京时间]'

) COMMENT 'sku信息表-ebay'
    PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');


CREATE EXTERNAL TABLE dwd_skustatistics_listing_sku_info_amazon
(
    sku            STRING COMMENT 'sku',
    shop_name      STRING COMMENT '店铺名称',
    online_status  STRING COMMENT '在线状态;1:在线;0:待刊登',
    buy_box        SMALLINT COMMENT '有无BuyBox;1:有;0:没有',
    sale_order_cnt INT COMMENT '历史售动数量(销售单数量)',
    publish_time   TIMESTAMP COMMENT '上架时间[北京时间]'

) COMMENT 'sku信息表-Amazon'
    PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');


CREATE EXTERNAL TABLE dwd_skustatistics_listing_sku_info_ebay_smart
(
    sku              STRING COMMENT 'sku',
    shop_name        STRING COMMENT '店铺名称',
    published_status SMALLINT COMMENT '刊登状态:0待刊登 1已刊登 2下架',
    quantity         INT COMMENT '线上数量',
    published_time   TIMESTAMP COMMENT '刊登时间',
    sale_order_cnt   INT COMMENT '销售单数量'
) COMMENT 'sku信息表-eBay自动刊登'
    PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');
