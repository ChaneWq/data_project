
CREATE TABLE ads_amazon_shop_listing_cnt_weekly
(
    shop_name String COMMENT '店铺名',
    listing_cnt INT COMMENT 'listing数量',
    week_of_month INT COMMENT '第几周',
    week_start String COMMENT '本周开始时间',
    week_end String COMMENT '本周结束时间',
    listing_cnt_inc INT COMMENT '较上周listing增量',
    dt Date DEFAULT today() COMMENT '数据日期'
)
    ENGINE = MergeTree()
    ORDER BY (dt, shop_name)
    COMMENT 'Amazon店铺listing数量_每周日计算';