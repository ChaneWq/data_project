

create table gzqp_bigdata_prod.ads_amazon_autopublish_choose_statistics
(
    shop_name              varchar(255) not null comment '店铺名称' ,
    bundle                 varchar(255) not null comment '组合编码',
    categorythirdname      varchar(255) null comment '三级类目名称',
    brand                  varchar(255) null comment '品牌',
    source                 varchar(255) null comment '来源',
    isvalid                varchar(255) null comment '是否有效',
    price_real             double null comment '商品价格',
    ebay_shop_cnt          int null comment 'ebay门店数量',
    ebay_listing_cnt       int null comment 'ebaylisting数量',
    ebay_smart_shop_cnt    int null comment 'ebay自动刊登门店数量',
    ebay_smart_listing_cnt int null comment 'ebay自动刊登listing数量',
    stock_real             int null comment '库存',
    amazon_shop_cnt        int null comment 'amazon门店数量',
    amazon_listing_cnt     int null comment 'Amazon listing数量',
    sale_order_cnt         int null comment '参考编码销售订单量',
    return_order_cnt       int null comment '参考编码退货单量',
    exist_amazon_image     varchar(255)  null comment 'Amazon图片库是否存在',
    max_sale_date          datetime null comment '最新销售时间',
    max_return_date        datetime null comment '最新退货时间',
    fitment_code_cnt       int null comment 'Fitment数量',
    prohibited_categories  varchar(255) null comment 'Amazon禁止类目',
    min_sale_quantity      int null comment '最小销售数量',
    before_1970            varchar(255) null comment '1970前日期' ,
    dt               date         not null
)unique key(shop_name,bundle)
    comment 'www_gzqp_dbqp_com.bundle'
        DISTRIBUTED BY HASH(shop_name,bundle) BUCKETS 10
    PROPERTIES (
    -- 指定副本数
"replication_allocation" = "tag.location.default: 1"
           );