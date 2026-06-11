CREATE EXTERNAL TABLE ods_pricefix_systemproduct_systemproduct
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



CREATE EXTERNAL TABLE ods_pricefix_listing_listing_online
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


CREATE EXTERNAL TABLE ods_pricefix_order_SalesOrder
(
    SalesOrderId                 BIGINT COMMENT 'SalesOrderId',
    OrderNo                      STRING COMMENT '订单号',
    ReferenceNo                  STRING COMMENT '参考单号',
    ClientOrderCode              STRING COMMENT '平台订单号',
    SalesRecordNumber            STRING COMMENT '销售记录流水号',
    TransactionId                STRING COMMENT '付款交易号',
    ClientUserAccount            STRING COMMENT '客户ID',
    ShopCode                     STRING COMMENT '店铺编码',
    ShopName                     STRING COMMENT '店铺名称',
    ShipService                  STRING COMMENT '平台配送服务',
    ChannelCode                  STRING COMMENT '渠道编码',
    ChannelName                  STRING COMMENT '渠道名称',
    OrderPayStatus               INT COMMENT '付款状态(0:待付款;1:已付款)',
    OrderStatus                  INT COMMENT '订单状态(0:正常;1:待审核2:作废;3:锁定;4:已完成;5:取消)',
    OrderSendStatus              INT COMMENT '订单发货状态(0:待生成;1:部分生成;2:已生成3:未全部发货4:全部发货5:妥投)',
    IsDisassembly                INT COMMENT '是否拆单(0:否;1:是)',
    TrackingNoUpStatus           INT COMMENT '跟踪号上传状态(0:未上传;1:已上传;2:上传失败)',
    OrderDate                    TIMESTAMP COMMENT '销售时间',
    OrderPayDate                 TIMESTAMP COMMENT '订单付款时间',
    HandleByTime                 TIMESTAMP COMMENT 'HandleByTime',
    MaxEstimatedDeliveryDate     TIMESTAMP COMMENT 'MaxEstimatedDeliveryDate',
    MinEstimatedDeliveryDate     TIMESTAMP COMMENT 'MinEstimatedDeliveryDate',
    ShippedOnDate                TIMESTAMP COMMENT 'ShippedOnDate',
    Currency                     STRING COMMENT '币别',
    SalesTotalPrice              DECIMAL(19, 5) COMMENT '销售金额',
    SalesFreight                 DECIMAL(19, 5) COMMENT '运费',
    TaxesFees                    DECIMAL(19, 5) COMMENT '税收费用',
    EstimateTotal                DECIMAL(19, 5) COMMENT '预估总额',
    EstimateFreight              DECIMAL(19, 5) COMMENT '预估运费',
    ConsigneeCountry             STRING COMMENT '收货人国家',
    ConsigneeProvince            STRING COMMENT '收货人省份',
    ConsigneeCity                STRING COMMENT '收货人城市',
    ConsigneeCompany             STRING COMMENT '收货人公司名称',
    ConsigneeZipCode             STRING COMMENT '收货人邮编',
    ConsigneeFirstName           STRING COMMENT '收货人FirstName',
    ConsigneeLastName            STRING COMMENT '收货人LastName',
    ConsigneeEmail               STRING COMMENT '收货人邮箱',
    ConsigneeTelephone           STRING COMMENT '收货人电话',
    ConsigneeAddress1            STRING COMMENT '收货人地址1',
    ConsigneeAddress2            STRING COMMENT '收货人地址2',
    ConsigneeAddress3            STRING COMMENT '收货人地址3',
    DeliveryCode                 STRING COMMENT '发货方式编码',
    DeliveryName                 STRING COMMENT '发货方式名称',
    SupplierCode                 STRING COMMENT '供应商编码',
    SupplierName                 STRING COMMENT '供应商名称',
    PlatformDeliveryCode         STRING COMMENT '平台发货方式编码',
    PlatformDeliveryName         STRING COMMENT '平台方式方式名称',
    SupplierPlatformStockCode    STRING COMMENT '供应商对应平台仓库编码',
    SupplierPlatformStockName    STRING COMMENT '供应商对应平台仓库名称',
    DiscountAmount               DECIMAL(19, 5) COMMENT '折扣金额',
    PaymentMethods               STRING COMMENT '平台支付方式',
    IsFollowup                   INT COMMENT '是否跟进(0:否;1:是)',
    IsCanSend                    INT COMMENT '是否可发(0:否;1:是)',
    OrderNote                    STRING COMMENT '订单备注',
    CreateMan                    STRING COMMENT '创建人',
    ProfitStatus                 INT COMMENT '利润审核状态(0:待审核;1:审核成功;2:人工审核;3:审核失败;)',
    ShouldReceivablesDailyStatus INT COMMENT '应收日结状态(0:未日结;1:已日结)',
    CreateDateTime               TIMESTAMP COMMENT '创建时间',
    TrMan                        STRING COMMENT '异动人',
    TrDateTime                   TIMESTAMP COMMENT '异动时间',
    TrVersion                    TIMESTAMP COMMENT '时间戳',
    ErrorType                    INT COMMENT '异常类型|0:无;1:商品无库存;2:发货方式异常;9:其他',
    ErrorMessage                 STRING COMMENT '异常原因',
    CustomerServiceOpinion       STRING COMMENT '客服意见',
    CustomerServiceStatus        INT COMMENT '客服状态(0:正常;1:待处理;2:已处理)',
    IsRefund                     INT COMMENT '是否退款(0:否;1:是)',
    RefundStatus                 INT COMMENT '退款状态(0:未生成;1:待审核;2:待退款;3:完结)',
    IsReturnGoods                INT COMMENT '是否退货(0:否;1:是)',
    ReturnGoodsStatus            INT COMMENT '退货状态(0:未生成;1:待审核;2:待退货;3:完结)',
    IsRetransmission             INT COMMENT '是否重发(0:否;1:是)',
    RetransmissionStatus         INT COMMENT '重发状态(0:未生成;1:待审核;2:待重发;3:完结)',
    IsExchangeGoods              INT COMMENT '是否换货(0:否;1:是)',
    ExchangeGoodsStatus          INT COMMENT '换货状态(0:未生成;1:待审核;2:待换货;3:完结)',
    IsWrongHairLeakage           INT COMMENT '是否错漏发(0:否;1:是)',
    WrongHairLeakageStatus       INT COMMENT '错漏发状态(0:未生成;1:待审核;;2:完结)',
    OrderType                    INT COMMENT '订单类型(0:销售订单;1:客服订单)',
    CustomerServiceMessage       STRING COMMENT '转客服原因',
    AccountCode                  STRING COMMENT '收款账户编码',
    AccountName                  STRING COMMENT '收款账户名称',
    OriginalOrderNo              STRING,
    IsGSP                        SMALLINT COMMENT 'GSP订单：0|否；1|是'
)
    COMMENT '销售订单表'
    PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');


