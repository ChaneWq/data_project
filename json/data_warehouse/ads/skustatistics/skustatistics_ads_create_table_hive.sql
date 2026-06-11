CREATE EXTERNAL TABLE ads_skustatistics_listing_sku_statistics_detail
(
    platform                STRING COMMENT '平台',
    shop_name               STRING COMMENT '店铺名称',
    wait_for_publish_cnt    INT COMMENT '待刊登数量',
    publish_cnt             INT COMMENT '在线数量',
    can_not_sale_cnt        INT COMMENT '不可售数量',
    sale_cnt                INT COMMENT '历史销售单数量',
    new_publish_cnt_day     INT COMMENT '当日刊登数量',
    new_publish_cnt_week    INT COMMENT '当日所在的周累计刊登数量',
    new_publish_cnt_month   INT COMMENT '当日所在的月累计刊登数量',
    new_publish_cnt_quarter INT COMMENT '当日所在的季度累计刊登数量'

) COMMENT 'sku统计明细表'
    PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES ('orc.compress' = 'SNAPPY');



CREATE EXTERNAL TABLE ads_skustatistics_listing_sku_statistics_detail_tmp
(
    platform                STRING COMMENT '平台',
    shop_name               STRING COMMENT '店铺名称',
    wait_for_publish_cnt    DOUBLE COMMENT '待刊登数量',
    publish_cnt             DOUBLE COMMENT '在线数量',
    can_not_sale_cnt        DOUBLE COMMENT '不可售数量',
    sale_cnt                DOUBLE COMMENT '历史销售单数量',
    new_publish_cnt_day     DOUBLE COMMENT '当日刊登数量',
    new_publish_cnt_week    DOUBLE COMMENT '当日所在的周累计刊登数量',
    new_publish_cnt_month   DOUBLE COMMENT '当日所在的月累计刊登数量',
    new_publish_cnt_quarter DOUBLE COMMENT '当日所在的季度累计刊登数量'

) COMMENT 'sku统计明细表'
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES ('orc.compress' = 'SNAPPY');









