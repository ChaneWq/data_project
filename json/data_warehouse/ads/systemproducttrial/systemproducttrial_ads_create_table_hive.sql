CREATE EXTERNAL TABLE ads_systemproducttrial_systemproduct_product_update
(
    ProductId      BIGINT COMMENT '商品Id',
    PartCode       STRING COMMENT '商品编码',
    ReferenceCode  STRING COMMENT '参考编码',
    BrandId        BIGINT COMMENT '品牌Id',
    SubBrandId     BIGINT COMMENT '子品牌Id',
    MasterLC       STRING COMMENT 'MasterLC',
    PartNo         STRING COMMENT 'PartNo',
    LC             STRING COMMENT 'LC',
    Title          STRING COMMENT '标题',
    Stock          DECIMAL(19, 5) COMMENT '库存',
    Price          DECIMAL(19, 5) COMMENT '单价',
    Currency       STRING COMMENT '币别',
    Descr_CN       STRING COMMENT '中文描述',
    Descr_EN       STRING COMMENT '英文描述',
    Length         DECIMAL(19, 5) COMMENT 'Length',
    Height         DECIMAL(19, 5) COMMENT 'Height',
    Width          DECIMAL(19, 5) COMMENT 'Width',
    Length_package DECIMAL(19, 5) COMMENT 'Length(package)',
    Height_package DECIMAL(19, 5) COMMENT 'Height(package)',
    Width_package  DECIMAL(19, 5) COMMENT 'Width(package)',
    LengthUnit     SMALLINT COMMENT 'LengthUnit |0/1/2,cm/mm/IN',
    ShipWeight     DECIMAL(19, 5) COMMENT 'ShipWeight',
    DimWeight      DECIMAL(19, 5) COMMENT 'DimWeight',
    Weight         DECIMAL(19, 5) COMMENT 'Weight',
    WeightUnit     SMALLINT COMMENT 'WeightUnit |0/1,lb/kg',
    MPN            STRING COMMENT 'MPN',
    OEM            STRING COMMENT 'OEM',
    UPC            STRING COMMENT 'UPC',
    IsValid        SMALLINT COMMENT '是否有效|0/1,Disable/Enable',
    SYNCStatus     SMALLINT COMMENT 'SYNCStatus|0/1/2,Exist / None / Waiting ',
    CreateMan      STRING COMMENT '创建人',
    CreateDateTime TIMESTAMP COMMENT '创建时间',
    TrMan          STRING COMMENT '异动人',
    TrDateTime     TIMESTAMP COMMENT '异动时间',
    TrVersion      TIMESTAMP COMMENT '时间戳'
)
    COMMENT '商品表-更新结果'
    PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');


CREATE EXTERNAL TABLE ads_systemproducttrial_goods_productstock_update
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
    COMMENT '商品库存表-更新结果'
    PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');



CREATE EXTERNAL TABLE ads_systemproducttrial_systemproduct_product_update_tmp
(
    ProductId      DOUBLE COMMENT '商品Id',
    PartCode       STRING COMMENT '商品编码',
    ReferenceCode  STRING COMMENT '参考编码',
    BrandId        DOUBLE COMMENT '品牌Id',
    SubBrandId     DOUBLE COMMENT '子品牌Id',
    MasterLC       STRING COMMENT 'MasterLC',
    PartNo         STRING COMMENT 'PartNo',
    LC             STRING COMMENT 'LC',
    Title          STRING COMMENT '标题',
    Stock          DOUBLE COMMENT '库存',
    Price          DOUBLE COMMENT '单价',
    Currency       STRING COMMENT '币别',
    Descr_CN       STRING COMMENT '中文描述',
    Descr_EN       STRING COMMENT '英文描述',
    Length         DOUBLE COMMENT 'Length',
    Height         DOUBLE COMMENT 'Height',
    Width          DOUBLE COMMENT 'Width',
    Length_package DOUBLE COMMENT 'Length(package)',
    Height_package DOUBLE COMMENT 'Height(package)',
    Width_package  DOUBLE COMMENT 'Width(package)',
    LengthUnit     DOUBLE COMMENT 'LengthUnit |0/1/2,cm/mm/IN',
    ShipWeight     DOUBLE COMMENT 'ShipWeight',
    DimWeight      DOUBLE COMMENT 'DimWeight',
    Weight         DOUBLE COMMENT 'Weight',
    WeightUnit     DOUBLE COMMENT 'WeightUnit |0/1,lb/kg',
    MPN            STRING COMMENT 'MPN',
    OEM            STRING COMMENT 'OEM',
    UPC            STRING COMMENT 'UPC',
    IsValid        DOUBLE COMMENT '是否有效|0/1,Disable/Enable',
    SYNCStatus     DOUBLE COMMENT 'SYNCStatus|0/1/2,Exist / None / Waiting ',
    CreateMan      STRING COMMENT '创建人',
    CreateDateTime STRING COMMENT '创建时间',
    TrMan          STRING COMMENT '异动人',
    TrDateTime     STRING COMMENT '异动时间',
    TrVersion      STRING COMMENT '时间戳'
)
    COMMENT '商品表-更新结果'
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');


CREATE EXTERNAL TABLE ads_systemproducttrial_goods_productstock_update_tmp
(
    ProductStockId DOUBLE COMMENT '商品库存表',
    ProductId      DOUBLE COMMENT '商品Id',
    SupplierCode   STRING COMMENT '供应商编码',
    SupplierName   STRING COMMENT '供应商名称',
    Price          DOUBLE COMMENT '价格',
    Stock          DOUBLE COMMENT '库存',
    Weight         DOUBLE COMMENT 'Weight',
    WeightUnit     DOUBLE COMMENT 'WeightUnit  |0/1,lb/kg',
    MinOrderQty    DOUBLE COMMENT 'MinOrderQty',
    CreateMan      STRING COMMENT '创建人',
    CreateDateTime STRING COMMENT '创建时间',
    TrMan          STRING COMMENT '异动人',
    TrDateTime     STRING COMMENT '异动时间',
    TrVersion      STRING COMMENT '时间戳'
)
    COMMENT '商品库存表-更新结果'
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');