CREATE EXTERNAL TABLE ods_pricefix_order_SalesOrderDetail
(
    SalesOrderDetailId BIGINT COMMENT 'SalesOrderDetailId',
    SalesOrderId       BIGINT COMMENT 'SalesOrderId',
    GoodsCode          STRING COMMENT '商品编码',
    LCGoodsCode        STRING COMMENT '货主编码',
    LineCode           STRING COMMENT 'LineCode',
    PartNumber         STRING COMMENT 'PartNumber',
    ReferenceSKU       STRING COMMENT '参考SKU',
    ClientSKU          STRING COMMENT '自定义SKU',
    SalesQty           INT COMMENT '数量',
    DismantleQty       INT COMMENT '已拆数量',
    SurplusSalesQty    INT COMMENT '剩余数量',
    SalesPrice         DECIMAL(19, 5) COMMENT '销售单价',
    Core               DECIMAL(19, 5) COMMENT 'Core',
    Freight            DECIMAL(19, 5) COMMENT '运费',
    TaxesFees          DECIMAL(19, 5) COMMENT '税收费用',
    Currency           STRING COMMENT '币别',
    GuadanCode         STRING COMMENT '挂单编码',
    ItemID             STRING COMMENT '平台 ItemID',
    SellerSKU          STRING COMMENT '渠道SKU',
    ReferenceGroupSKU  STRING COMMENT '参考组合SKU',
    GroupClientSKU     STRING COMMENT '组合产品自定义SKU',
    GroupSKUQty        INT COMMENT '组合SKU数量',
    GroupClientPrice   DECIMAL(19, 5) COMMENT '组合SKU单价',
    IsInvoice          SMALLINT COMMENT '是否生成发货单(0:否;1:是)',
    CostCurrency       STRING COMMENT '成本币别',
    SysCostPrice       DECIMAL(19, 5) COMMENT '系统成本价',
    CurrencyRate       DECIMAL(19, 5) COMMENT '汇率',
    ProductLenght      DECIMAL(19, 5) COMMENT '产品长度',
    ProductWidth       DECIMAL(19, 5) COMMENT '产品宽度',
    ProductHeight      DECIMAL(19, 5) COMMENT '产品高度',
    ExcessiveWeight    DECIMAL(19, 5) COMMENT '裁积重',
    ShipWeight         DECIMAL(19, 5) COMMENT '发货重量',
    Wey                SMALLINT COMMENT '重量单位|0:kg;1:lb',
    NetWeight          DECIMAL(19, 5) COMMENT '净重',
    Remark             STRING COMMENT '备注',
    EBayTransactionID  STRING COMMENT 'EBayTransactionID',
    ASIN               STRING COMMENT 'ASIN',
    PartNo             STRING COMMENT 'Part No',
    OriginalPartNo     STRING COMMENT 'Original PartNo',
    MasterLC           STRING COMMENT 'MasterLC',
    Brand              STRING COMMENT 'Brand',
    RelationNo         STRING COMMENT '参考编码',
    ProductSku         STRING COMMENT '线上商品编码',
    CreateMan          STRING COMMENT '创建人',
    Title              STRING COMMENT 'Title',
    CreateDateTime     TIMESTAMP COMMENT '创建时间',
    TrMan              STRING COMMENT '异动人',
    TrDateTime         TIMESTAMP COMMENT '异动时间',
    TrVersion          TIMESTAMP COMMENT '时间戳'
)
    COMMENT '销售订单明细表'
    PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');


CREATE EXTERNAL TABLE ods_pricefix_order_OnlineCodeContrast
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


CREATE EXTERNAL TABLE ods_pricefix_order_OnlineCodeContrastDetail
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


CREATE EXTERNAL TABLE ods_pricefix_supply_supply_inventory
(
    id             STRING COMMENT 'ID',
    dt             STRING COMMENT '数据日期',
    supplier_code  STRING COMMENT '供应商编码，见mysql表',
    supplier_name  STRING COMMENT '供应商名',
    warehouse      STRING COMMENT '仓库',
    brand          STRING COMMENT '品牌',
    reference_code STRING COMMENT '参考编码',
    code_on_bundle STRING COMMENT 'skuBundle表的编码',
    weight_kg      DECIMAL(19, 5) COMMENT '重量(kg)',
    inventory      INT COMMENT '库存',
    price          DECIMAL(19, 5) COMMENT '价格',
    create_time    TIMESTAMP COMMENT '创建时间',
    match_code     SMALLINT COMMENT '是否和编码表匹配上，配上为1，没匹配上为0',
    weight         DECIMAL(19, 5) COMMENT '重量',
    core_price     DECIMAL(19, 5) COMMENT 'core价格'
) COMMENT '供应商库存表'
    PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');


