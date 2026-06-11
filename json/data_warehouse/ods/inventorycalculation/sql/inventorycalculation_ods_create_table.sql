CREATE EXTERNAL TABLE ods_inventorycalculation_supply_Supplier
(
    SupplierId                BIGINT COMMENT 'SupplierId',
    SupplierCode              STRING COMMENT '供应商编码',
    SupplierName              STRING COMMENT '供应商名称',
    IsValid                   SMALLINT COMMENT '状态(0:否;1:是)',
    ProfitMonitoringType      SMALLINT COMMENT '利润监控类型|0:需要应付对账;1:无需应付对账',
    IsMonthlyStatement        SMALLINT COMMENT '是否生成供应商对账单|0:否;1:是',
    TrackingNoPush            SMALLINT COMMENT '跟踪号推送|0:手动推送;1:自动推送',
    ReturnReceiptWarningAging INT COMMENT '退货签收预警时效',
    Telephone                 STRING COMMENT '联系电话',
    PayableMonthlyStatement   SMALLINT COMMENT '应付生成供应商对账单|0:否;1:是',
    AutomaticDelivery         SMALLINT COMMENT '自动发货|0:禁用;1:启用',
    SupplyPriceRatio          DOUBLE COMMENT '供货报价比例',
    Particulars               STRING COMMENT '详情',
    Note                      STRING COMMENT '备注',
    CreateMan                 STRING COMMENT '创建人',
    CreateDateTime            TIMESTAMP COMMENT '创建时间',
    TrMan                     STRING COMMENT '异动人',
    TrDateTime                TIMESTAMP COMMENT '异动时间',
    TrVersion                 TIMESTAMP COMMENT '时间戳'
)
    COMMENT '供应商表'
    PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');


CREATE EXTERNAL TABLE ods_inventorycalculation_supply_SupplierGoods
(
    SupplierGoodsId     BIGINT COMMENT '供应商商品ID',
    SupplierCode        STRING COMMENT '供应商编码',
    SupplierName        STRING COMMENT '供应商名称',
    ReferenceCode       STRING COMMENT '参考编码',
    MasterLC            STRING COMMENT 'MasterLC',
    PartNo              STRING COMMENT 'Part No',
    OriginalPartNo      STRING COMMENT 'Original PartNo',
    Weight              DOUBLE COMMENT 'Weight',
    DimWeight           DOUBLE COMMENT 'DimWeight',
    ShipWeight          DOUBLE COMMENT 'ShipWeight',
    Length              DOUBLE COMMENT 'Length',
    Height              DOUBLE COMMENT 'Height',
    Width               DOUBLE COMMENT 'Width',
    DimensionalUnit     SMALLINT COMMENT '尺寸单位|0:cm;1:inch',
    Wey                 SMALLINT COMMENT '重量单位|0:kg;1:lb',
    UPC                 STRING COMMENT 'UPC',
    Brand1              STRING COMMENT 'Brand1',
    Brand2              STRING COMMENT 'Brand2',
    Inventory           INT COMMENT '商品库存',
    OtherInventory      INT COMMENT '其他库存',
    InventoryOccupy     INT COMMENT '库存占用',
    RemnantInventory    INT COMMENT '剩余库存',
    CostPrice           DOUBLE COMMENT '成本价',
    CORE                DOUBLE COMMENT 'CORE',
    IsValid             SMALLINT COMMENT '状态|0/1,禁用/启用',
    ActiveType          SMALLINT COMMENT '活跃类型（0:A类:;1:B类;2:C类）',
    InventoryUpDateTime TIMESTAMP COMMENT '库存更新时间',
    Currency            STRING COMMENT '币别',
    OnSaleStatus        SMALLINT COMMENT '在售状态(0:下架;1:在售)',
    MinimumQuantity     INT COMMENT '最低下单量',
    Note                STRING COMMENT '备注',
    CreateMan           STRING COMMENT '创建人',
    IsContrastRelation  SMALLINT COMMENT '是否对照关系(0:否;1:是;)',
    CreateDateTime      TIMESTAMP COMMENT '创建时间',
    TrMan               STRING COMMENT '异动人',
    TrDateTime          TIMESTAMP COMMENT '异动时间',
    TrVersion           TIMESTAMP COMMENT '时间戳'
)
    COMMENT '供应商商品表'
    PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');

