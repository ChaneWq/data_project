CREATE EXTERNAL TABLE ods_onlineinventoryupdate_listing_publish_listing
(
    id                STRING COMMENT '数据ID',
    platform          STRING COMMENT '平台',
    shop_name         STRING COMMENT '渠道来源',
    shop_sku          STRING COMMENT '渠道sku',
    source_shop       STRING COMMENT '原始渠道',
    source_sku        STRING COMMENT '原始sku',
    parent_sku        STRING COMMENT 'Parent SKU',
    supply_attr       STRING COMMENT '供应性质',
    bundle_components STRING COMMENT 'bundle_components',
    bundle_new        STRING COMMENT 'bundle_new',
    product_line      STRING COMMENT 'Product Line',
    brand             STRING COMMENT 'brand',
    part_type         STRING COMMENT 'part type',
    published_source  STRING COMMENT 'part type',
    data_source       STRING COMMENT '刊登来源',
    published_status  STRING COMMENT '刊登状态',
    removal_reason    STRING COMMENT '下架原因',
    collating_batch   STRING COMMENT '整理批次',
    registrant        STRING COMMENT '登记人',
    remark            STRING COMMENT '备注',
    weight            STRING,
    bundle_new_s      STRING,
    brands            STRING,
    part_type_s       STRING,
    create_time       TIMESTAMP COMMENT '创建时间',
    dt                STRING COMMENT '数据日期',
    item_id           STRING COMMENT 'itemId',
    shop_id           INT COMMENT '店铺id',
    platform_code     STRING COMMENT 'platform_code'
) PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');


CREATE EXTERNAL TABLE ods_onlineinventoryupdate_listing_listing_online
(
    id            STRING COMMENT 'id',
    dt            STRING COMMENT '数据日期',
    platform      STRING COMMENT '平台',
    platform_code STRING COMMENT '平台编码',
    shop_name     STRING COMMENT '店铺',
    sku           STRING COMMENT 'SKU',
    item_id       STRING COMMENT 'ItemID(ASIN)',
    quantity      INT COMMENT '库存量',
    sold_quantity INT COMMENT '已售数量',
    price         DECIMAL(19, 5) COMMENT 'price',
    create_time   TIMESTAMP COMMENT '创建时间',
    create_by     STRING COMMENT '创建者id',
    insert_no     INT COMMENT '插入批次号',
    publish_time  STRING COMMENT 'ebay刊登时间',
    shop_id       INT COMMENT '店铺id'
) COMMENT '在线listing表'
    PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');


CREATE EXTERNAL TABLE ods_onlineinventoryupdate_order_OnlineCodeContrast
(
    OnlineCodeContrastId BIGINT COMMENT '线上编码对照ID',
    ShopId               BIGINT COMMENT '门店ID',
    ShopCode             STRING COMMENT '门店编码',
    ShopName             STRING COMMENT '门店名称',
    ProductSku           STRING COMMENT '线上商品编码',
    IsValid              SMALLINT COMMENT '状态|0/1,禁用/启用',
    CreateMan            STRING COMMENT '创建人',
    CreateDateTime       TIMESTAMP COMMENT '创建时间',
    TrMan                STRING COMMENT '异动人',
    TrDateTime           TIMESTAMP COMMENT '异动时间',
    TrVersion            TIMESTAMP COMMENT '时间戳'
)
    COMMENT '线上编码对照表'
    PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');


CREATE EXTERNAL TABLE ods_onlineinventoryupdate_order_OnlineCodeContrastDetail
(
    OnlineCodeContrastDetailId BIGINT COMMENT '线上编码对照明细ID',
    OnlineCodeContrastId       BIGINT COMMENT '线上编码对照ID',
    GoodsId                    BIGINT COMMENT '商品ID',
    GoodsCode                  STRING COMMENT '商品编码',
    GoodsName                  STRING COMMENT '商品名称',
    RelationNo                 STRING COMMENT '参考编码',
    Qty                        INT COMMENT '数量',
    CreateMan                  STRING COMMENT '创建人',
    CreateDateTime             TIMESTAMP COMMENT '创建时间',
    TrMan                      STRING COMMENT '异动人',
    TrDateTime                 TIMESTAMP COMMENT '异动时间',
    TrVersion                  TIMESTAMP COMMENT '时间戳'
)
    COMMENT '线上编码对照明细表'
    PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');



