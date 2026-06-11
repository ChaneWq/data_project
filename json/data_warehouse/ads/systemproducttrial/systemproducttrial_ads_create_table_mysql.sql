CREATE TABLE product_update
(
    ProductId      BIGINT COMMENT '商品Id',
    PartCode       VARCHAR(20)                         NOT NULL COMMENT '商品编码',
    ReferenceCode  VARCHAR(50)                         NOT NULL COMMENT '参考编码',
    BrandId        BIGINT                              NOT NULL COMMENT '品牌Id',
    SubBrandId     BIGINT                              NULL COMMENT '子品牌Id',
    MasterLC       VARCHAR(50)                         NOT NULL COMMENT 'MasterLC',
    PartNo         VARCHAR(50)                         NOT NULL COMMENT 'PartNo',
    LC             VARCHAR(50)                         NOT NULL COMMENT 'LC',
    Title          VARCHAR(300)                        NOT NULL COMMENT '标题',
    Stock          DECIMAL(19, 5)                      NOT NULL COMMENT '库存',
    Price          DECIMAL(19, 5)                      NOT NULL COMMENT '单价',
    Currency       VARCHAR(10)                         NOT NULL COMMENT '币别',
    Descr_CN       TEXT                                NOT NULL COMMENT '中文描述',
    Descr_EN       TEXT                                NOT NULL COMMENT '英文描述',
    Length         DECIMAL(19, 5)                      NOT NULL COMMENT 'Length',
    Height         DECIMAL(19, 5)                      NOT NULL COMMENT 'Height',
    Width          DECIMAL(19, 5)                      NOT NULL COMMENT 'Width',
    Length_package DECIMAL(19, 5)                      NOT NULL COMMENT 'Length(package)',
    Height_package DECIMAL(19, 5)                      NOT NULL COMMENT 'Height(package)',
    Width_package  DECIMAL(19, 5)                      NOT NULL COMMENT 'Width(package)',
    LengthUnit     TINYINT   DEFAULT 0                 NOT NULL COMMENT 'LengthUnit |0/1/2,cm/mm/IN',
    ShipWeight     DECIMAL(19, 5)                      NOT NULL COMMENT 'ShipWeight',
    DimWeight      DECIMAL(19, 5)                      NOT NULL COMMENT 'DimWeight',
    Weight         DECIMAL(19, 5)                      NOT NULL COMMENT 'Weight',
    WeightUnit     TINYINT   DEFAULT 0                 NOT NULL COMMENT 'WeightUnit |0/1,lb/kg',
    MPN            VARCHAR(50)                         NOT NULL COMMENT 'MPN',
    OEM            VARCHAR(50)                         NOT NULL COMMENT 'OEM',
    UPC            VARCHAR(50)                         NOT NULL COMMENT 'UPC',
    IsValid        TINYINT   DEFAULT 1                 NOT NULL COMMENT '是否有效|0/1,Disable/Enable',
    SYNCStatus     TINYINT   DEFAULT 0                 NOT NULL COMMENT 'SYNCStatus|0/1/2,Exist / None / Waiting ',
    CreateMan      VARCHAR(20)                         NOT NULL COMMENT '创建人',
    CreateDateTime DATETIME                            NOT NULL COMMENT '创建时间',
    TrMan          VARCHAR(20)                         NOT NULL COMMENT '异动人',
    TrDateTime     DATETIME                            NOT NULL COMMENT '异动时间',
    TrVersion      TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL ON UPDATE CURRENT_TIMESTAMP COMMENT '时间戳'

)
    COMMENT '商品表';



CREATE TABLE productstock_update
(
    ProductStockId BIGINT COMMENT '商品库存表',
    ProductId      BIGINT                              NOT NULL COMMENT '商品Id',
    SupplierCode   VARCHAR(20)                         NOT NULL COMMENT '供应商编码',
    SupplierName   VARCHAR(200)                        NOT NULL COMMENT '供应商名称',
    Price          DECIMAL(19, 5)                      NOT NULL COMMENT '价格',
    Stock          DECIMAL(19, 5)                      NOT NULL COMMENT '库存',
    Weight         DECIMAL(19, 5)                      NOT NULL COMMENT 'Weight',
    WeightUnit     TINYINT   DEFAULT 0                 NOT NULL COMMENT 'WeightUnit  |0/1,lb/kg',
    MinOrderQty    INT       DEFAULT 1                 NOT NULL COMMENT 'MinOrderQty',
    CreateMan      VARCHAR(20)                         NOT NULL COMMENT '创建人',
    CreateDateTime DATETIME                            NOT NULL COMMENT '创建时间',
    TrMan          VARCHAR(20)                         NOT NULL COMMENT '异动人',
    TrDateTime     DATETIME                            NOT NULL COMMENT '异动时间',
    TrVersion      TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL ON UPDATE CURRENT_TIMESTAMP COMMENT '时间戳'
)
    COMMENT '商品库存表';



CREATE INDEX idx_trial_update ON productstock_update (ProductId, SupplierName);
CREATE INDEX idx_trial_update ON productstock (ProductId, SupplierName);
CREATE INDEX idx_trial_update ON product (ProductId);
CREATE INDEX idx_trial_update ON product_update (ProductId);