CREATE EXTERNAL TABLE dws_goodsmonitor_order_bundle_statistics
(
    ReferenceCode            STRING COMMENT '参考编码',
    total_sale_price         DECIMAL(19, 5) COMMENT '销售额总和',
    total_sale_price_ebay    DECIMAL(19, 5) COMMENT 'ebay销售额总和',
    total_sale_price_amazon  DECIMAL(19, 5) COMMENT 'amazon销售额总和',
    total_sale_price_walmart DECIMAL(19, 5) COMMENT 'walmart销售额总和',
    sale_order_count         BIGINT COMMENT '销售订单总数',
    Return_Good_count        BIGINT COMMENT '退货数量',
    Return_Good_count_rate   DECIMAL(19, 5) COMMENT '退货率',
    Refund_price             DECIMAL(19, 5) COMMENT '退款金额',
    Refund_count             BIGINT COMMENT '退款订单数',
    Refund_rate              DECIMAL(19, 5) COMMENT '退款率'

) COMMENT '订单bundle统计表'
    PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');

CREATE EXTERNAL TABLE dws_goodsmonitor_listing_listing_bundle_statistics
(
    ReferenceCode             STRING COMMENT '参考编码',
    publish_platform_count    SMALLINT COMMENT '上架平台数量:eBay/amazon/walmart',
    publish_shop_count_ebay   INT COMMENT 'ebay上架门店数量',
    listing_count_ebay        INT COMMENT 'ebay在线listing数量',
    publish_shop_count_amazon INT COMMENT 'amazon上架门店数量',
    listing_count_amazon      INT COMMENT 'amazon在线listing数量'
) COMMENT 'bundle上架统计表'
    PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');

CREATE EXTERNAL TABLE dws_goodsmonitor_bundle_gross_profit_statistics
(
    bundle            STRING COMMENT '参考编码',
    sale_price        DECIMAL(19, 5) COMMENT 'listing售价',
    bundle_cost       DECIMAL(19, 5) COMMENT '成本',
    freight           DECIMAL(19, 5) COMMENT '运费',
    gross_profit      DECIMAL(19, 5) COMMENT '毛利',
    gross_profit_rate DECIMAL(19, 5) COMMENT '毛利率'
) COMMENT 'bundle毛利统计表'
    PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');



CREATE EXTERNAL TABLE dws_goodsmonitor_systemproduct_fitment_amount
(
    ReferenceCode STRING COMMENT '参考编码',
    fitment_count BIGINT COMMENT 'fitment数量'
) COMMENT 'bundle fitment数量表'
    PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');













