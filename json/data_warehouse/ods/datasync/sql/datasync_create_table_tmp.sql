CREATE EXTERNAL TABLE ods_datasync_systemproduct_product_tmp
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
    LengthUnit     INT COMMENT 'LengthUnit |0/1/2,cm/mm/IN',
    ShipWeight     DOUBLE COMMENT 'ShipWeight',
    DimWeight      DOUBLE COMMENT 'DimWeight',
    Weight         DOUBLE COMMENT 'Weight',
    WeightUnit     INT COMMENT 'WeightUnit |0/1,lb/kg',
    MPN            STRING COMMENT 'MPN',
    OEM            STRING COMMENT 'OEM',
    UPC            STRING COMMENT 'UPC',
    IsValid        INT COMMENT '是否有效|0/1,Disable/Enable',
    SYNCStatus     INT COMMENT 'SYNCStatus|0/1/2,Exist / None / Waiting ',
    CreateMan      STRING COMMENT '创建人',
    CreateDateTime TIMESTAMP COMMENT '创建时间',
    TrMan          STRING COMMENT '异动人',
    TrDateTime     TIMESTAMP COMMENT '异动时间',
    TrVersion      TIMESTAMP COMMENT '时间戳'
)
    COMMENT '商品表'
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');


CREATE EXTERNAL TABLE ods_datasync_systemproduct_positioninfo_tmp
(
    PositionInfoId BIGINT COMMENT 'PositionId',
    PositionReId   STRING COMMENT '位置参考Id',
    PositionName   STRING,
    IsValid        INT COMMENT '是否有效|0/1,Disable/Enable',
    Note           STRING COMMENT '备注',
    CreateMan      STRING COMMENT '创建人',
    CreateDateTime TIMESTAMP COMMENT '创建时间',
    TrMan          STRING COMMENT '异动人',
    TrDateTime     TIMESTAMP COMMENT '异动时间',
    TrVersion      TIMESTAMP COMMENT '时间戳'
)
    COMMENT '位置信息表'
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');


CREATE EXTERNAL TABLE ods_datasync_systemproduct_bundle_tmp
(
    BundleId         BIGINT COMMENT 'BundleId',
    BundleCode       STRING COMMENT 'BundleCode',
    BundleSKU        STRING COMMENT 'BundleSKU',
    BundleCategoryId BIGINT COMMENT 'BundleCategoryId',
    BrandId          BIGINT COMMENT 'BrandId',
    Qty              INT COMMENT 'Qty',
    FitmentCount     INT COMMENT 'FitmentCount',
    BundleRuleId     BIGINT COMMENT 'BundleRuleId',
    BundleStatus     SMALLINT COMMENT 'BundleStatus:0:Pending;1:Confirmed;2:Void',
    ConfirmorMan     STRING COMMENT 'ConfirmorMan',
    ConfirmDate      TIMESTAMP COMMENT 'ConfirmDate',
    BundleSource     SMALLINT COMMENT 'BundleSource(0:API;1:Custom)',
    CreateMan        STRING COMMENT '创建人',
    CreateDateTime   TIMESTAMP COMMENT '创建时间',
    TrMan            STRING COMMENT '异动人',
    TrDateTime       TIMESTAMP COMMENT '异动时间',
    TrVersion        TIMESTAMP COMMENT '时间戳'
)
    COMMENT 'Bundle'
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');



CREATE EXTERNAL TABLE ods_datasync_systemproduct_bundleproduct_tmp
(
    BundleProductId   BIGINT COMMENT 'BundleProductId',
    BundleId          BIGINT COMMENT 'BundleId',
    CategoryProductId BIGINT COMMENT '分类商品Id',
    Qty               INT COMMENT 'Qty',
    PositionInfoId    BIGINT COMMENT 'PositionId',
    CreateMan         STRING COMMENT '创建人',
    CreateDateTime    TIMESTAMP COMMENT '创建时间',
    TrMan             STRING COMMENT '异动人',
    TrDateTime        TIMESTAMP COMMENT '异动时间',
    TrVersion         TIMESTAMP COMMENT '时间戳'
)
    COMMENT 'BundleProduct'
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');



CREATE EXTERNAL TABLE ods_datasync_systemproduct_publishedgoods_tmp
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
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');



CREATE EXTERNAL TABLE ods_datasync_systemproduct_multibrandpublishedgoods_tmp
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
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');


CREATE EXTERNAL TABLE ods_datasync_goods_amazon_image_product_tmp
(
    amazon_image_product_id BIGINT COMMENT '表id',
    reference_code          STRING COMMENT '参考编码,bundle',
    file_key                STRING COMMENT 'fileKey',
    file_name               STRING COMMENT '文件名',
    image_size              BIGINT COMMENT '图片大小',
    image_width             INT COMMENT '图片宽度',
    image_height            INT COMMENT '图片高度',
    main_image              SMALLINT COMMENT '主图 , 0-不是主图, 1-是主图',
    sort                    INT COMMENT '排序',
    create_user_id          BIGINT COMMENT '创建人id',
    create_user             STRING COMMENT '创建人',
    create_time             TIMESTAMP COMMENT '创建时间',
    update_user_id          BIGINT COMMENT '异动人id',
    update_user             STRING COMMENT '异动人',
    update_time             TIMESTAMP COMMENT '异动时间'
)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');



create EXTERNAL table ods_zt_common_prohibited_categories_tmp
(
    id                  bigint comment 'id',
    platform            string comment '所属平台',
    category_third_id   bigint comment '三级分类ID',
    category_third_name string comment '三级分类名称',
    delete_flag         tinyint comment '状态 1:删除 0:正常',
    create_user_id      bigint comment '创建人id',
    update_user_id      bigint comment '异动人id',
    create_time         timestamp comment '创建时间',
    update_time         timestamp comment '修改时间',
    status              tinyint comment '状态1启用，0禁用',
    remark              string comment '备注'
) comment 'Amazon禁售类目'
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');

create EXTERNAL table ods_zt_common_prohibited_categories
(
    id                  bigint comment 'id',
    platform            string comment '所属平台',
    category_third_id   bigint comment '三级分类ID',
    category_third_name string comment '三级分类名称',
    delete_flag         tinyint comment '状态 1:删除 0:正常',
    create_user_id      bigint comment '创建人id',
    update_user_id      bigint comment '异动人id',
    create_time         timestamp comment '创建时间',
    update_time         timestamp comment '修改时间',
    status              tinyint comment '状态1启用，0禁用',
    remark              string comment '备注'
) comment 'Amazon禁售类目'
    partitioned by (hive_dt string)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');