
create external table ads_amazon_shop_listing_cnt_weekly
(
    shop_name string comment '店铺名',
    listing_cnt int comment 'listing数量',
    week_of_month int comment '第几周',
    week_start string comment '本周开始时间',
    week_end string comment '本周结束时间',
    listing_cnt_inc int comment '较上周listing增量'
)
comment 'Amazon店铺listing数量_每周日计算'
partitioned by (dt date)
ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
STORED AS ORC
TBLPROPERTIES ('orc.compress' = 'SNAPPY');


create external table ads_amazon_shop_listing_cnt_weekly_tmp
(
    shop_name string comment '店铺名',
    listing_cnt int comment 'listing数量',
    week_of_month int comment '第几周',
    week_start string comment '本周开始时间',
    week_end string comment '本周结束时间',
    listing_cnt_inc int comment '较上周listing增量'
)
comment 'Amazon店铺listing数量_每周日计算'
ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
STORED AS ORC
TBLPROPERTIES ('orc.compress' = 'SNAPPY');