CREATE EXTERNAL TABLE ods_inventorycalculation_supply_sku_match_code
(
    sku_on_bundle     STRING COMMENT '线上编码',
    sku_on_bundle_tem STRING COMMENT '暂定编码',
    sku_on_supply     STRING COMMENT '供应商的sku编号',
    replace_check     STRING COMMENT '更替检查',
    sku_on_supply_new STRING COMMENT '供应商的sku编号',
    weight            DOUBLE COMMENT '重量',
    weight_str        STRING COMMENT '重量String值',
    is_new            INT COMMENT '是否是最新的编码',
    type              INT COMMENT '1-batu、2-pa、3-jinpo',
    lc                STRING COMMENT 'lc编码',
    part_no           STRING COMMENT 'partNo',
    uid               STRING COMMENT 'uuid',
    ops_supplier_code STRING COMMENT 'ops的供应商编码'
) COMMENT '供应商sku匹配表'
    PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');



CREATE EXTERNAL TABLE ods_inventorycalculation_supply_supply_stock_pa
(
    line         STRING COMMENT 'line',
    part         STRING COMMENT 'part',
    cost         DECIMAL(19, 5) COMMENT 'cost',
    core_price   DECIMAL(19, 5) COMMENT 'coreprice',
    super_stock  INT COMMENT 'superstock',
    vendor_stock INT COMMENT 'vendorstock',
    packs        INT COMMENT 'packs',
    stock        INT COMMENT '实际库存',
    dt           STRING COMMENT '数据日期'
) COMMENT 'PA 供应商库存表'
    PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');


CREATE EXTERNAL TABLE ods_inventorycalculation_supply_supply_config_price
(
    part_number STRING COMMENT '供应商的sku编号',
    weight      DECIMAL(19, 5) COMMENT '重量',
    price       DECIMAL(19, 5) COMMENT '价格',
    type        SMALLINT COMMENT '1-batu、2-pa、3-jinpo'
)
    PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');


CREATE EXTERNAL TABLE ods_inventorycalculation_supply_supply_stock_batu_gsp
(
    warehouse   STRING COMMENT 'Warehouse',
    part_number STRING COMMENT 'Part_Number',
    qyt         INT COMMENT 'Qty_Available_for_Sale',
    dt          STRING COMMENT '数据日期'
) PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');

CREATE EXTERNAL TABLE ods_inventorycalculation_supply_supply_stock_batu_usa
(
    dt               STRING COMMENT '数据日期',
    product_code     STRING COMMENT '产品代码',
    product_weight   STRING COMMENT '产品单重',
    product_name     STRING COMMENT '产品名称',
    usa_west_stock   INT COMMENT '美西库存',
    usa_west_transit INT COMMENT '美西在途',
    guantong_stock   INT COMMENT '冠通',
    create_time      TIMESTAMP COMMENT '创建时间'
) PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');

CREATE EXTERNAL TABLE ods_inventorycalculation_supply_supply_stock_jinbo
(
    product_code     STRING COMMENT '产品代码',
    product_weight   STRING COMMENT '产品单重',
    product_name     STRING COMMENT '产品名称',
    usa_west_stock   INT COMMENT '美西库存',
    usa_west_transit INT COMMENT '美西在途',
    guantong_stock   INT COMMENT '冠通',
    dt               STRING COMMENT '数据日期'
) PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');


CREATE EXTERNAL TABLE ods_inventorycalculation_supply_supply_stock_mrm
(
    supply_code    STRING COMMENT '供应商编码',
    supply_name    STRING COMMENT '供应商名称',
    reference_code STRING COMMENT '参考编码',
    lc             STRING,
    part_no        STRING,
    price          DECIMAL(19, 5) COMMENT '价格',
    weight         DECIMAL(19, 5) COMMENT '重量',
    inventory      INT COMMENT '库存',
    dt             DATE COMMENT '数据对号入日期'
)
    COMMENT '供应商-MRM-库存信息（导入原始数据）'
    PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');



CREATE EXTERNAL TABLE ods_inventorycalculation_supply_supply_stock_self
(
    supply_name       STRING COMMENT '供应商',
    brand1            STRING COMMENT 'Brand1',
    brand2            STRING COMMENT 'Brand2',
    lc                STRING COMMENT 'LC',
    part_no           STRING COMMENT 'Part No',
    original_part_no  STRING COMMENT 'OriginalPartNo',
    weight_unit       STRING COMMENT '重量单位',
    weight            DECIMAL(19, 5) COMMENT 'Weight',
    dim_weight        DECIMAL(19, 5) COMMENT 'DimWeight',
    ship_weight       DECIMAL(19, 5) COMMENT 'ShipWeight',
    length            INT COMMENT 'Length',
    height            INT COMMENT 'Height',
    width             INT COMMENT 'Width',
    size_unit         STRING COMMENT '尺寸单位',
    upc               STRING COMMENT 'UPC',
    stock             INT COMMENT '商品库存',
    other_stock       INT COMMENT '其他库存',
    stock_used        INT COMMENT '库存占用',
    remnant_stock     INT COMMENT '剩余库存',
    currency          STRING COMMENT '币别',
    cost_price        DECIMAL(19, 5) COMMENT '成本价',
    core              STRING COMMENT 'Core',
    active_type       STRING COMMENT '活跃类型',
    min_order_qty     SMALLINT COMMENT '最低下单量',
    sales_status      STRING COMMENT '销售状态',
    description       STRING COMMENT '描述',
    status            STRING COMMENT '状态',
    stock_update_time STRING COMMENT '库存更新时间',
    create_time       STRING COMMENT '创建时间',
    creator           STRING COMMENT '创建人',
    relationship_type STRING COMMENT '是否有对照关系',
    relationship      STRING COMMENT '关系',
    dt                STRING COMMENT '数据日期'
) PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');