CREATE EXTERNAL TABLE ods_pricefix_systemproduct_multibrandsystemproduct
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


CREATE EXTERNAL TABLE ods_pricefix_systemproduct_multibrandsystemproductdetail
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



CREATE EXTERNAL TABLE ods_pricefix_systemproduct_brand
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



CREATE EXTERNAL TABLE ods_pricefix_systemproduct_systemproductcategoryproduct
(
    SystemProductCategoryProductId BIGINT COMMENT 'SystemProductCategoryProductId',
    SystemProductId                BIGINT COMMENT 'SystemProductId',
    CategoryProductId              BIGINT COMMENT '分类商品Id',
    Qty                            INT COMMENT 'Qty',
    PositionInfoId                 BIGINT COMMENT 'PositionId',
    CreateMan                      STRING COMMENT '创建人',
    CreateDateTime                 TIMESTAMP COMMENT '创建时间',
    TrMan                          STRING COMMENT '异动人',
    TrDateTime                     TIMESTAMP COMMENT '异动时间',
    TrVersion                      TIMESTAMP COMMENT '时间戳'
)
    COMMENT '系统商品Categoryproduct'
    PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');


CREATE EXTERNAL TABLE ods_pricefix_systemproduct_categoryproduct
(
    CategoryProductId BIGINT COMMENT '商品分类Id',
    CategoryFirstId   BIGINT COMMENT '一级分类ID',
    CategorySecondId  BIGINT COMMENT '二级分类ID',
    CategoryThirdId   BIGINT COMMENT '三级分类ID',
    ProductId         BIGINT COMMENT '商品Id',
    IsValid           SMALLINT COMMENT '是否有效|0/1,Disable/Enable',
    CreateMan         STRING COMMENT '创建人',
    CreateDateTime    TIMESTAMP COMMENT '创建时间',
    TrMan             STRING COMMENT '异动人',
    TrDateTime        TIMESTAMP COMMENT '异动时间',
    TrVersion         TIMESTAMP COMMENT '时间戳'
)
    COMMENT '分类商品表'
    PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');


CREATE EXTERNAL TABLE ods_pricefix_systemproduct_categorythird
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



CREATE EXTERNAL TABLE ods_pricefix_order_SalesInvoice
(
    SalesInvoiceId               BIGINT COMMENT 'SalesInvoiceId',
    SalesInvoiceNo               STRING COMMENT '发货单单号',
    ReferenceNo                  STRING COMMENT '参考单号',
    OrderNo                      STRING COMMENT '订单号',
    ClientOrderCode              STRING COMMENT '平台订单号',
    ClientUserAccount            STRING COMMENT '客户ID',
    ShippingStatus               SMALLINT COMMENT '发货状态(0:待发货;1:已发货;2:作废)',
    SalesInvoiceType             SMALLINT COMMENT '发货单类型(0:原始单;1:拆分单)',
    SynStatus                    SMALLINT COMMENT '同步状态(0:未同步;1:已同步;2:同步失败;3:同步中)',
    SynInfo                      STRING COMMENT '同步信息',
    BiilOfGoodsStatus            SMALLINT COMMENT '调货单状态(0:正常;1:已申请;2:已确认)',
    Currency                     STRING COMMENT '币别',
    CurrencyRate                 DECIMAL(19, 5) COMMENT '汇率',
    EstimateCostTotal            DECIMAL(19, 5) COMMENT '预估成本总额',
    ActualTotalFreight           DECIMAL(19, 5) COMMENT '实际运费',
    EstimateTotalFreight         DECIMAL(19, 5) COMMENT '预估运费',
    ConsigneeProvince            STRING COMMENT '收货人省份',
    BillCostTotal                DECIMAL(19, 5) COMMENT '账单成本总额',
    BillTotalFreight             DECIMAL(19, 5) COMMENT '账单运费',
    Core                         DECIMAL(19, 5) COMMENT 'Core',
    ActualCostTotal              DECIMAL(19, 5) COMMENT '实际成本总额',
    ShipTotalWeight              DECIMAL(19, 5) COMMENT '发货总重量',
    Wey                          SMALLINT COMMENT '重量单位|0:kg;1:lb',
    ConsigneeCountry             STRING COMMENT '收货人国家',
    ConsigneeCity                STRING COMMENT '收货人城市',
    ConsigneeCompany             STRING COMMENT '收货人公司名称',
    ConsigneeFirstName           STRING COMMENT '收货人FirstName',
    ConsigneeLastName            STRING COMMENT '收货人LastName',
    ConsigneeEmail               STRING COMMENT '收货人邮箱',
    ConsigneeTelephone           STRING COMMENT '收货人电话',
    ConsigneeZipCode             STRING COMMENT '收货人邮编',
    ConsigneeAddress1            STRING COMMENT '收货人地址1',
    ConsigneeAddress2            STRING COMMENT '收货人地址2',
    ConsigneeAddress3            STRING COMMENT '收货人地址3',
    DeliveryCode                 STRING COMMENT '发货方式编码',
    DeliveryName                 STRING COMMENT '发货方式名称',
    PlatformDeliveryCode         STRING COMMENT '平台发货方式编码',
    PlatformDeliveryName         STRING COMMENT '平台方式方式名称',
    SupplierDeliveryCode         STRING COMMENT '供应商发货方式编码',
    SupplierDeliveryName         STRING COMMENT '供应商发货方式名称',
    EstimateStockCode            STRING COMMENT '参考发货仓库编码',
    EstimateStockName            STRING COMMENT '参考发货仓库名称',
    ActualStockCode              STRING COMMENT '实际发货仓库编码',
    ActualStockName              STRING COMMENT '实际发货仓库名称',
    TrackingNo                   STRING COMMENT '跟踪号',
    IsGSP                        SMALLINT COMMENT 'GSP订单：0|否；1|是',
    Note                         STRING COMMENT '备注',
    CreateMan                    STRING COMMENT '创建人',
    ShouldPayDailyStatus         SMALLINT COMMENT '应付日结状态(0:未日结;1:已日结)',
    ASCANTime                    TIMESTAMP COMMENT 'ASCANTime',
    IsASCANQualified             SMALLINT COMMENT 'ASCAN是否合格0:否;1:是',
    DSCANTime                    TIMESTAMP COMMENT 'DSCANTime',
    IsDSCANQualified             SMALLINT COMMENT 'DSCAN是否合格0:否;1:是',
    ShouldReceivablesDailyStatus SMALLINT COMMENT '应收日结状态(0:未日结;1:已日结)',
    CreateDateTime               TIMESTAMP COMMENT '创建时间',
    TrMan                        STRING COMMENT '异动人',
    TrDateTime                   TIMESTAMP COMMENT '异动时间',
    TrVersion                    TIMESTAMP COMMENT '时间戳',
    InvoiceNum                   STRING COMMENT 'InvoiceNum',
    OrderNum                     STRING COMMENT 'OrderNum',
    PaPoNum                      STRING COMMENT 'PaPoNum',
    entryTime                    TIMESTAMP COMMENT 'entryTime',
    SendDateTime                 TIMESTAMP COMMENT '发货时间',
    HandleByTime                 TIMESTAMP COMMENT 'HandleByTime',
    ShopCode                     STRING COMMENT '店铺编码',
    ShopName                     STRING COMMENT '店铺名称',
    IsUnpacking                  SMALLINT COMMENT '是否拆包',
    ErrorType                    SMALLINT COMMENT '异常类型|0:无;1:商品无库存;2:获取商品库存失败;3:同步PA失败;4:发货方式异常;9:其他',
    ErrorMessage                 STRING COMMENT '异常原因',
    SupplierCode                 STRING COMMENT '供应商编码',
    SupplierName                 STRING COMMENT '供应商名称',
    OrderType                    SMALLINT COMMENT '订单类型'
)
    COMMENT '销售订单发货单表'
    PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');