CREATE EXTERNAL TABLE ods_onlineinventoryupdate_systemproduct_publishedgoods
(
    PublishedGoodsId   BIGINT COMMENT '刊登商品表ID',
    PlatformId         BIGINT COMMENT '平台表ID',
    ShopId             BIGINT COMMENT '门店表ID',
    SystemProductId    BIGINT COMMENT '系统商品Id',
    PublishedGoodsSKU  STRING COMMENT 'SKU',
    ItemId             STRING COMMENT 'ItemId',
    ListingSource      INT COMMENT '来源|0:Bundle;1:ACES;2:多PartNo;3:复制竞品',
    PublishedTitle     STRING COMMENT '标题',
    PublishedSubTitle  STRING COMMENT '副标题',
    PublishedCurrency  STRING COMMENT '刊登币别',
    PublishedPrice     DOUBLE COMMENT '刊登价格',
    PublishedFreight   DOUBLE COMMENT '刊登运费',
    TotalCost          DOUBLE COMMENT '总成本',
    ProfitType         SMALLINT COMMENT '利润类型0:利润值;1:利润率',
    ProfitMargin       DOUBLE COMMENT '利润率',
    PlatformRate       DOUBLE COMMENT '平台费率',
    PublishedInventory INT COMMENT '刊登库存',
    PublishedStatus    SMALLINT COMMENT '刊登状态|0:待刊登;1:已刊登;2:待更新;3:下架',
    BillsStatus        SMALLINT COMMENT '单据状态|0:正常;1:异常',
    ImgStatus          SMALLINT COMMENT '图片状态',
    UpdateImgType      SMALLINT COMMENT '图片更新方式|0：自动;1:手动',
    TitleStatus        SMALLINT COMMENT '标题状态',
    ErrorReason        STRING COMMENT '异常原因',
    PositionContent    STRING COMMENT 'PositionContent',
    Qty                INT COMMENT 'Qty',
    PackageIncluded    STRING COMMENT 'PackageIncluded',
    PublishedType      SMALLINT COMMENT '刊登类型|0:正常刊登;1:暂存',
    PublishedDescribe  STRING COMMENT '刊登描述',
    PublishedDateTime  TIMESTAMP COMMENT '刊登时间',
    LowerShelfDateTime TIMESTAMP COMMENT '下架时间',
    PushStatus         SMALLINT COMMENT '推送状态|0:待推送;1:更新待推送;2:已推送;3 推送失败',
    PushMan            STRING COMMENT '推送人',
    PushDateTime       TIMESTAMP COMMENT '推送时间',
    PublishedNote      STRING COMMENT '备注',
    CreateMan          STRING COMMENT '创建人',
    CopyItemId         STRING COMMENT '竞品复制ItemId',
    CreateDateTime     TIMESTAMP COMMENT '创建时间',
    TrMan              STRING COMMENT '异动人',
    TrDateTime         TIMESTAMP COMMENT '异动时间',
    TrVersion          TIMESTAMP COMMENT '时间戳'
)
    COMMENT '刊登商品表'
    PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');


