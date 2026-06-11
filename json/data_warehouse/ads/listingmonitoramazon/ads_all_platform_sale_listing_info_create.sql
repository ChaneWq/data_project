create external table ads_all_platform_sale_listing_info_tmp
(
    shop_sku             string comment 'sku',
    bundle_components    string comment '参考编码',
    categorythirdname    string comment '三级分类',
    platform             string comment 'platform',
    shop_name            string comment '店铺',
    shelf_time           timestamp comment '刊登时间',
    published_status     string comment '刊登状态',
    sale_sku_cnt         int comment '已售数量',
    latest_sale_date     timestamp comment '最近销售时间',
    no_sale_days         int comment '无销售天数',
    return_order_cnt     int comment '退货订单数',
    refund_cnt           int comment '退款订单数',
    online_inventory     int comment '在线库存',
    stock                int comment '真实库存',
    buy_box              string comment 'BuyBox',
    sales_rank_cate1     string comment '大类排名',
    sales_rank1          string comment '大类排名值',
    small_sales_rankings string comment '小类排名',
    review_num           int comment '评论数',
    review_score         decimal(4, 2) comment '评论分',
    recharging_time      timestamp comment '下次收费时间'
)COMMENT '全平台,存在销售单的listing信息'
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES ('orc.compress' = 'SNAPPY');

create external table ads_all_platform_sale_listing_info
(
    shop_sku             string comment 'sku',
    bundle_components    string comment '参考编码',
    categorythirdname    string comment '三级分类',
    platform             string comment 'platform',
    shop_name            string comment '店铺',
    shelf_time           timestamp comment '刊登时间',
    published_status     string comment '刊登状态',
    sale_sku_cnt         int comment '已售数量',
    latest_sale_date     timestamp comment '最近销售时间',
    no_sale_days         int comment '无销售天数',
    return_order_cnt     int comment '退货订单数',
    refund_cnt           int comment '退款订单数',
    online_inventory     int comment '在线库存',
    stock                int comment '真实库存',
    buy_box              string comment 'BuyBox',
    sales_rank_cate1     string comment '大类排名',
    sales_rank1          string comment '大类排名值',
    small_sales_rankings string comment '小类排名',
    review_num           int comment '评论数',
    review_score         decimal(4, 2) comment '评论分',
    recharging_time      timestamp comment '下次收费时间'
)COMMENT '全平台,存在销售单的listing信息'
    partitioned by (dt date)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES ('orc.compress' = 'SNAPPY');