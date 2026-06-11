CREATE EXTERNAL TABLE dws_pricefix_order_order_bundle_detail
(
    ClientOrderCode    STRING COMMENT '订单号',
    platform           STRING COMMENT '平台',
    SellerSKU          STRING COMMENT 'sku',
    shop_name          STRING COMMENT '店铺名称',
    bundle             STRING COMMENT 'bundle',
    brand              STRING COMMENT '品牌,多品牌用|隔开',
    parttype           STRING COMMENT 'parttype多parttype用|隔开',
    source             STRING COMMENT '来源|0:Bundle;1:ACES;2:多PartNo|3:多Brand多PartNo',
    ShipWeight         DECIMAL(19, 5) COMMENT '重量',
    SupplierName       STRING COMMENT '供应商名称',
    ActualTotalFreight DECIMAL(19, 5) COMMENT '运费',
    actualcosttotal    DECIMAL(19, 5) COMMENT '商品成本',
    profit             DECIMAL(19, 5) COMMENT '利润',
    SalesTotalPrice    DECIMAL(19, 5) COMMENT '订单总金额',
    OrderDate          DATE COMMENT '销售日期'
) COMMENT '订单bundle明细表'

    PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');










