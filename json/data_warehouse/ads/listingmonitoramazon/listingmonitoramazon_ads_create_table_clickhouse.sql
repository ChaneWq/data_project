CREATE TABLE ads_listingmonitoramazon_listing_amazon_listing_monitor
(
    shop_name              String COMMENT '店铺',
    sku                    String COMMENT 'sku',
    bundle                 String COMMENT '参考编码',
    category               String COMMENT '分类:一级分类 > 二级分类 > 三级分类',
    amazon_category        String COMMENT 'Amazon分类',
    asin                   String COMMENT 'Asin',
    parent_asin            String COMMENT '父Asin',
    listing_status         String COMMENT 'listing状态',
    title                  String COMMENT '标题',
    title_characters_count INT COMMENT '标题字符数',
    image_count            INT COMMENT '图片数量',
    five_point_count       INT COMMENT '五点数量',
    st_count               INT COMMENT 'ST词数',
    a_plus_status          String COMMENT 'A+状态',
    fitment_status         String COMMENT 'Fitmeng状态',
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
    rating                 String COMMENT 'Rating',
    review_count           INT COMMENT 'Review数',
    listing_date_time      TIMESTAMP COMMENT '上架时间',
    tr_data_time           TIMESTAMP COMMENT '异动时间',
    tr_record              String COMMENT '异动记录',
    is_amazon_smart_listing SMALLINT COMMENT '是否为Amazon智能listing',
    dt                     DATE DEFAULT today() - 1 COMMENT '数据日期'

) ENGINE = MergeTree()
      ORDER BY (sku)
      COMMENT 'Amazon listing监控数据表';

CREATE TABLE ads_listingmonitoramazon_listing_amazon_listing_monitor_new
(
    shop_name              String COMMENT '店铺',
    sku                    String COMMENT 'sku',
    bundle                 String COMMENT '参考编码',
    category               String COMMENT '分类:一级分类 > 二级分类 > 三级分类',
    amazon_category        String COMMENT 'Amazon分类',
    asin                   String COMMENT 'Asin',
    parent_asin            String COMMENT '父Asin',
    listing_status         String COMMENT 'listing状态',
    title                  String COMMENT '标题',
    title_characters_count INT COMMENT '标题字符数',
    image_count            INT COMMENT '图片数量',
    five_point_count       INT COMMENT '五点数量',
    st_count               INT COMMENT 'ST词数',
    a_plus_status          String COMMENT 'A+状态',
    fitment_status         String COMMENT 'Fitmeng状态',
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
    rating                 String COMMENT 'Rating',
    review_count           INT COMMENT 'Review数',
    listing_date_time      TIMESTAMP COMMENT '上架时间',
    tr_data_time           TIMESTAMP COMMENT '异动时间',
    tr_record              String COMMENT '异动记录',
    small_sales_rankings   String comment '小类排名',
--     nodePath               string comment '小类类目名称',
    sales_rank1            int comment '大类排名',
    sales_rank_cate1       string comment '分类排名1的值，大类'
    dt                     DATE DEFAULT today() - 1 COMMENT '数据日期'

) ENGINE = MergeTree()
      ORDER BY (sku)
      COMMENT 'Amazon listing监控数据表-2024-12-26';

create table ads_all_platform_listing_monitoring_info
(
    shop_sku             String comment 'sku',
    platform             String comment 'platform',
    bundle_components    String comment '参考编码',
    categorythirdname    String comment '三级分类',
    shop_name            String comment '店铺',
    shelf_time           Nullable(DateTime) comment '刊登时间',
    published_status     String comment '刊登状态',
    sale_sku_cnt         Int32 comment '已售数量',
    latest_sale_date     Nullable(DateTime) comment '最近销售时间',
    no_sale_days         Int32 comment '无销售天数',
    return_order_cnt     Int32 comment '退货订单数',
    refund_cnt           Int32 comment '退款订单数',
    online_inventory     Int32 comment '在线库存',
    stock                Int32 comment '真实库存',
    buy_box              String comment 'BuyBox',
    sales_rank_cate1     String comment '大类排名',
    sales_rank1          String comment '大类排名值',
    small_sales_rankings String comment '小类排名',
    review_num           Int32 comment '评论数',
    review_score         Decimal(4, 2) comment '评论分',
    recharging_time      Nullable(DateTime) comment '下次收费时间',
    is_amazon_smart_listing String comment '是否为Amazon智能listing',
    dt                   Date default today() - 1 comment '数据日期'
)
    engine = MergeTree ORDER BY shop_sku
        SETTINGS index_granularity = 8192
        comment '全部平台 listing监控数据表';