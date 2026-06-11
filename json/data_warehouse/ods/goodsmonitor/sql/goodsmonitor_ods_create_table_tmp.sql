CREATE EXTERNAL TABLE ods_goodsmonitor_systemproduct_categoryfirst_tmp
(
    CategoryFirstId   BIGINT COMMENT '一级分类ID',
    CategoryFirstReId STRING COMMENT '分类参考Id',
    CategoryFirstCode STRING COMMENT '分类编码',
    CategoryFirstName STRING,
    Sources           SMALLINT COMMENT '来源|0/1,PCdb/Custom',
    IsValid           SMALLINT COMMENT '状态|0/1,Disable/Enable',
    Note              STRING COMMENT '备注',
    CreateMan         STRING COMMENT '创建人',
    CreateDateTime    TIMESTAMP COMMENT '创建时间',
    TrMan             STRING COMMENT '异动人',
    TrDateTime        TIMESTAMP COMMENT '异动时间',
    TrVersion         TIMESTAMP COMMENT '时间戳'
)
    COMMENT '一级分类表'
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');

CREATE EXTERNAL TABLE ods_goodsmonitor_systemproduct_categorysecond_tmp
(
    CategorySecondId   BIGINT COMMENT '二级分类ID',
    CategoryFirstId    BIGINT COMMENT '一级分类ID',
    CategorySecondReId STRING COMMENT '分类参考Id',
    CategorySecondCode STRING COMMENT '分类编码',
    CategorySecondName STRING,
    Sources            SMALLINT COMMENT '来源|0/1,PCdb/Custom',
    IsValid            SMALLINT COMMENT '状态|0/1,Disable/Enable',
    Note               STRING COMMENT '备注',
    CreateMan          STRING COMMENT '创建人',
    CreateDateTime     TIMESTAMP COMMENT '创建时间',
    TrMan              STRING COMMENT '异动人',
    TrDateTime         TIMESTAMP COMMENT '异动时间',
    TrVersion          TIMESTAMP COMMENT '时间戳'
)
    COMMENT '二级分类表'
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');

CREATE EXTERNAL TABLE ods_goodsmonitor_order_ops_Shop_tmp
(
    ShopId                    BIGINT COMMENT 'ShopId',
    ShopCode                  STRING COMMENT '门店编码',
    ShopName                  STRING COMMENT '门店名称',
    IsValid                   SMALLINT COMMENT '状态(0:否;1:是)',
    OrderEarlyWarningAging    INT COMMENT '订单预警时效',
    ShipEarlyWarningAging     INT COMMENT '发货预警时效',
    RefundConfirmWarningAging INT COMMENT '退款确认预警时效',
    PlatformOrderTime         TIMESTAMP COMMENT '平台下单时间',
    WarningTime               TIMESTAMP COMMENT '截单预警时间',
    OrderSource               SMALLINT COMMENT '订单来源:0:赛盒;1:NBP',
    TrackingNoPush            SMALLINT COMMENT '跟踪号推送|0:手动推送;1:自动推送',
    ShipSynEarlyWarningAging  INT COMMENT '发货同步预警时效',
    PlatformName              STRING COMMENT '平台名称',
    PlatformCode              STRING COMMENT '平台编码',
    Country                   STRING COMMENT '发货地(国家)',
    Note                      STRING COMMENT '备注',
    CreateMan                 STRING COMMENT '创建人',
    ProfitAuditStatus         SMALLINT COMMENT '启用利润审核(0:未启用;1:已启用;)',
    CreateDateTime            TIMESTAMP COMMENT '创建时间',
    TrMan                     STRING COMMENT '异动人',
    TrDateTime                TIMESTAMP COMMENT '异动时间',
    TrVersion                 TIMESTAMP COMMENT '时间戳',
    AccountCode               STRING COMMENT '收款账户编码',
    AccountName               STRING COMMENT '收款账户名称'
)
    COMMENT 'ops门店表'
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');



CREATE EXTERNAL TABLE ods_goodsmonitor_goods_sku_bundle_tmp
(
    dt                STRING,
    item_id           STRING COMMENT 'itemId',
    platform          STRING,
    shop_name         STRING,
    shop_sku          STRING,
    source_shop       STRING,
    source_sku        STRING,
    parent_sku        STRING,
    supply_attr       STRING,
    bundle_components STRING,
    bundle_new        STRING,
    product_line      STRING,
    brand             STRING,
    part_type         STRING,
    published_source  STRING,
    data_source       STRING,
    published_status  STRING,
    removal_reason    STRING,
    collating_batch   STRING,
    registrant        STRING,
    remark            STRING,
    weight            STRING,
    bundle_new_s      STRING,
    brands            STRING,
    part_type_s       STRING,
    create_time       STRING,
    shop_id           BIGINT COMMENT '店铺id',
    platform_code     STRING COMMENT '平台编号'
) COMMENT 'sku_bundle'
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');