CREATE EXTERNAL TABLE ods_pricefix_order_SalesInvoiceDetail
(
    SalesInvoiceDetailId BIGINT COMMENT 'SalesInvoiceDetailId',
    SalesInvoiceId       BIGINT COMMENT 'SalesInvoiceId',
    GoodsCode            STRING COMMENT '商品编码',
    LCGoodsCode          STRING COMMENT '货主编码',
    LineCode             STRING COMMENT 'LineCode',
    PartNumber           STRING COMMENT 'PartNumber',
    ShippedQty           INT COMMENT '发货数量',
    EstimatePrice        DECIMAL(19, 5) COMMENT '预估单价',
    EstimateFreight      DECIMAL(19, 5) COMMENT '预估运费',
    ActualPrice          DECIMAL(19, 5) COMMENT '实际单价',
    ActualFreight        DECIMAL(19, 5) COMMENT '实际运费',
    BillPrice            DECIMAL(19, 5) COMMENT '账单单价',
    BillFreight          DECIMAL(19, 5) COMMENT '账单运费',
    Core                 DECIMAL(19, 5) COMMENT 'Core',
    Currency             STRING COMMENT '币别',
    ClientSKU            STRING COMMENT '自定义SKU',
    GuadanCode           STRING COMMENT '挂单编码',
    ProductLenght        DECIMAL(19, 5) COMMENT '产品长度',
    ProductWidth         DECIMAL(19, 5) COMMENT '产品宽度',
    ProductHeight        DECIMAL(19, 5) COMMENT '产品高度',
    ExcessiveWeight      DECIMAL(19, 5) COMMENT '裁积重',
    ShipWeight           DECIMAL(19, 5) COMMENT '发货重量',
    Wey                  SMALLINT COMMENT '重量单位|0:kg;1:lb',
    CreateMan            STRING COMMENT '创建人',
    PartNo               STRING COMMENT 'Part No',
    OriginalPartNo       STRING COMMENT 'Original PartNo',
    MasterLC             STRING COMMENT 'MasterLC',
    Brand                STRING COMMENT 'Brand',
    RelationNo           STRING COMMENT '参考编码',
    ProductSku           STRING COMMENT '线上商品编码',
    CreateDateTime       TIMESTAMP COMMENT '创建时间',
    TrMan                STRING COMMENT '异动人',
    TrDateTime           TIMESTAMP COMMENT '异动时间',
    TrVersion            TIMESTAMP COMMENT '时间戳',
    pkgid                STRING COMMENT 'pkgid'
)
    COMMENT '销售订单发货单明细表'
    PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');


