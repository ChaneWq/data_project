CREATE EXTERNAL TABLE ads_goodsmonitor_goods_goods_monitor_statistics
(
    ReferenceCode             STRING COMMENT '参考编码',
    Source                    SMALLINT COMMENT '来源类型|0:Bundle;1:ACES;2:多PartNo;3:多Brand多PartNo',
    brand                     STRING COMMENT '品牌名称',
    category                  STRING COMMENT '分类:一级分类 > 二级分类 > 三级分类',
    SupplierName              STRING COMMENT '发货仓库',
    Price                     DECIMAL(19, 5) COMMENT '成本价',
    Freight                   DECIMAL(19, 5) COMMENT '运费',
    Stock                     INT COMMENT '库存',
    IsValid                   SMALLINT COMMENT '状态|0/1,禁用/启用',
    TrialStaus                SMALLINT COMMENT '试算状态0:待试算;1:试算成功;2:试算失败',
    BillsStatus               SMALLINT COMMENT '单据状态(0:正常;1:异常)',
    TrialReason               SMALLINT COMMENT '原因:0:无;1无对应供应商;2:无对应试算规则;3:无供应商运费标准',
    BillsErrorReason          SMALLINT COMMENT '原因:0:无;1:无主图;2:主图尺寸不正确;3:图片尺寸不正确;4:无图片',
    CreateDateTime            TIMESTAMP COMMENT '创建时间',
    TrDateTime                TIMESTAMP COMMENT '异动时间',
    Fitment_count             BIGINT COMMENT 'fitment数量',
    publish_platform_count    SMALLINT COMMENT '上架平台数量:eBay/amazon/walmart',
    publish_shop_count_ebay   INT COMMENT 'ebay上架门店数量',
    listing_count_ebay        INT COMMENT 'ebay在线listing数量',
    publish_shop_count_amazon INT COMMENT 'amazon上架门店数量',
    listing_count_amazon      INT COMMENT 'amazon在线listing数量',
    total_sale_price          DECIMAL(19, 5) COMMENT '销售额总和',
    total_sale_price_ebay     DECIMAL(19, 5) COMMENT 'ebay销售额总和',
    total_sale_price_amazon   DECIMAL(19, 5) COMMENT 'amazon销售额总和',
    total_sale_price_walmart  DECIMAL(19, 5) COMMENT 'walmart销售额总和',
    sale_order_count          BIGINT COMMENT '销售订单总数',
    gross_profit              DECIMAL(19, 5) COMMENT '毛利',
    gross_profit_rate         DECIMAL(19, 5) COMMENT '毛利率',
    Return_Good_count         BIGINT COMMENT '退货数量',
    Return_Good_count_rate    DECIMAL(19, 5) COMMENT '退货率',
    Refund_price              DECIMAL(19, 5) COMMENT '退款金额',
    Refund_count              BIGINT COMMENT '退款订单数',
    Refund_rate               DECIMAL(19, 5) COMMENT '退款率'

) COMMENT '商品监控统计表'
    PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');



CREATE EXTERNAL TABLE ads_goodsmonitor_goods_goods_monitor_statistics_tmp
(
    ReferenceCode                STRING COMMENT '商品系统的原始参考编码',
    Source                       DOUBLE COMMENT '来源类型|0:Bundle;1:ACES;2:多PartNo;3:多Brand多PartNo',
    brand                        STRING COMMENT '品牌名称',
    category                     STRING COMMENT '分类:一级分类 > 二级分类 > 三级分类',
    category_third_name          STRING COMMENT '三级分类名称',
    SupplierName                 STRING COMMENT '发货仓库',
    Price                        DOUBLE COMMENT '成本价',
    Freight                      DOUBLE COMMENT '运费',
    Stock                        DOUBLE COMMENT '库存',
    IsValid                      DOUBLE COMMENT '状态|0/1,禁用/启用',
    TrialStaus                   DOUBLE COMMENT '试算状态0:待试算;1:试算成功;2:试算失败',
    BillsStatus                  DOUBLE COMMENT '单据状态(0:正常;1:异常)',
    TrialReason                  DOUBLE COMMENT '原因:0:无;1无对应供应商;2:无对应试算规则;3:无供应商运费标准',
    BillsErrorReason             DOUBLE COMMENT '原因:0:无;1:无主图;2:主图尺寸不正确;3:图片尺寸不正确;4:无图片',
    CreateDateTime               STRING COMMENT '创建时间',
    TrDateTime                   STRING COMMENT '异动时间',
    Fitment_count                DOUBLE COMMENT 'fitment数量',
    publish_platform_count       DOUBLE COMMENT '上架平台数量:eBay/amazon/walmart',
    publish_shop_count_ebay      DOUBLE COMMENT 'ebay上架门店数量',
    listing_count_ebay           DOUBLE COMMENT 'ebay在线listing数量',
    publish_shop_count_amazon    DOUBLE COMMENT 'amazon上架门店数量',
    listing_count_amazon         DOUBLE COMMENT 'amazon在线listing数量',
    total_sale_price             DOUBLE COMMENT '销售额总和',
    total_sale_price_ebay        DOUBLE COMMENT 'ebay销售额总和',
    total_sale_price_amazon      DOUBLE COMMENT 'amazon销售额总和',
    total_sale_price_walmart     DOUBLE COMMENT 'walmart销售额总和',
    sale_order_count             DOUBLE COMMENT '销售订单总数',
    gross_profit                 DOUBLE COMMENT '毛利',
    gross_profit_rate            DOUBLE COMMENT '毛利率',
    Return_Good_count            DOUBLE COMMENT '退货数量',
    Return_Good_count_rate       DOUBLE COMMENT '退货率',
    Refund_price                 DOUBLE COMMENT '退款金额',
    Refund_count                 DOUBLE COMMENT '退款订单数',
    Refund_rate                  DOUBLE COMMENT '退款率'

) COMMENT '商品监控统计表'
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');