CREATE EXTERNAL TABLE ods_onlineinventoryupdate_systemproduct_multibrandpublishedgoods
(
    MultiBrandPublishedGoodsId  BIGINT COMMENT '跨品牌刊登商品表ID',
    PlatformId                  BIGINT COMMENT '平台表ID',
    ShopId                      BIGINT COMMENT '门店表ID',
    MultiBrandSystemProductId   BIGINT COMMENT '跨品牌系统商品Id',
    MultiBrandPublishedGoodsSKU STRING COMMENT 'SKU',
    ItemId                      STRING COMMENT 'ItemId',
    OldItemId                   STRING COMMENT '原itemId',
    PublishedTitle              STRING COMMENT '标题',
    PublishedSubTitle           STRING COMMENT '副标题',
    FitmentCount                INT COMMENT 'FitmentCount',
    TotalCost                   DOUBLE COMMENT '总成本',
    ProfitType                  SMALLINT COMMENT '利润类型0:利润值;1:利润率',
    ProfitMargin                DOUBLE COMMENT '利润值/率',
    PlatformRate                DOUBLE COMMENT '平台费率',
    PublishedCurrency           STRING COMMENT '刊登币别',
    PublishedPrice              DOUBLE COMMENT '刊登价格',
    PublishedFreight            DOUBLE COMMENT '刊登运费',
    Stock                       INT COMMENT '总库存',
    PublishedInventory          INT COMMENT '刊登库存',
    BillsStatus                 SMALLINT COMMENT '单据状态|0:正常;1:异常',
    ErrorReason                 STRING COMMENT '异常原因',
    ImgStatus                   SMALLINT COMMENT '图片状态',
    UpdateImgType               SMALLINT COMMENT '图片更新方式|0：自动;1:手动',
    TitleStatus                 SMALLINT COMMENT '标题状态',
    PublishedType               SMALLINT COMMENT '刊登类型|0:正常刊登;1:暂存',
    PublishedStatus             SMALLINT COMMENT '刊登状态|0:待刊登;1:已刊登;2:待更新;3:下架',
    PushStatus                  SMALLINT COMMENT '推送状态|0:待推送;1:更新待推送;2:已推送',
    PositionContent             STRING COMMENT 'Position',
    Qty                         INT COMMENT 'Qty',
    PackageIncluded             STRING COMMENT 'PackageIncluded',
    PublishedDescribe           STRING COMMENT '刊登描述',
    PublishedDateTime           TIMESTAMP COMMENT '刊登时间',
    LowerShelfDateTime          TIMESTAMP COMMENT '下架时间',
    PushMan                     STRING COMMENT '推送人',
    PushDateTime                TIMESTAMP COMMENT '推送时间',
    PublishedNote               STRING COMMENT '备注',
    CreateMan                   STRING COMMENT '创建人',
    CreateDateTime              TIMESTAMP COMMENT '创建时间',
    TrMan                       STRING COMMENT '异动人',
    TrDateTime                  TIMESTAMP COMMENT '异动时间',
    TrVersion                   TIMESTAMP COMMENT '时间戳'
)
    COMMENT '跨品牌刊登商品表'
    PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');


CREATE EXTERNAL TABLE ods_onlineinventoryupdate_systemproduct_systemproduct
(
    SystemProductId        BIGINT COMMENT '系统商品Id',
    SystemCategoryFirstId  BIGINT COMMENT '系统一级分类ID',
    SystemCategorySecondId BIGINT COMMENT '系统二级分类ID',
    SystemCategoryThirdId  BIGINT COMMENT '系统三级分类ID',
    Source                 INT COMMENT '来源|0:Bundle;1:ACES;2:多PartNo',
    BrandId                BIGINT COMMENT '品牌Id',
    PartType               STRING COMMENT 'PartType',
    PositionInfoId         BIGINT COMMENT 'PositionId',
    ReferenceCode          STRING COMMENT '参考编码',
    ProducCode             STRING COMMENT '商品编码',
    Title                  STRING COMMENT '标题',
    SubTitle               STRING COMMENT '副标题',
    MPN                    STRING COMMENT 'MPN',
    UPC                    STRING COMMENT 'UPC',
    Stock                  BIGINT,
    Price                  STRING COMMENT '单价',
    Currency               STRING COMMENT '币别',
    Length                 STRING COMMENT 'Length',
    Height                 STRING COMMENT 'Height',
    Width                  STRING COMMENT 'Width',
    SizeUnit               INT COMMENT '尺寸单位 |0/1,IN/MM',
    Weight                 STRING COMMENT '重量',
    WeightUnit             INT COMMENT '重量单位 |0/1,LB/KG',
    ShortDescription       STRING COMMENT '短描述',
    Description            STRING COMMENT '长描述',
    SupplierCode           STRING COMMENT '供应商编码',
    SupplierName           STRING COMMENT '供应商名称',
    Freight                STRING COMMENT '运费',
    BillsStatus            INT COMMENT '单据状态(0:正常;1:异常)',
    BillsErrorReason       INT COMMENT '原因:0:无;1:无主图;2:主图尺寸不正确;3:图片尺寸不正确;4:无图片',
    TrialStaus             INT COMMENT '试算状态0:待试算;1:试算成功;2:试算失败',
    TrialReason            INT COMMENT '原因:0:无;1无对应供应商;2:无对应试算规则;3:无供应商运费标准',
    IsValid                INT COMMENT '状态|0/1,禁用/启用',
    CreateMan              STRING COMMENT '创建人',
    CreateDateTime         TIMESTAMP COMMENT '创建时间',
    TrMan                  STRING COMMENT '异动人',
    TrDateTime             TIMESTAMP COMMENT '异动时间',
    TrVersion              TIMESTAMP COMMENT '时间戳'
)
    COMMENT '系统商品表'
    PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');



