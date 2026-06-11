CREATE EXTERNAL TABLE ads_listingmonitoramazon_listing_amazon_listing_monitor
(
    shop_name              STRING COMMENT '店铺',
    sku                    STRING COMMENT 'sku',
    bundle                 STRING COMMENT '参考编码',
    category               STRING COMMENT '分类:一级分类 > 二级分类 > 三级分类',
    amazon_category        STRING COMMENT 'Amazon分类',
    asin                   STRING COMMENT 'Asin',
    parent_asin            STRING COMMENT '父Asin',
    listing_status         STRING COMMENT 'listing状态',
    title                  STRING COMMENT '标题',
    title_characters_count INT COMMENT '标题字符数',
    image_count            INT COMMENT '图片数量',
    five_point_count       INT COMMENT '五点数量',
    st_count               INT COMMENT 'ST词数',
    a_plus_status          STRING COMMENT 'A+状态',
    fitment_status         STRING COMMENT 'Fitmeng状态',
    fitment_count          INT COMMENT 'Fitment数量',
    fitment_success_count  INT COMMENT 'Fitment成功数',
    fitment_fail_count     INT COMMENT 'Fitment失败数',
    price                  DECIMAL(19, 5) COMMENT '价格',
    goods_cost             DECIMAL(19, 5) COMMENT '商品成本',
    freight                DECIMAL(19, 5) COMMENT '运费',
    online_stock           INT COMMENT '在线库存',
    real_stock             INT COMMENT '实际库存',
    profit                 DECIMAL(19, 5) COMMENT '利润(毛利)',
    profit_rate            DECIMAL(19, 5) COMMENT '利润率(毛利率)',
    buy_box                SMALLINT COMMENT '有无BuyBox;1:有;0:没有',
    adv_group_count        INT COMMENT '广告组数量',
    rating                 STRING COMMENT 'Rating',
    review_count           INT COMMENT 'Review数',
    listing_date_time      TIMESTAMP COMMENT '上架时间',
    tr_data_time           TIMESTAMP COMMENT '异动时间',
    tr_record              STRING COMMENT '异动记录'

) COMMENT 'Amazon listing监控数据表'
    PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES ('orc.compress' = 'SNAPPY');



CREATE EXTERNAL TABLE ads_listingmonitoramazon_listing_amazon_listing_monitor_tmp
(
    shop_name              STRING COMMENT '店铺',
    sku                    STRING COMMENT 'sku',
    bundle                 STRING COMMENT '参考编码',
    category               STRING COMMENT '分类:一级分类 > 二级分类 > 三级分类',
    amazon_category        STRING COMMENT 'Amazon分类',
    asin                   STRING COMMENT 'Asin',
    parent_asin            STRING COMMENT '父Asin',
    listing_status         STRING COMMENT 'listing状态',
    title                  STRING COMMENT '标题',
    title_characters_count DOUBLE COMMENT '标题字符数',
    image_count            DOUBLE COMMENT '图片数量',
    five_point_count       DOUBLE COMMENT '五点数量',
    st_count               DOUBLE COMMENT 'ST词数',
    a_plus_status          STRING COMMENT 'A+状态',
    fitment_status         STRING COMMENT 'Fitmeng状态',
    fitment_count          DOUBLE COMMENT 'Fitment数量',
    fitment_success_count  DOUBLE COMMENT 'Fitment成功数',
    fitment_fail_count     DOUBLE COMMENT 'Fitment失败数',
    price                  DOUBLE COMMENT '价格',
    goods_cost             DOUBLE COMMENT '商品成本',
    freight                DOUBLE COMMENT '运费',
    online_stock           DOUBLE COMMENT '在线库存',
    real_stock             DOUBLE COMMENT '实际库存',
    profit                 DOUBLE COMMENT '利润(毛利)',
    profit_rate            DOUBLE COMMENT '利润率(毛利率)',
    buy_box                DOUBLE COMMENT '有无BuyBox;1:有;0:没有',
    adv_group_count        DOUBLE COMMENT '广告组数量',
    rating                 STRING COMMENT 'Rating',
    review_count           DOUBLE COMMENT 'Review数',
    listing_date_time      STRING COMMENT '上架时间',
    tr_data_time           STRING COMMENT '异动时间',
    tr_record              STRING COMMENT '异动记录'

) COMMENT 'Amazon listing监控数据表'
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES ('orc.compress' = 'SNAPPY');