CREATE EXTERNAL TABLE ods_pricefix_order_InitialOrder
(
    InitialOrderId             BIGINT COMMENT '初始订单Id',
    InitialOrderNo             STRING COMMENT '初始订单单号',
    ReferenceNo                STRING COMMENT '参考单号',
    ClientOrderCode            STRING COMMENT '平台订单号',
    SalesRecordNumber          STRING COMMENT '销售记录流水号',
    TransactionId              STRING COMMENT '付款交易号',
    OriginalOrderNo            STRING COMMENT '原始订单单号',
    ClientUserAccount          STRING COMMENT '客户ID',
    ShopCode                   STRING COMMENT '店铺编码',
    ShopName                   STRING COMMENT '店铺名称',
    ShipService                STRING COMMENT '平台配送服务',
    OrderPayStatus             SMALLINT COMMENT '付款状态(0:待付款;1:已付款)',
    OrderStatus                SMALLINT COMMENT '订单状态(0:待审核;1:正常;2:作废;3:取消;4:已完成)',
    OrderSynStatus             SMALLINT COMMENT '同步状态(0:待同步;1:已同步;2:同步失败)',
    OrderSource                SMALLINT COMMENT '订单来源(0:原始订单;1:手动拆分;2:手工录入)',
    IsDisassembly              SMALLINT COMMENT '是否拆单(0: 否;1:是)',
    OrderDate                  TIMESTAMP COMMENT '销售时间',
    OrderPayDate               TIMESTAMP COMMENT '订单付款时间',
    HandleByTime               TIMESTAMP COMMENT 'HandleByTime',
    MaxEstimatedDeliveryDate   TIMESTAMP COMMENT 'MaxEstimatedDeliveryDate',
    MinEstimatedDeliveryDate   TIMESTAMP COMMENT 'MinEstimatedDeliveryDate',
    ShippedOnDate              TIMESTAMP COMMENT 'ShippedOnDate',
    Currency                   STRING COMMENT '币别',
    SalesTotalPrice            DECIMAL(19, 5) COMMENT '销售金额',
    SalesFreight               DECIMAL(19, 5) COMMENT '运费',
    TaxesFees                  DECIMAL(19, 5) COMMENT '税收费用',
    ConsigneeCountry           STRING COMMENT '收货人国家',
    ConsigneeProvince          STRING COMMENT '收货人省份',
    ConsigneeCity              STRING COMMENT '收货人城市',
    ConsigneeCompany           STRING COMMENT '收货人公司名称',
    ConsigneeZipCode           STRING COMMENT '收货人邮编',
    ConsigneeFirstName         STRING COMMENT '收货人FirstName',
    ConsigneeLastName          STRING COMMENT '收货人LastName',
    ConsigneeEmail             STRING COMMENT '收货人邮箱',
    ConsigneeTelephone         STRING COMMENT '收货人电话',
    ConsigneeAddress1          STRING COMMENT '收货人地址1',
    ConsigneeAddress2          STRING COMMENT '收货人地址2',
    ConsigneeAddress3          STRING COMMENT '收货人地址3',
    ShopDeliveryCode           STRING COMMENT '门店发货方式编码',
    ShopDeliveryName           STRING COMMENT '门店发货方式名称',
    DiscountAmount             DECIMAL(19, 5) COMMENT '折扣金额',
    PaymentMethods             STRING COMMENT '平台支付方式',
    PlatformOrderStatus        SMALLINT COMMENT '平台订单状态(0:正常;1:已完成;2:取消)',
    PlatformSpecifiedStockCode STRING COMMENT '平台指定仓库编码',
    OrderNote                  STRING COMMENT '订单备注',
    SellerEmail                STRING COMMENT '收款账号',
    IsGSP                      TINYINT COMMENT 'GSP订单：0|否；1|是',
    CreateMan                  STRING COMMENT '创建人',
    CreateDateTime             TIMESTAMP COMMENT '创建时间',
    TrMan                      STRING COMMENT '异动人',
    TrDateTime                 TIMESTAMP COMMENT '异动时间',
    TrVersion                  TIMESTAMP COMMENT '时间戳'
)
    COMMENT '初始订单表'
    PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');



CREATE EXTERNAL TABLE ods_pricefix_order_InitialOrderDetail
(
    InitialOrderDetailId BIGINT COMMENT '初始订单明细ID',
    InitialOrderId       BIGINT COMMENT '初始订单Id',
    ReferenceSKU         STRING COMMENT '参考SKU',
    ProductSku           STRING COMMENT '线上商品编码',
    SellerSKU            STRING COMMENT '渠道SKU',
    SalesQty             INT COMMENT '数量',
    SalesPrice           DECIMAL(19, 5) COMMENT '销售单价',
    Freight              DECIMAL(19, 5) COMMENT '运费',
    TaxesFees            DECIMAL(19, 5) COMMENT '税收费用',
    Currency             STRING COMMENT '币别',
    ItemID               STRING COMMENT '平台 ItemID',
    TransactionId        STRING COMMENT 'TransactionId(平台订单明细ID)',
    IsDisassembly        SMALLINT COMMENT '是否拆单(0: 否;1:是)',
    Remark               STRING COMMENT '备注',
    EBayTransactionID    STRING COMMENT 'EBayTransactionID',
    ASIN                 STRING COMMENT 'ASIN',
    CreateMan            STRING COMMENT '创建人',
    Title                STRING COMMENT 'Title',
    CreateDateTime       TIMESTAMP COMMENT '创建时间',
    TrMan                STRING COMMENT '异动人',
    TrDateTime           TIMESTAMP COMMENT '异动时间',
    TrVersion            TIMESTAMP COMMENT '时间戳'
)
    COMMENT '初始订单明细表'
    PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');



CREATE EXTERNAL TABLE ods_pricefix_goods_platform_fee_tmp
(
    shop                STRING COMMENT '平台店铺名',
    seller              STRING COMMENT '系统店铺名',
    deal_inter_fee_rate DECIMAL(19, 5) COMMENT '成交费用+国际费用占比',
    adv_fee_rate        DECIMAL(19, 5) COMMENT '广告费占比',
    platform_fee        DECIMAL(19, 5) COMMENT '平台费率',
    platform_name       STRING COMMENT '平台名称'
) COMMENT '平台费率表'
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS TEXTFILE
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');


CREATE EXTERNAL TABLE ods_pricefix_goods_platform_fee
(
    shop                STRING COMMENT '平台店铺名',
    seller              STRING COMMENT '系统店铺名',
    platform_code       STRING COMMENT '平台编号',
    deal_inter_fee_rate DOUBLE COMMENT '成交费用+国际费用占比',
    adv_fee_rate        DOUBLE COMMENT '广告费占比',
    platform_fee        DOUBLE COMMENT '平台费率',
    platform_name       STRING COMMENT '平台名称'
) COMMENT '平台费率表'
    PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');



CREATE EXTERNAL TABLE ods_pricefix_goods_hot_bundle_tmp
(
    bundle     STRING COMMENT 'bundle',
    base_price DECIMAL(19, 5) COMMENT 'bundle基础售价'
) COMMENT '热销商品表'
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS TEXTFILE
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');