CREATE EXTERNAL TABLE ods_onlineinventoryupdate_systemproduct_multibrandsystemproduct
(
    MultiBrandSystemProductId BIGINT COMMENT '多品牌系统商品Id',
    ReferenceCode             STRING COMMENT '参考编码',
    ProductCode               STRING COMMENT '商品编码',
    MultiBrandBundleId        BIGINT COMMENT 'MultiBrandBundleId',
    Title                     STRING COMMENT '标题',
    SubTitle                  STRING COMMENT '副标题',
    MPN                       STRING COMMENT 'MPN',
    UPC                       STRING COMMENT 'UPC',
    Stock                     BIGINT,
    Price                     DECIMAL(19, 5) COMMENT '单价',
    Currency                  STRING COMMENT '币别',
    Length                    DECIMAL(19, 5) COMMENT 'Length',
    Height                    DECIMAL(19, 5) COMMENT 'Height',
    Width                     DECIMAL(19, 5) COMMENT 'Width',
    SizeUnit                  SMALLINT COMMENT '尺寸单位 |0/1,IN/MM',
    Weight                    DECIMAL(19, 5) COMMENT '重量',
    WeightUnit                SMALLINT COMMENT '重量单位 |0/1,LB/KG',
    ShortDescription          STRING COMMENT '短描述',
    Description               STRING COMMENT '长描述',
    SupplierCode              STRING COMMENT '供应商编码',
    SupplierName              STRING COMMENT '供应商名称',
    Freight                   DECIMAL(19, 5) COMMENT '运费',
    BillsStatus               SMALLINT COMMENT '单据状态(0:正常;1:异常)',
    BillsErrorReason          SMALLINT COMMENT '原因:0:无;1:无主图;2:主图尺寸不正确;3:图片尺寸不正确;4:无图片;5:Fitment为空',
    TrialStaus                SMALLINT COMMENT '试算状态0:待试算;1:试算成功;2:试算失败',
    TrialReason               SMALLINT COMMENT '原因:0:无;1无对应供应商;2:无对应试算规则;3:无供应商运费标准',
    TrialTime                 TIMESTAMP COMMENT '试算时间',
    IsValid                   SMALLINT COMMENT '状态|0/1,禁用/启用',
    CreateMan                 STRING COMMENT '创建人',
    CreateDateTime            TIMESTAMP COMMENT '创建时间',
    TrMan                     STRING COMMENT '异动人',
    TrDateTime                TIMESTAMP COMMENT '异动时间',
    TrVersion                 TIMESTAMP COMMENT '时间戳'
)
    COMMENT '多品牌系统商品表'
    PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');


CREATE EXTERNAL TABLE ods_onlineinventoryupdate_systemproduct_multibrandsystemproductdetail
(
    MultiBrandSystemProductDetailId BIGINT COMMENT 'MultiBrandSystemProductDetailId',
    MultiBrandSystemProductId       BIGINT COMMENT 'MultiBrandSystemProductId',
    CategoryProductId               BIGINT COMMENT '分类商品Id',
    SystemCategoryFirstId           BIGINT COMMENT '系统一级分类ID',
    SystemCategorySecondId          BIGINT COMMENT '系统二级分类ID',
    SystemCategoryThirdId           BIGINT COMMENT '系统三级分类ID',
    BrandId                         BIGINT COMMENT 'BrandId',
    SubBrandId                      BIGINT COMMENT '子品牌Id',
    ProductId                       BIGINT COMMENT '商品Id',
    Qty                             INT COMMENT 'Qty',
    PositionInfoId                  BIGINT COMMENT 'PositionId',
    CreateMan                       STRING COMMENT '创建人',
    CreateDateTime                  TIMESTAMP COMMENT '创建时间',
    TrMan                           STRING COMMENT '异动人',
    TrDateTime                      TIMESTAMP COMMENT '异动时间',
    TrVersion                       TIMESTAMP COMMENT '时间戳'
)
    COMMENT '多品牌系统商品子表'
    PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');


