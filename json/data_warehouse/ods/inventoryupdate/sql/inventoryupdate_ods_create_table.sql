CREATE EXTERNAL TABLE ods_inventoryupdate_smart_listing_ebay
(
    id                           BIGINT COMMENT '主键id',
    item_type                    INT COMMENT '刊登单类型|0:一口价单,1:拍卖单,2:多属性单',
    currency                     STRING COMMENT '币种',
    site                         STRING COMMENT '站点',
    country                      STRING COMMENT '起运地国家',
    title                        STRING COMMENT '标题',
    sub_title                    STRING COMMENT '次标题',
    sku                          STRING COMMENT '商品sku',
    reference_code               STRING COMMENT '参考编码',
    primary_category_id          STRING COMMENT 'ebay默认分类',
    secondary_category_id        STRING COMMENT 'ebay第二分类',
    listing_type                 STRING COMMENT 'ListingTypeCodeType',
    start_price                  DECIMAL(19, 5) COMMENT '刊登价格(售价)',
    listing_duration             STRING COMMENT '在架时长',
    location                     STRING COMMENT '启运地',
    postal_code                  STRING COMMENT '起运地邮编',
    cross_border_trade           STRING COMMENT 'CrossBorderTrade',
    quantity                     BIGINT COMMENT '线上数量',
    payment_profile_id           BIGINT COMMENT '支付政策',
    shipping_profile_id          BIGINT COMMENT '发货政策',
    return_profile_id            BIGINT COMMENT '退货政策',
    weight                       DECIMAL(19, 5) COMMENT '商品重量',
    weight_unit                  STRING COMMENT '重量单位',
    condition_id                 BIGINT COMMENT '类别特征条件ID',
    condition_description        STRING COMMENT '类别特征条件描述',
    auto_pay                     INT COMMENT '买方立即支付:要求买方立即支付',
    picture_details_gallery_type INT COMMENT '橱窗图片样式|0:None,1:Featured,2:Gallery,3:Plus,4:CustomCode',
    promotional                  INT COMMENT '是否打折|0:无,1:预约打折,2:打折中',
    promotional_start_time       TIMESTAMP COMMENT '打折开始时间',
    promotional_end_time         TIMESTAMP COMMENT '打折结束时间',
    account_site_setting_id      BIGINT COMMENT '账号店铺配置ID',
    pc_account_site_template_id  BIGINT COMMENT '描述PC端模板Id',
    watermark_id                 BIGINT COMMENT '水印ID',
    smart_choose_goods_id        BIGINT COMMENT '选品Id',
    smart_goods_id               BIGINT COMMENT 'Smart商品Id',
    system_product_id            BIGINT COMMENT '系统商品Id',
    category_first_id            BIGINT COMMENT '系统一级分类ID',
    category_second_id           BIGINT COMMENT '系统二级分类ID',
    category_third_id            BIGINT COMMENT '系统三级分类ID',
    platform_id                  BIGINT COMMENT '平台ID',
    shop_id                      BIGINT COMMENT '门店ID',
    account                      STRING COMMENT 'ebay门店账号',
    brand_id                     STRING COMMENT '供应商品牌id',
    brand                        STRING COMMENT '供应商品牌名称',
    part_type                    STRING COMMENT 'PartType（类目）',
    inventory                    BIGINT COMMENT '库存',
    main_picture_url             STRING COMMENT '主图url',
    item_id                      STRING COMMENT 'ItemId,一开始为空，上架才有',
    item_url                     STRING COMMENT 'ItemUrl,一开始为空，上架才有',
    position_content             STRING COMMENT 'PositionContent',
    package_included             STRING COMMENT 'PackageIncluded',
    audit_status                 INT COMMENT '审核状态:0待审核 1通过 -1拒绝',
    audit_time                   TIMESTAMP COMMENT '审核时间',
    audit_remark                 STRING COMMENT '审核备注',
    audit_user_id                BIGINT COMMENT '审核人',
    published_status             INT COMMENT '刊登状态:0待刊登 1已刊登 2下架',
    published_time               TIMESTAMP COMMENT '刊登时间',
    recharging_time              TIMESTAMP COMMENT '下次收费时间',
    end_time                     TIMESTAMP COMMENT '下架时间',
    push_status                  INT COMMENT '推送状态:0待推送 1已推送 2推送失败',
    push_error                   STRING COMMENT '推送失败原因',
    push_time                    TIMESTAMP COMMENT '推送时间',
    create_time                  TIMESTAMP COMMENT '创建时间',
    update_time                  TIMESTAMP COMMENT '异动时间',
    create_user_id               STRING COMMENT '创建人',
    update_user_id               BIGINT COMMENT '异动人'
) COMMENT 'ebay刊登listing'
    PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');


CREATE EXTERNAL TABLE ods_inventoryupdate_smart_listing_listing_choose
(
    id                  BIGINT COMMENT 'ID',
    parent_id           BIGINT COMMENT 'A选品拆分出B、C两个选品，则B、C两个选品的parent_id为A选品的id。A选品的parent_id默认为null',
    platform_id         BIGINT COMMENT '平台ID',
    platform_name       STRING COMMENT '销售平台名称，例如：amazon',
    shop_id             BIGINT COMMENT '店铺ID。t_platform_shop.id',
    shop_name           STRING COMMENT '平台店铺名称。t_platform_shop.shop_name',
    status              SMALLINT COMMENT 'listing 状态（冗余了listing_info_amazon.status）',
    reference_code      STRING COMMENT '参考编码',
    category_third_name STRING COMMENT '三级分类名称',
    position            STRING COMMENT '位置名称',
    position_id         BIGINT COMMENT '位置ID',
    author              STRING COMMENT '选品人',
    remake              STRING COMMENT '备注，用于记录生成 listing 过程中的提示',
    delete_flag         SMALLINT COMMENT '删除标志，1 表示删除，0 表示未删除',
    create_time         TIMESTAMP COMMENT '创建时间',
    update_time         TIMESTAMP COMMENT '异动时间',
    create_user_id      BIGINT COMMENT '创建人',
    update_user_id      BIGINT COMMENT '异动人'
) COMMENT 'listing 选品信息'
    PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');