CREATE EXTERNAL TABLE ods_pricefix_goods_hot_bundle
(
    bundle     STRING COMMENT 'bundle',
    base_price DECIMAL(19, 5) COMMENT 'bundle基础售价'
) COMMENT '热销商品表'
    PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');

CREATE EXTERNAL TABLE ods_pricefix_supply_free_freight_supplier_tmp
(
    supplier_name STRING COMMENT '供应商名称',
    brand         STRING COMMENT '品牌名称',
    freight_free  SMALLINT COMMENT '是否免运费'
) COMMENT '免运费供应商表'
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS TEXTFILE
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');

CREATE EXTERNAL TABLE ods_pricefix_supply_free_freight_supplier
(
    supplier_name STRING COMMENT '供应商名称',
    brand         STRING COMMENT '品牌名称',
    freight_free  SMALLINT COMMENT '是否免运费'
) COMMENT '免运费供应商表'
    PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');


CREATE EXTERNAL TABLE ods_pricefix_supply_new_supplier_profit_rate_tmp
(
    platform    STRING COMMENT '平台',
    supplier    STRING COMMENT '供应商',
    brand       STRING COMMENT '品牌',
    part_type   STRING COMMENT 'parttype',
    source      STRING COMMENT '来源',
    all_msg     STRING COMMENT '平台+Brand+Bundle属性',
    profit_rate DECIMAL(19, 5) COMMENT '利润率'

) COMMENT '新供应商利润率表'
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS TEXTFILE
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');


CREATE EXTERNAL TABLE ods_pricefix_supply_new_supplier_profit_rate
(
    platform    STRING COMMENT '平台',
    supplier    STRING COMMENT '供应商',
    brand       STRING COMMENT '品牌',
    part_type   STRING COMMENT 'parttype',
    source      STRING COMMENT '来源',
    all_msg     STRING COMMENT '平台+Brand+Bundle属性',
    profit_rate DECIMAL(19, 5) COMMENT '利润率'

) COMMENT '新供应商利润率表'
    PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');



CREATE EXTERNAL TABLE ods_pricefix_supply_new_supplier_profit_rate_sync
(
    platform    STRING COMMENT '平台',
    supplier    STRING COMMENT '供应商',
    brand       STRING COMMENT '品牌',
    part_type   STRING COMMENT 'parttype',
    source      STRING COMMENT '来源',
    all_msg     STRING COMMENT '平台+Brand+Bundle属性',
    profit_rate DOUBLE COMMENT '利润率'
) COMMENT '新供应商利润率表'
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');


CREATE EXTERNAL TABLE ods_pricefix_order_order_bill_detail_tmp
(
    client_ordercode    STRING COMMENT '平台订单号',
    shop_name           STRING COMMENT '店铺名',
    sku                 STRING COMMENT 'sku',
    sku_cnt             INT COMMENT '订单sku数',
    sale_cnt            INT COMMENT '销量',
    supply_name         STRING COMMENT '供应商',
    sale_date           STRING COMMENT '销售日期',
    refund_date         STRING COMMENT '退款日期',
    order_total_price   DECIMAL(19, 5) COMMENT '订单金额',
    sell_fee            DECIMAL(19, 5) COMMENT '成交费用',
    inter_fee           DECIMAL(19, 5) COMMENT '国际费用',
    pls_adv_fee         DECIMAL(19, 5) COMMENT 'PLS广告费',
    punish_fee          DECIMAL(19, 5) COMMENT '销售罚款',
    good_cost           DECIMAL(19, 5) COMMENT '商品成本',
    freight_cost        DECIMAL(19, 5) COMMENT '运费成本',
    refund_price        DECIMAL(19, 5) COMMENT '退款金额',
    refund_return_price DECIMAL(19, 5) COMMENT '成交运费+国际费用退回',
    punish_return       DECIMAL(19, 5) COMMENT '罚款退回',
    good_cost_return    DECIMAL(19, 5) COMMENT '商品成本退回',
    wrong_good_cost     DECIMAL(19, 5) COMMENT '重发错发漏发换货商品成本',
    wrong_freight_cost  DECIMAL(19, 5) COMMENT '重发错发漏发换货运费成本',
    extract_price       DECIMAL(19, 5) COMMENT '额外收款',
    extract_refund      DECIMAL(19, 5) COMMENT '额外退款',
    return_date         STRING COMMENT '退货日期',
    wrong_date          STRING COMMENT '重发错发漏发换货日期',
    extract_price_date  STRING COMMENT '额外收款日期',
    extract_refund_date STRING COMMENT '额外退款日期',
    return_reason       STRING COMMENT '退货理由'
)
    COMMENT '账单明细表'
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS TEXTFILE
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');