CREATE EXTERNAL TABLE ods_onlineinventoryupdate_systemproduct_multibrandbundleproduct
(
    MultiBrandBundleProductId BIGINT COMMENT 'MultiBrandBundleProductId',
    MultiBrandBundleId        BIGINT COMMENT 'MultiBrandBundleId',
    CategoryProductId         BIGINT COMMENT '分类商品Id',
    CategoryThirdId           BIGINT COMMENT '三级分类ID',
    BrandId                   BIGINT COMMENT 'BrandId',
    SubBrandId                BIGINT COMMENT '子品牌Id',
    ProductId                 BIGINT COMMENT '商品Id',
    Qty                       INT COMMENT 'Qty',
    PositionInfoId            BIGINT COMMENT 'PositionId',
    CreateMan                 STRING COMMENT '创建人',
    CreateDateTime            TIMESTAMP COMMENT '创建时间',
    TrMan                     STRING COMMENT '异动人',
    TrDateTime                TIMESTAMP COMMENT '异动时间',
    TrVersion                 TIMESTAMP COMMENT '时间戳'
)
    COMMENT 'MultiBrandBundleProduct'
    PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');


CREATE EXTERNAL TABLE ods_onlineinventoryupdate_systemproduct_categorythird
(
    CategoryThirdId   BIGINT COMMENT '三级分类ID',
    CategorySecondId  BIGINT COMMENT '二级分类ID',
    CategoryFirstId   BIGINT COMMENT '一级分类ID',
    CategoryThirdReId STRING COMMENT '分类参考Id',
    CategoryThirdCode STRING COMMENT '分类编码',
    CategoryThirdName STRING,
    Sources           SMALLINT COMMENT '来源|0/1,PCdb/Custom',
    IsValid           SMALLINT COMMENT '状态|0/1,Disable/Enable',
    Note              STRING COMMENT '备注',
    CreateMan         STRING COMMENT '创建人',
    CreateDateTime    TIMESTAMP COMMENT '创建时间',
    TrMan             STRING COMMENT '异动人',
    TrDateTime        TIMESTAMP COMMENT '异动时间',
    TrVersion         TIMESTAMP COMMENT '时间戳'
)
    COMMENT '三级分类表'
    PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');

CREATE EXTERNAL TABLE ods_onlineinventoryupdate_supply_Supplier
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


CREATE EXTERNAL TABLE ods_onlineinventoryupdate_supply_SupplierGoods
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

CREATE EXTERNAL TABLE ods_onlineinventoryupdate_supply_sku_match_code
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



CREATE EXTERNAL TABLE ods_onlineinventoryupdate_supply_supply_stock_pa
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


CREATE EXTERNAL TABLE ods_onlineinventoryupdate_supply_supply_config_price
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


CREATE EXTERNAL TABLE ods_onlineinventoryupdate_supply_supply_stock_batu_gsp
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

CREATE EXTERNAL TABLE ods_onlineinventoryupdate_supply_supply_stock_batu_usa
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

CREATE EXTERNAL TABLE ods_onlineinventoryupdate_supply_supply_stock_jinbo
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


CREATE EXTERNAL TABLE ods_onlineinventoryupdate_supply_supply_stock_mrm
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



CREATE EXTERNAL TABLE ods_onlineinventoryupdate_supply_supply_stock_self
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



CREATE EXTERNAL TABLE ods_onlineinventoryupdate_supply_piesmanagement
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