CREATE EXTERNAL TABLE ads_listingmonitoramazon_listing_amazon_listing_monitor_new
(
    shop_name              STRING COMMENT '店铺',
    sku                    STRING COMMENT 'sku',
    bundle                 STRING COMMENT '参考编码',
    category               STRING COMMENT '分类:一级分类 > 二级分类 > 三级分类',
    amazon_category        STRING COMMENT 'Amazon分类',
    asin                   STRING COMMENT 'Asin',
    parent_asin            STRING COMMENT '父Asin',
    listing_status         STRING COMMENT 'listing状态',
    title                  STRING COMMENT '标题',
    title_characters_count INT COMMENT '标题字符数',
    image_count            INT COMMENT '图片数量',
    five_point_count       INT COMMENT '五点数量',
    st_count               INT COMMENT 'ST词数',
    a_plus_status          STRING COMMENT 'A+状态',
    fitment_status         STRING COMMENT 'Fitmeng状态',
    fitment_count          INT COMMENT 'Fitment数量',
    fitment_success_count  INT COMMENT 'Fitment成功数',
    fitment_fail_count     INT COMMENT 'Fitment失败数',
    price                  DECIMAL(19, 5) COMMENT '价格',
    goods_cost             DECIMAL(19, 5) COMMENT '商品成本',
    freight                DECIMAL(19, 5) COMMENT '运费',
    online_stock           INT COMMENT '在线库存',
    real_stock             INT COMMENT '实际库存',
    profit                 DECIMAL(19, 5) COMMENT '利润(毛利)',
    profit_rate            DECIMAL(19, 5) COMMENT '利润率(毛利率)',
    buy_box                SMALLINT COMMENT '有无BuyBox;1:有;0:没有',
    adv_group_count        INT COMMENT '广告组数量',
    rating                 STRING COMMENT 'Rating',
    review_count           INT COMMENT 'Review数',
    listing_date_time      TIMESTAMP COMMENT '上架时间',
    tr_data_time           TIMESTAMP COMMENT '异动时间',
    tr_record              STRING COMMENT '异动记录',
    small_sales_rankings   string comment '小类排名',
--     nodePath               string comment '小类类目名称',
    sales_rank1            int comment '大类排名',
    sales_rank_cate1       string comment '分类排名1的值，大类'
) COMMENT 'Amazon listing监控数据表-2024-12-26'
    PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES ('orc.compress' = 'SNAPPY');


CREATE EXTERNAL TABLE ads_listingmonitoramazon_listing_amazon_listing_monitor_new_tmp
(
    shop_name              STRING COMMENT '店铺',
    sku                    STRING COMMENT 'sku',
    bundle                 STRING COMMENT '参考编码',
    category               STRING COMMENT '分类:一级分类 > 二级分类 > 三级分类',
    amazon_category        STRING COMMENT 'Amazon分类',
    asin                   STRING COMMENT 'Asin',
    parent_asin            STRING COMMENT '父Asin',
    listing_status         STRING COMMENT 'listing状态',
    title                  STRING COMMENT '标题',
    title_characters_count INT COMMENT '标题字符数',
    image_count            INT COMMENT '图片数量',
    five_point_count       INT COMMENT '五点数量',
    st_count               INT COMMENT 'ST词数',
    a_plus_status          STRING COMMENT 'A+状态',
    fitment_status         STRING COMMENT 'Fitmeng状态',
    fitment_count          INT COMMENT 'Fitment数量',
    fitment_success_count  INT COMMENT 'Fitment成功数',
    fitment_fail_count     INT COMMENT 'Fitment失败数',
    price                  DECIMAL(19, 5) COMMENT '价格',
    goods_cost             DECIMAL(19, 5) COMMENT '商品成本',
    freight                DECIMAL(19, 5) COMMENT '运费',
    online_stock           INT COMMENT '在线库存',
    real_stock             INT COMMENT '实际库存',
    profit                 DECIMAL(19, 5) COMMENT '利润(毛利)',
    profit_rate            DECIMAL(19, 5) COMMENT '利润率(毛利率)',
    buy_box                SMALLINT COMMENT '有无BuyBox;1:有;0:没有',
    adv_group_count        INT COMMENT '广告组数量',
    rating                 STRING COMMENT 'Rating',
    review_count           INT COMMENT 'Review数',
    listing_date_time      TIMESTAMP COMMENT '上架时间',
    tr_data_time           TIMESTAMP COMMENT '异动时间',
    tr_record              STRING COMMENT '异动记录',
    small_sales_rankings   string comment '小类排名',
--     nodePath               string comment '小类类目名称',
    sales_rank1            int comment '大类排名',
    sales_rank_cate1       string comment '分类排名1的值，大类'
) COMMENT 'Amazon listing监控数据表-2024-12-26'
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES ('orc.compress' = 'SNAPPY');


CREATE EXTERNAL TABLE IF NOT EXISTS ads_all_platform_listing_monitoring_info
(
    `shop_sku` string COMMENT 'sku',
    `bundle_components` string COMMENT '参考编码',
    `categorythirdname` string COMMENT '三级分类',
    `platform` string COMMENT 'platform',
    `shop_name` string COMMENT '店铺',
    `shelf_time` timestamp COMMENT '刊登时间',
    `published_status` string COMMENT '刊登状态',
    `sale_sku_cnt` int COMMENT '已售数量',
    `latest_sale_date` timestamp COMMENT '最近销售时间',
    `no_sale_days` int COMMENT '无销售天数',
    `return_order_cnt` int COMMENT '退货订单数',
    `refund_cnt` int COMMENT '退款订单数',
    `online_inventory` int COMMENT '在线库存',
    `stock` int COMMENT '真实库存',
    `buy_box` string COMMENT 'BuyBox',
    `sales_rank_cate1` string COMMENT '大类排名',
    `sales_rank1` string COMMENT '大类排名值',
    `small_sales_rankings` string COMMENT '小类排名',
    `review_num` int COMMENT '评论数',
    `review_score` decimal(4,2) COMMENT '评论分',
    `recharging_time` timestamp COMMENT '下次收费时间',
    `is_amazon_smart_listing` string comment '是否自动刊登'
)COMMENT '全平台listing监控信息'
    PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES ('orc.compress' = 'SNAPPY');