CREATE EXTERNAL TABLE ods_pricefix_order_order_bill_detail
(
    client_ordercode    STRING COMMENT '平台订单号',
    shop_name           STRING COMMENT '店铺名',
    sku                 STRING COMMENT 'sku',
    sku_cnt             INT COMMENT '订单sku数',
    sale_cnt            INT COMMENT '销量',
    supply_name         STRING COMMENT '供应商',
    sale_date           STRING COMMENT '销售日期',
    refund_date         STRING COMMENT '退款日期',
    order_total_price   DECIMAL(19, 5) COMMENT '订单金额',
    sell_fee            DECIMAL(19, 5) COMMENT '成交费用',
    inter_fee           DECIMAL(19, 5) COMMENT '国际费用',
    pls_adv_fee         DECIMAL(19, 5) COMMENT 'PLS广告费',
    punish_fee          DECIMAL(19, 5) COMMENT '销售罚款',
    good_cost           DECIMAL(19, 5) COMMENT '商品成本',
    freight_cost        DECIMAL(19, 5) COMMENT '运费成本',
    refund_price        DECIMAL(19, 5) COMMENT '退款金额',
    refund_return_price DECIMAL(19, 5) COMMENT '成交运费+国际费用退回',
    punish_return       DECIMAL(19, 5) COMMENT '罚款退回',
    good_cost_return    DECIMAL(19, 5) COMMENT '商品成本退回',
    wrong_good_cost     DECIMAL(19, 5) COMMENT '重发错发漏发换货商品成本',
    wrong_freight_cost  DECIMAL(19, 5) COMMENT '重发错发漏发换货运费成本',
    extract_price       DECIMAL(19, 5) COMMENT '额外收款',
    extract_refund      DECIMAL(19, 5) COMMENT '额外退款',
    return_date         STRING COMMENT '退货日期',
    wrong_date          STRING COMMENT '重发错发漏发换货日期',
    extract_price_date  STRING COMMENT '额外收款日期',
    extract_refund_date STRING COMMENT '额外退款日期',
    return_reason       STRING COMMENT '退货理由'
)
    COMMENT '账单明细表'
    PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');


CREATE EXTERNAL TABLE ods_pricefix_order_bills_ebay
(
    Transaction_creation_date           DATE COMMENT '交易创建日',
    Type                                STRING COMMENT '类型',
    Order_number                        STRING COMMENT '订单编号',
    Legacy_order_ID                     STRING COMMENT '旧订单编号',
    Buyer_username                      STRING COMMENT '买家用户名',
    Buyer_name                          STRING COMMENT '买家姓名',
    Ship_to_city                        STRING COMMENT '收货人所在县/市',
    Ship_to_province_region_state       STRING COMMENT '运送至省/地区/州',
    Ship_to_zip                         STRING COMMENT '收货人邮政编码',
    Ship_to_country                     STRING COMMENT '收货人所在国家/地区',
    Net_amount                          STRING COMMENT '净额',
    Payout_currency                     STRING COMMENT '发款货币',
    Payout_date                         STRING COMMENT '发款日期',
    Payout_ID                           STRING COMMENT '发款编号',
    Payout_method                       STRING COMMENT '收款方式',
    Payout_status                       STRING COMMENT '发款状态',
    Reason_for_hold                     STRING COMMENT '冻结原因',
    Item_ID                             STRING COMMENT '物品编号',
    Transaction_ID                      STRING COMMENT '交易编号',
    Item_title                          STRING COMMENT '物品标题',
    Custom_label                        STRING COMMENT '自定义标签',
    Quantity                            STRING COMMENT '数量',
    Item_subtotal                       STRING COMMENT '物品小计',
    Shipping_and_handling               STRING COMMENT '运费与处理费',
    Seller_collected_tax                STRING COMMENT '卖家收取的税费',
    eBay_collected_tax                  STRING COMMENT 'eBay 收取的税费',
    Final_Value_Fee_fixed               STRING COMMENT '成交费 — 固定',
    Final_Value_Fee_variable            STRING COMMENT '成交费 — 因品类而异',
    Very_high_item_not_as_described_fee STRING COMMENT '物品与描述不符 指数非常高的费用',
    Below_standard_performance_fee      STRING COMMENT '表现不合格的费用',
    International_fee                   STRING COMMENT '跨国交易费用',
    Gross_transaction_amount            STRING COMMENT '交易总金额',
    Transaction_currency                STRING COMMENT '交易货币',
    Exchange_rate                       STRING COMMENT '汇率',
    Reference_ID                        STRING COMMENT '参考编号',
    Description                         STRING COMMENT '描述',
    account_name                        STRING COMMENT '账户名称'

) COMMENT 'ebay账单表'
    PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');

CREATE EXTERNAL TABLE ods_pricefix_order_bills_amazon
(
    Transaction_creation_date DATE COMMENT '交易创建日',
    Type                      STRING COMMENT '类型',
    Order_number              STRING COMMENT '订单编号',
    goods_desc                STRING COMMENT '商品详情',
    goods_price_total         DECIMAL(19, 5) COMMENT '商品价格总额',
    promotion_back_total      DECIMAL(19, 5) COMMENT '促销返点总额',
    amazon_fee                DECIMAL(19, 5) COMMENT 'amazon所收费用',
    other_fee                 DECIMAL(19, 5) COMMENT '其他',
    total_price_usd           DECIMAL(19, 5) COMMENT '总计(USD)',
    account_name              STRING COMMENT '账户名称'
) COMMENT 'amazon账单表'
    PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');



