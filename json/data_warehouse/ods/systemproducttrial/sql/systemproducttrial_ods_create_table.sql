CREATE EXTERNAL TABLE ods_systemproducttrial_goods_productstock
(
    ProductStockId BIGINT COMMENT '商品库存表',
    ProductId      BIGINT COMMENT '商品Id',
    SupplierCode   STRING COMMENT '供应商编码',
    SupplierName   STRING COMMENT '供应商名称',
    Price          DOUBLE COMMENT '价格',
    Stock          DOUBLE COMMENT '库存',
    Weight         DOUBLE COMMENT 'Weight',
    WeightUnit     SMALLINT COMMENT 'WeightUnit  |0/1,lb/kg',
    MinOrderQty    INT COMMENT 'MinOrderQty',
    CreateMan      STRING COMMENT '创建人',
    CreateDateTime TIMESTAMP COMMENT '创建时间',
    TrMan          STRING COMMENT '异动人',
    TrDateTime     TIMESTAMP COMMENT '异动时间',
    TrVersion      TIMESTAMP COMMENT '时间戳'
)
    COMMENT '商品库存表'
    PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');

CREATE EXTERNAL TABLE ods_systemproducttrial_goods_supplier
(
    SupplierId     BIGINT COMMENT 'SupplierId',
    SupplierCode   STRING COMMENT '供应商编码',
    SupplierName   STRING COMMENT '供应商名称',
    IsValid        SMALLINT COMMENT '状态(0:否;1:是)',
    Note           STRING COMMENT '备注',
    CreateMan      STRING COMMENT '创建人',
    CreateDateTime TIMESTAMP COMMENT '创建时间',
    TrMan          STRING COMMENT '异动人',
    TrDateTime     TIMESTAMP COMMENT '异动时间',
    TrVersion      TIMESTAMP COMMENT '时间戳'
)
    COMMENT '供应商表-商品系统'
    PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');
