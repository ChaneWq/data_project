CREATE EXTERNAL TABLE ods_autopublishstatistics_goods_smart_goods
(
    id                     BIGINT COMMENT '主键id',
    SmartChooseGoodsId     BIGINT COMMENT '选品ID',
    PlatformId             BIGINT COMMENT '平台表ID',
    ShopId                 BIGINT COMMENT '门店表ID',
    ebayAccount            STRING COMMENT 'ebay门店账号',
    SystemProductId        BIGINT COMMENT '系统商品Id',
    SystemCategoryFirstId  BIGINT COMMENT '系统一级分类ID',
    SystemCategorySecondId BIGINT COMMENT '系统二级分类ID',
    SystemCategoryThirdId  BIGINT COMMENT '系统三级分类ID',
    Source                 SMALLINT COMMENT '来源|0:Bundle;1:ACES;2:多PartNo',
    referenceCode          STRING COMMENT 'ReferenceCode',
    sku                    STRING COMMENT '商品sku',
    title                  STRING COMMENT '标题',
    subTitle               STRING COMMENT '副标题',
    brandId                STRING COMMENT '品牌id',
    brand                  STRING COMMENT '品牌名称',
    partType               STRING COMMENT 'PartType（名称）',
    description            STRING COMMENT '商品描述',
    shortDescription       STRING COMMENT '短商品描述',
    currency               STRING COMMENT '刊登币别',
    price                  DOUBLE COMMENT '刊登价格(售价)',
    supply_price           DOUBLE COMMENT '供应商价格',
    freight                DOUBLE COMMENT '刊登运费',
    totalCost              DOUBLE COMMENT '总成本',
    ProfitType             SMALLINT COMMENT '利润类型0:利润值;1:利润率',
    ProfitMargin           DOUBLE COMMENT '利润率',
    PlatformRate           DOUBLE COMMENT '平台费率',
    inventory              BIGINT COMMENT '刊登库存',
    Length                 DOUBLE COMMENT 'Length',
    Height                 DOUBLE COMMENT 'Height',
    Width                  DOUBLE COMMENT 'Width',
    weight                 DOUBLE COMMENT '商品重量',
    SizeUnit               SMALLINT COMMENT '尺寸单位 |0/1,IN/MM',
    WeightUnit             SMALLINT COMMENT '重量单位 |0/1,LB/KG',
    PublishedStatus        SMALLINT COMMENT '刊登状态|0:待刊登;1:已刊登;2:待更新;3:下架',
    BillsStatus            SMALLINT COMMENT '单据状态|0:正常;1:异常',
    ImgStatus              SMALLINT COMMENT '图片状态',
    UpdateImgType          SMALLINT COMMENT '图片更新方式|0：自动;1:手动',
    ItemId                 STRING COMMENT 'ItemId,一开始为空，上架才有',
    item_url               STRING COMMENT '线上平台url',
    PositionContent        STRING COMMENT 'PositionContent',
    Qty                    BIGINT COMMENT 'Qty',
    PackageIncluded        STRING COMMENT 'PackageIncluded',
    PublishedType          SMALLINT COMMENT '刊登类型|0:正常刊登;1:暂存',
    PublishedDescribe      STRING COMMENT '刊登描述',
    PublishedDateTime      TIMESTAMP COMMENT '刊登时间',
    LowerShelfDateTime     TIMESTAMP COMMENT '下架时间',
    PushStatus             SMALLINT COMMENT '推送状态|0:待推送;1:更新待推送;2:已推送;3 推送失败',
    PushMan                STRING COMMENT '推送人',
    PushDateTime           TIMESTAMP COMMENT '推送时间',
    note                   STRING COMMENT '备注',
    CreateMan              STRING COMMENT '创建人',
    CreateDateTime         TIMESTAMP COMMENT '创建时间',
    TrMan                  STRING COMMENT '异动人',
    TrDateTime             TIMESTAMP COMMENT '异动时间',
    TrVersion              TIMESTAMP COMMENT '时间戳',
    STATUS                 SMALLINT COMMENT '-1-已抛弃,1-已导入、2-已计算库存与价格、3-已生成fitment、4-标题已生成、5-已进行刊登拦截、6-图片已生成、7-已生成listing待推送、8-已完成',
    errorCode              SMALLINT COMMENT '错误代码',
    ErrorReason            STRING COMMENT '异常原因'
)
    COMMENT '刊登商品'
    PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');


CREATE EXTERNAL TABLE ods_autopublishstatistics_goods_smart_choose_goods
(
    id             BIGINT COMMENT 'ID',
    platform_id    BIGINT COMMENT '平台ID',
    shop_id        BIGINT COMMENT '店铺ID',
    reference_code STRING COMMENT '参考编码',
    part_type      STRING COMMENT '产品类别',
    pricing_flag   INT COMMENT '是否定价：0未定价 1已定价 2 定价失败',
    status         INT COMMENT '刊登状态 0 待刊登, 1 刊登中, 2 已刊登, 3 刊登失败',
    create_time    TIMESTAMP COMMENT '创建时间',
    update_time    TIMESTAMP COMMENT '创建时间',
    create_by      STRING COMMENT '创建者id',
    deleted_flag   INT COMMENT '删除标记，1-删除、0-存在'
)
    COMMENT '选品信息'
    PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');


CREATE EXTERNAL TABLE ods_autopublishstatistics_listing_listing_publish_record_amazon
(
    id              BIGINT COMMENT '主键ID',
    listing_id      BIGINT COMMENT 'listing 信息ID',
    sku             STRING COMMENT '商品 sku 编码，对应 Amazon 的 Seller SKU',
    feed_id         STRING COMMENT '此步骤：https://developer-docs.amazon.com/sp-api/lang-zh_CN/docs/feeds-api-v2021-06-30-use-case-guide#step-4-create-a-feed 得到的 feedId',
    feed_error_code STRING COMMENT '刊登 Excel feed 报告的错误编码（上架成功后会置空）',
    feed_error_type STRING COMMENT '刊登 Excel feed 报告的错误类型（上架成功后会置空）',
    feed_error_msg  STRING COMMENT '刊登 Excel feed 报告的错误消息（上架成功后会置空）',
    delete_flag     SMALLINT COMMENT '删除标志，1 表示删除，0 表示未删除',
    create_time     TIMESTAMP COMMENT '创建时间，也即下载 listing 的时间',
    update_time     TIMESTAMP COMMENT '异动时间',
    create_user_id  BIGINT COMMENT '创建人',
    update_user_id  BIGINT COMMENT '异动人'
)
    COMMENT 'listing 上架记录'
    PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');

CREATE EXTERNAL TABLE ods_autopublishstatistics_listing_smart_choose_goods_price
(
    id                     BIGINT COMMENT 'ID',
    smart_choose_goods_id  BIGINT COMMENT '选品ID',
    sku                    STRING COMMENT 'SKU',
    price                  DOUBLE COMMENT '售价',
    prohibited_label       STRING COMMENT '客服禁售标签',
    high_return_rate_label STRING COMMENT '高退单率标签',
    freight                DOUBLE COMMENT '运费',
    create_time            TIMESTAMP COMMENT '创建时间',
    update_time            TIMESTAMP COMMENT '异动时间',
    create_user_id         BIGINT COMMENT '创建者id',
    update_user_id         BIGINT COMMENT '异动者id',
    deleted_flag           SMALLINT COMMENT '删除标记，1-删除、0-存在'
)
    COMMENT '选品价格'
    PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');