CREATE EXTERNAL TABLE ods_goodsmonitor_order_RefundOrder_tmp
(
    RefundOrderId                BIGINT COMMENT '退款主表ID',
    RefundOrderNo                STRING COMMENT '退款单号',
    SalesOrderNo                 STRING COMMENT '销售订单号',
    ClientOrderCode              STRING COMMENT '平台订单号',
    SalesInvoiceNo               STRING COMMENT '发货单单号',
    ReferenceNo                  STRING COMMENT '参考单号',
    ClientUserAccount            STRING COMMENT '客户ID',
    ShopCode                     STRING COMMENT '店铺编码',
    ShopName                     STRING COMMENT '店铺名称',
    BillStatus                   INT COMMENT '单据状态(0:正常;1:作废;2:完结)',
    CancelStatus                 INT COMMENT '取消状态|0:未取消;1:已取消',
    SupplierName                 STRING COMMENT '供应商名称',
    SupplierCode                 STRING COMMENT '供应商编码',
    RefundType                   INT COMMENT '退款类型(0:普通退款;1:重发退款;2:换货退款;3:错发退款;4:争议退款;5:其他)',
    RefundCategory               INT COMMENT '退款类别(0:全额退款;1:部分退款;2:尾款退款)',
    RefundType3                  INT COMMENT '退款性质(0:售中退款;1:售后退款)',
    RefundStatus                 INT COMMENT '退款状态(0:待退款;1:已退款)',
    RefundReason                 STRING COMMENT '退款原因',
    CheckStatus                  INT COMMENT '审核状态|0/1/2,待审核/已审核/退回',
    CheckOpinion                 STRING COMMENT '审核意见',
    CheckMan                     STRING COMMENT '审核人',
    CheckDateTime                TIMESTAMP COMMENT '审核时间',
    RefundAmount                 DOUBLE COMMENT '退款金额',
    FinalValueFee                DOUBLE COMMENT '成交费',
    GoodsAmount                  DOUBLE COMMENT '商品金额',
    OtherAmount                  DOUBLE COMMENT '退回运费',
    SalesTax                     DOUBLE COMMENT '税费',
    Freight                      DOUBLE COMMENT '运费',
    Currency                     STRING COMMENT '币别',
    RefundMode                   INT COMMENT '退款方式(0:线下退款;1:Eaby退款)',
    RefundAccountCode            STRING COMMENT '退款账号编码',
    RefundAccount                STRING COMMENT '退款账号',
    CustomerAccount              STRING COMMENT '客户账号',
    RefundTransactionNO          STRING COMMENT '退款交易号',
    EbayDailyStatus              INT COMMENT 'ebay日结状态(0:未日结;1:已日结,2:失败',
    GenerateComplaintStatus      INT COMMENT '生成投诉单状态(0:未生成;1:已生成)',
    Remark                       STRING COMMENT '备注',
    OriginalOrderNo              STRING,
    CancelReason                 STRING,
    CancelId                     STRING,
    CreateMan                    STRING COMMENT '创建人',
    ShouldReceivablesDailyStatus INT COMMENT '应收日结状态(0:未日结;1:已日结)',
    CreateDateTime               TIMESTAMP COMMENT '创建时间',
    TrMan                        STRING COMMENT '异动人',
    TrDateTime                   TIMESTAMP COMMENT '异动时间',
    RefundMatter                 STRING COMMENT '退款理由',
    ResponsibleParty             INT COMMENT '责任方(0:无;1:仓库承担;2:物流商承担;3:客户承担;4:门店承担)'
)
    COMMENT '退款表'
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');



