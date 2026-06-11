CREATE EXTERNAL TABLE dwm_pricefix_order_sales_order_integration_part
(
    salesorderid       BIGINT COMMENT '销售订单id',
    platform           STRING COMMENT '平台',
    clientordercode    STRING COMMENT '平台单号',
    sellersku          STRING COMMENT 'sku',
    bundle             STRING COMMENT 'bundle',
    shopname           STRING COMMENT '店铺名',
    salestotalprice    DECIMAL(19, 5) COMMENT '订单金额',
    ShipWeight         DECIMAL(19, 5) COMMENT '重量',
    SupplierName       STRING COMMENT '供应商',
    ActualTotalFreight DECIMAL(19, 5) COMMENT '运费',
    actualcosttotal  DECIMAL(19, 5) COMMENT '商品成本',
    SalesPrice DECIMAL(19, 5) COMMENT '销售单价',
    profit_no_bundle   DECIMAL(19, 5) COMMENT '利润',
    orderdate          DATE COMMENT '销售日期'
) COMMENT '销售订单部分整合表'
    PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');


CREATE EXTERNAL TABLE dwm_pricefix_systemproduct_systemproduct_integration_part
(
    bundle      STRING COMMENT 'bundle',
    brand       STRING COMMENT '品牌,多个品牌用|隔开',
    parttype    STRING COMMENT 'parttype,多个parttype用|隔开',
    source      STRING COMMENT '来源|0:Bundle;1:ACES;2:多PartNo|3:多Brand多PartNo',
    bundle_cost DECIMAL(19, 5) COMMENT '成本',
    weight DECIMAL(19, 5) COMMENT '重量'
) COMMENT '系统商品部分整合表'
    PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');