CREATE EXTERNAL TABLE ods_pricefix_order_bills_walmart
(
    Walmart_com_Order                      STRING COMMENT '订单号',
    Walmart_com_Order_Line                 STRING COMMENT '采购订单中的特定SKU的行号，该SKU被订购',
    Walmart_com_PO                         STRING COMMENT '分配给特定采购订单的唯一编号',
    Walmart_com_PO_Line                    STRING COMMENT '采购订单行号',
    Partner_Order                          STRING COMMENT 'Partner_Order',
    Transaction_Type                       STRING COMMENT '交易类型',
    Transaction_Date_Time                  DATE COMMENT '交易时间',
    Shipped_Qty                            STRING COMMENT '运输数量',
    Partner_Item_ID                        STRING COMMENT '商品ID',
    Partner_GTIN                           STRING COMMENT '物品的GTIN（如果适用）',
    Partner_Item_name                      STRING COMMENT '伙伴商品名称。商品在沃尔玛网站上的名称',
    Product_tax_code                       STRING COMMENT '产品税号',
    Shipping_tax_code                      STRING COMMENT '运输税',
    Gift_wrap_tax_code                     STRING COMMENT 'Gift_wrap_tax_code',
    Ship_to_state                          STRING COMMENT '订单被运往的客户州',
    Ship_to_county                         STRING COMMENT '运送到国',
    County_Code                            STRING COMMENT '国家编号',
    Ship_to_city                           STRING COMMENT '运往城市。客户订单所在的城市',
    Zip_code                               STRING COMMENT '寄往邮政编码',
    shipping_method                        STRING COMMENT '运送方式',
    Total_tender_to_from_customer          STRING COMMENT '沃尔玛顾客支付的总金额',
    Payable_to_Partner_from_Sale           STRING COMMENT '支付给沃尔玛卖家的总金额（销售额减去佣金）',
    Commission_from_Sale                   STRING COMMENT '支付给沃尔玛的佣金总额',
    Commission_Rate                        STRING COMMENT '适用于您的销售订单的佣金率，由商品的合同类别决定',
    Gross_Sales_Revenue                    STRING COMMENT '支付给卖家的总商品销售额，不含配送费',
    Refunded_Retail_Sales                  STRING COMMENT '退还给沃尔玛顾客的总销售额',
    Sales_refund_for_Escalation            STRING COMMENT 'Sales_refund_for_Escalation',
    Gross_Shipping_Revenue                 STRING COMMENT '支付给卖家的配送总额',
    Gross_Shipping_Refunded                STRING COMMENT '退还给沃尔玛顾客的配送总额',
    Shipping_refund_for_Escalation         STRING COMMENT 'Shipping_refund_for_Escalation',
    Net_Shipping_Revenue                   STRING COMMENT '净运费',
    Gross_Fee_Revenue                      STRING COMMENT 'Gross_Fee_Revenue',
    Gross_Fee_Refunded                     STRING COMMENT 'Gross_Fee_Refunded',
    Fee_refund_for_Escalation              STRING COMMENT 'Fee_refund_for_Escalation',
    Net_Fee_Revenue                        STRING COMMENT 'Net_Fee_Revenue',
    Gift_Wrap_Quantity                     STRING COMMENT 'Gift_Wrap_Quantity',
    Gross_Gift_Wrap_Revenue                STRING COMMENT 'Gross_Gift_Wrap_Revenue',
    Gross_Gift_Wrap_Refunded               STRING COMMENT 'Gross_Gift_Wrap_Refunded',
    Gift_wrap_refund_for_Escalation        STRING COMMENT 'Gift_wrap_refund_for_Escalation',
    Net_Gift_Wrap_Revenue                  STRING COMMENT 'Net_Gift_Wrap_Revenue',
    Tax_on_Sales_Revenue                   STRING COMMENT 'Tax_on_Sales_Revenue',
    Tax_on_Shipping_Revenue                STRING COMMENT 'Tax_on_Shipping_Revenue',
    Tax_on_Gift_Wrap_Revenue               STRING COMMENT 'Tax_on_Gift_Wrap_Revenue',
    Tax_on_Fee_Revenue                     STRING COMMENT 'Tax_on_Fee_Revenue',
    Effective_tax_rate                     STRING COMMENT 'Effective_tax_rate',
    Tax_on_Refunded_Sales                  STRING COMMENT 'Tax_on_Refunded_Sales',
    Tax_on_Shipping_Refund                 STRING COMMENT 'Tax_on_Shipping_Refund',
    Tax_on_Gift_Wrap_Refund                STRING COMMENT 'Tax_on_Gift_Wrap_Refund',
    Tax_on_Fee_Refund                      STRING COMMENT 'Tax_on_Fee_Refund',
    Tax_on_Sales_refund_for_Escalation     STRING COMMENT 'Tax_on_Sales_refund_for_Escalation',
    Tax_on_Shipping_Refund_for_Escalation  STRING COMMENT 'Tax_on_Shipping_Refund_for_Escalation',
    Tax_on_Gift_Wrap_Refund_for_escalation STRING COMMENT 'Tax_on_Gift_Wrap_Refund_for_escalation',
    Tax_on_Fee_Refund_for_escalation       STRING COMMENT 'Tax_on_Fee_Refund_for_escalation',
    Total_NET_Tax_Collected                STRING COMMENT 'Total_NET_Tax_Collected',
    Tax_Withheld                           STRING COMMENT 'Tax_Withheld',
    Adjustment_Description                 STRING COMMENT 'Adjustment_Description',
    Adjustment_Code                        STRING COMMENT 'Adjustment_Code',
    Original_Item_price                    STRING COMMENT 'Original_Item_price',
    Original_Commission_Amount             STRING COMMENT 'Original_Commission_Amount',
    Spec_Category                          STRING COMMENT '与您的商品最匹配的入驻模板（也称完整Item Spec）类别',
    Contract_Category                      STRING COMMENT '合同类别',
    Product_Type                           STRING COMMENT '产品类型',
    Flex_Commission_Rule                   STRING COMMENT 'Flex_Commission_Rule',
    Return_Reason_Code                     STRING COMMENT 'Return_Reason_Code',
    Return_Reason_Description              STRING COMMENT 'Return_Reason_Description',
    Fee_Withheld_Flag                      STRING COMMENT 'Fee_Withheld_Flag',
    Fulfillment_Type                       STRING COMMENT '物流类型',
    Fulfillment_Details                    STRING COMMENT 'Fulfillment_Details',
    Commission_Incentive_Program           STRING COMMENT 'Commission_Incentive_Program',
    Commission_Saving                      STRING COMMENT 'Commission_Saving',
    Customer_Promo_Type                    STRING COMMENT 'Customer_Promo_Type',
    Total_Walmart_Funded_Savings           STRING COMMENT 'Total_Walmart_Funded_Savings',
    Total_Walmart_Funded_Savings_Program   STRING COMMENT 'Total_Walmart_Funded_Savings_Program',
    Item_Condition                         STRING COMMENT 'Item_Condition'
) COMMENT 'walmart账单表'
    PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');



CREATE EXTERNAL TABLE ods_pricefix_shop_shop_contrast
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