CREATE EXTERNAL TABLE ods_goodsmonitor_order_ReturnOrder_tmp
(
    ReturnOrderId               BIGINT COMMENT 'ReturnOrderId',
    ReturnOrderNo               STRING COMMENT '退货单号',
    SalesOrderNo                STRING COMMENT '销售订单号',
    ClientOrderCode             STRING COMMENT '平台订单号',
    SalesInvoiceNo              STRING COMMENT '发货单单号',
    ClientUserAccount           STRING COMMENT '客户ID',
    ShopCode                    STRING COMMENT '店铺编码',
    ShopName                    STRING COMMENT '店铺名称',
    ReturnBillStatus            INT COMMENT '单据状态(0:正常;1:作废;2:完结)',
    SupplierName                STRING COMMENT '供应商名称',
    SupplierCode                STRING COMMENT '供应商编码',
    ReturnOrderStatus           INT COMMENT '退货单状态(0:待退货;1:已退货)',
    ReturnOrderType             INT COMMENT '退货类型(0:虚拟退货;1:普通退货;2:争议退货;3:重发退货;4:换发退货)',
    ReturnAuditingStatus        INT COMMENT '审核状态(0:待审核;1:已审核;2:退回)',
    ReturnReason                STRING COMMENT '退货原因',
    ReturnTrackingNumber        STRING COMMENT '退回跟踪号',
    TrackingNumberUpDateTime    TIMESTAMP COMMENT '跟踪号上传时间',
    ReturnApplicationNum        STRING COMMENT '退货申请号',
    ReturnApplicationConfirmNum STRING COMMENT '退货申请确认号',
    ReturnAuditingOpinion       STRING COMMENT '审核意见',
    ReturnAuditingDateTime      TIMESTAMP COMMENT '审核时间',
    ReturnAuditingMan           STRING COMMENT '审核人',
    ReturnStockCode             STRING COMMENT '退回仓库编码',
    ReturnStockName             STRING COMMENT '退回仓库名称',
    RecipientName               STRING COMMENT '收件人姓名',
    PostCode                    STRING COMMENT '收件人邮编',
    ReturnsAddress              STRING COMMENT '退货地址',
    StockHandleStatus           INT COMMENT '仓库处理状态(0:待收货;1:已收货)',
    ReturnFreightBear           INT COMMENT '运费承担方(0:无;1:门店承担;2:仓库承担;3:客户承担)',
    ReturnFreight               DOUBLE COMMENT '运费',
    Currency                    STRING COMMENT '币别',
    TransferStockName           STRING COMMENT '中转仓库名称',
    TransferTrackingNumber      STRING COMMENT '中转跟踪号',
    ArriveTransferDateTime      TIMESTAMP COMMENT '到达中转仓时间',
    SupplierReturnRulesId       BIGINT COMMENT '供应商退货规则ID',
    IsReturnLabel               INT COMMENT '是否需要ReturnLabel(0:不需要;1:需求)',
    Note                        STRING COMMENT '备注',
    CreateMan                   STRING COMMENT '创建人',
    ReturnMatter                STRING COMMENT '退货理由',
    ShouldPayDailyStatus        INT COMMENT '应付日结状态(0:未日结;1:已日结)',
    SignForStatus               INT COMMENT '签收状态(0:正常签收;1:异常签收)',
    ExceptionsReasonCode        STRING COMMENT '异常原因编码',
    SignForNote                 STRING COMMENT '签收备注',
    ExceptionsReasonName        STRING COMMENT '异常原因名称',
    CreateDateTime              TIMESTAMP COMMENT '创建时间',
    TrMan                       STRING COMMENT '异动人',
    TrDateTime                  TIMESTAMP COMMENT '异动时间',
    TrVersion                   TIMESTAMP COMMENT '时间戳'
)
    COMMENT '退货订单'
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');


CREATE EXTERNAL TABLE ods_goodsmonitor_systemproduct_multibrandbundleproduct_tmp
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
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');


CREATE EXTERNAL TABLE ods_goodsmonitor_systemproduct_multibrandbundle_tmp
(
    MultiBrandBundleId     BIGINT COMMENT 'MultiBrandBundleId',
    MultiBrandBundleRuleId BIGINT COMMENT 'MultiBrandBundleRuleId',
    BundleCode             STRING COMMENT 'BundleCode',
    BundleSKU              STRING COMMENT 'BundleSKU',
    BundleCategoryId       BIGINT COMMENT 'BundleCategoryId',
    Qty                    INT COMMENT 'Qty',
    FitmentCount           INT COMMENT 'FitmentCount',
    BundleStatus           SMALLINT COMMENT 'BundleStatus:0:Pending;1:Confirmed;2:Void',
    BundleSource           SMALLINT COMMENT 'BundleSource(0:API)',
    ConfirmorMan           STRING COMMENT 'ConfirmorMan',
    ConfirmDate            TIMESTAMP COMMENT 'ConfirmDate',
    CreateMan              STRING COMMENT '创建人',
    CreateDateTime         TIMESTAMP COMMENT '创建时间',
    TrMan                  STRING COMMENT '异动人',
    TrDateTime             TIMESTAMP COMMENT '异动时间',
    TrVersion              TIMESTAMP COMMENT '时间戳'
)
    COMMENT 'MultiBrandBundle'
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');