CREATE EXTERNAL TABLE ods_onlineinventoryupdate_shop_t_platform_shop
(
    id                       INT COMMENT '店铺id',
    platform_code            STRING COMMENT '平台编号',
    platform_name            STRING COMMENT '平台名称',
    shop_code                STRING COMMENT '店铺编号',
    shop_name                STRING COMMENT '店铺名称',
    shop_name_alias          STRING COMMENT '店铺别名',
    max_online_stock         INT COMMENT '最大在线库存',
    inventory_id             STRING COMMENT '线上仓库id',
    create_time              TIMESTAMP COMMENT '创建时间',
    update_time              TIMESTAMP COMMENT '更新时间',
    image_url                STRING COMMENT '图片域名',
    preposition              STRING COMMENT '介词(适配词)',
    daily_publication_volume INT COMMENT '日刊登量',
    brand_name               STRING COMMENT '品牌名称',
    api_url                  STRING,
    sku_chain_id             BIGINT COMMENT '店铺sku规则生成规则引擎规则id',
    sku_code                 STRING COMMENT '店铺sku代码缩写',
    create_user_id           INT COMMENT '创建人id',
    update_user_id           INT COMMENT '异动人id',
    delete_flag              INT COMMENT '状态 0:正常, 1:失效',
    daily_start_time         STRING COMMENT '每日开始时间',
    status                   STRING COMMENT '1=启用，2=禁用，3=可自动刊登'
) PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');


CREATE EXTERNAL TABLE ods_onlineinventoryupdate_systemproduct_brand
(
    BrandId        BIGINT COMMENT '品牌Id',
    BrandReId      STRING COMMENT '品牌参考Id',
    BrandName      STRING COMMENT '品牌名称',
    ImageUrl       STRING COMMENT '图片地址',
    ParentId       STRING COMMENT '公司Id',
    ParentCompany  STRING COMMENT '父级公司',
    IsValid        SMALLINT COMMENT '是否有效|0/1,Disable/Enable',
    Note           STRING,
    CreateMan      STRING COMMENT '创建人',
    CreateDateTime TIMESTAMP COMMENT '创建时间',
    TrMan          STRING COMMENT '异动人',
    TrDateTime     TIMESTAMP COMMENT '异动时间',
    TrVersion      TIMESTAMP COMMENT '时间戳'
)
    COMMENT '系统商品品牌表'
    PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');


CREATE EXTERNAL TABLE ods_onlineinventoryupdate_shop_shop_contrast
(
    id               INT COMMENT 'id',
    platform_name    STRING COMMENT '平台名称',
    platform_code    STRING COMMENT '平台编号',
    platform_shop_id INT COMMENT '中台店铺id',
    goods_shop_id    INT COMMENT '商品系统店铺id',
    goods_shop_code  STRING COMMENT '商品系统店铺code',
    goods_shop_name  STRING COMMENT '商品系统店铺名称',
    amazon_shop_id   INT COMMENT 'amazon_publish店铺id',
    amazon_shop_code STRING COMMENT 'amazon_publish店铺code',
    amazon_shop_name STRING COMMENT 'amazon_publish店铺名称',
    ebay_shop_id     INT COMMENT 'ebay_publish店铺id',
    ebay_shop_code   STRING COMMENT 'ebay_publish店铺code',
    ebay_shop_name   STRING COMMENT 'ebay_publish店铺名称',
    ops_shop_id      INT COMMENT 'ops_publish店铺id',
    ops_shop_code    STRING COMMENT 'ops_publish店铺code',
    ops_shop_name    STRING COMMENT 'ops_publish店铺名称'
) COMMENT '平台店铺对照表'
    PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');


create external table ods_ck_gzqp_supply_stock_import
(
    ops_supply_code String comment '供应商编码',
    ops_supply_name String comment '供应商编码',
    supply_code     String comment '供应商编码',
    supply_name     String comment '供应商名称',
    lc              String,
    part_no         String,
    price           Decimal(18, 3) comment '价格USD',
    weight          Decimal(18, 3) comment '重量lb',
    stock           bigint comment '库存',
    dt              Date comment '数据对号入日期'
) COMMENT '新商品库存表2025-01-07'
    PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');