CREATE EXTERNAL TABLE ods_inventorycalculation_supply_piesmanagement
(
    PIESManagementId        BIGINT COMMENT 'PIESManagementID',
    ParentAAIAID            STRING COMMENT 'ParentAAIAID',
    ParentCompany           STRING COMMENT 'ParentCompany',
    BrandOwnerAAIAID        STRING COMMENT 'BrandOwnerAAIAID',
    CurrencyCode            STRING COMMENT 'CurrencyCode',
    TechnicalContact        STRING COMMENT 'TechnicalContact',
    ContactEmail            STRING COMMENT 'ContactEmail',
    SubmissionType          STRING COMMENT 'SubmissionType',
    HazardousMaterialCode   STRING COMMENT 'HazardousMaterialCode',
    BrandAAIAID             STRING COMMENT 'BrandAAIAID',
    BrandName               STRING COMMENT 'BrandName',
    SubBrandAAIAID          STRING COMMENT 'SubBrandAAIAID',
    SubBrandLabel           STRING COMMENT 'SubBrandLabel',
    PartNumber              STRING COMMENT 'PartNumber',
    ACESApplications        STRING COMMENT 'ACESApplications',
    ContainerType           STRING COMMENT 'ContainerType',
    AAIAProductCategoryCode STRING COMMENT 'AAIAProductCategoryCode',
    MinimumOrderQuantity    INT COMMENT 'MinimumOrderQuantity',
    MinimumOrderQuantityUOM STRING COMMENT 'MinimumOrderQuantityUOM',
    PartTerminologyID       STRING COMMENT 'PartTerminologyID',
    PartTerminology         STRING COMMENT 'PartTerminology',
    PackageUOM              STRING COMMENT 'PackageUOM',
    QuantityofEaches        INT COMMENT 'QuantityofEaches',
    GTIN                    STRING COMMENT 'GTIN',
    UPC                     STRING COMMENT 'UPC',
    DimensionsUOM           STRING COMMENT 'DimensionsUOM',
    Height                  DOUBLE COMMENT 'Height',
    Width                   DOUBLE COMMENT 'Width',
    LENGTH                  DOUBLE COMMENT 'Length',
    WeightsUOM              STRING COMMENT 'WeightsUOM',
    Weight                  DOUBLE COMMENT 'Weight',
    MaintenanceType         STRING COMMENT 'MaintenanceType',
    BaseItemID              STRING COMMENT 'Base  ItemID',
    GTINQualifier           STRING COMMENT 'GTIN  Qualifier',
    ItemQuantitySize        DOUBLE COMMENT 'Item  Quantity  Size',
    ItemUOM                 STRING COMMENT 'Item_UOM',
    Qualifier               STRING COMMENT 'Qualifier',
    QuantityPerApplication  INT COMMENT 'Quantity  Per  Application',
    Qty_UOM                 STRING COMMENT 'Qty_UOM',
    ItemEffectiveDate       STRING COMMENT 'Item  Effective  Date',
    AvailableDate           STRING COMMENT 'Available  Date',
    GroupCode               STRING COMMENT 'GroupCode',
    SubGroup                STRING COMMENT 'Sub  Group',
    UNSPSC                  STRING COMMENT 'UNSPSC',
    VMRSCode                STRING COMMENT 'VMRS  Code',
    FileName                STRING COMMENT 'FileName',
    CheckStatus             SMALLINT COMMENT 'CheckStatus|0:Unverified;1: Succeeded;2: Failed',
    Reason                  STRING COMMENT 'Reason',
    SYNCStatus              SMALLINT COMMENT 'SYNCStatus|0:Succeeded;1: Failed;2: Waiting',
    CreateMan               STRING COMMENT '创建人',
    CreateDateTime          TIMESTAMP COMMENT '创建时间',
    TrMan                   STRING COMMENT '异动人',
    TrDateTime              TIMESTAMP COMMENT '异动时间',
    TrVersion               TIMESTAMP COMMENT '时间戳'
)
    COMMENT 'PIES管理表'
    PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');
