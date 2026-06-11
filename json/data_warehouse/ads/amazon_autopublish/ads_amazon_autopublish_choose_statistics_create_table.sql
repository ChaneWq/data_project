

CREATE EXTERNAL TABLE ads_amazon_autopublish_choose_statistics
(
    shop_name              string comment '店铺名称',
    bundle                 string comment '组合编码',
    categorythirdname      string comment '三级类目名称',
    brand                  string comment '品牌',
    source                 string comment '来源',
    isvalid                string comment '是否有效',
    price_real             double comment '商品价格',
    ebay_shop_cnt          int comment 'ebay门店数量',
    ebay_listing_cnt       int comment 'ebaylisting数量',
    ebay_smart_shop_cnt    int comment 'ebay自动刊登门店数量',
    ebay_smart_listing_cnt int comment 'ebay自动刊登listing数量',
    stock_real             int comment '库存',
    amazon_shop_cnt        int comment 'amazon门店数量',
    amazon_listing_cnt     int comment 'Amazon listing数量',
    sale_order_cnt         int comment '参考编码销售订单量',
    return_order_cnt       int comment '参考编码退货单量',
    exist_amazon_image     string comment 'Amazon图片库是否存在',
    max_sale_date          timestamp comment '最新销售时间',
    max_return_date        timestamp comment '最新退货时间',
    fitment_code_cnt       int comment 'Fitment数量',
    prohibited_categories  string comment 'Amazon禁止类目',
    min_sale_quantity      int comment '最小销售数量',
    before_1970            string comment '1970前日期'
) COMMENT 'amazon自动刊登选品数据BI'
PARTITIONED BY (hive_dt DATE)
ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
STORED AS ORC
TBLPROPERTIES ('orc.compress' = 'SNAPPY');



CREATE EXTERNAL TABLE ads_amazon_autopublish_choose_statistics_tmp
(
    shop_name              string comment '店铺名称',
    bundle                 string comment '组合编码',
    categorythirdname      string comment '三级类目名称',
    brand                  string comment '品牌',
    source                 string comment '来源',
    isvalid                string comment '是否有效',
    price_real             double comment '商品价格',
    ebay_shop_cnt          int comment 'ebay门店数量',
    ebay_listing_cnt       int comment 'ebaylisting数量',
    ebay_smart_shop_cnt    int comment 'ebay自动刊登门店数量',
    ebay_smart_listing_cnt int comment 'ebay自动刊登listing数量',
    stock_real             int comment '库存',
    amazon_shop_cnt        int comment 'amazon门店数量',
    amazon_listing_cnt     int comment 'Amazon listing数量',
    sale_order_cnt         int comment '参考编码销售订单量',
    return_order_cnt       int comment '参考编码退货单量',
    exist_amazon_image     string comment 'Amazon图片库是否存在',
    max_sale_date          timestamp comment '最新销售时间',
    max_return_date        timestamp comment '最新退货时间',
    fitment_code_cnt       int comment 'Fitment数量',
    prohibited_categories  string comment 'Amazon禁止类目',
    min_sale_quantity      int comment '最小销售数量',
    before_1970            string comment '1970前日期'
) COMMENT 'amazon自动刊登选品数据BI'
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES ('orc.compress' = 'SNAPPY');

