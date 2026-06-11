CREATE TABLE ads_skustatistics_listing_sku_statistics_detail
(
    platform                String COMMENT '平台',
    shop_name               String COMMENT '店铺名称',
    wait_for_publish_cnt    INT COMMENT '待刊登数量',
    publish_cnt             INT COMMENT '在线数量',
    can_not_sale_cnt        INT COMMENT '不可售数量',
    sale_cnt                INT COMMENT '历史销售单数量',
    new_publish_cnt_day     INT COMMENT '当日刊登数量',
    new_publish_cnt_week    INT COMMENT '当日所在的周累计刊登数量',
    new_publish_cnt_month   INT COMMENT '当日所在的月累计刊登数量',
    new_publish_cnt_quarter INT COMMENT '当日所在的季度累计刊登数量',
    dt                      DATE DEFAULT today() - 1 COMMENT '数据日期'
)
    ENGINE = MergeTree()
        ORDER BY (shop_name)
        COMMENT 'sku统计明细表';