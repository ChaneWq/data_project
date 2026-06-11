CREATE EXTERNAL TABLE ods_listingmonitoramazon_listing_t_platform_category_amazon
(
    id             BIGINT COMMENT '主键ID',
    node_id        STRING COMMENT '平台分类ID',
    node_path      STRING COMMENT '平台分类',
    query          STRING COMMENT 'item_type来源，即从此字段拆分得item_type',
    item_type      STRING COMMENT 'item_type',
    create_user_id INT COMMENT '创建人id',
    update_user_id INT COMMENT '异动人id',
    create_time    TIMESTAMP COMMENT '创建时间',
    update_time    TIMESTAMP COMMENT '更新时间'
)
    COMMENT '平台（亚马逊）分类'
    PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');


CREATE EXTERNAL TABLE ods_listingmonitoramazon_listing_t_platform_category_amazon_contrast
(
    id                          BIGINT COMMENT '主键ID',
    category_third_id           STRING COMMENT '系统三级分类ID',
    category_first_name         STRING COMMENT '系统一级分类名称',
    category_second_name        STRING COMMENT '系统二级分类名称',
    category_third_name         STRING COMMENT '系统三级分类名称',
    item_type_src               STRING COMMENT 'item_type来源，即从此字段拆分得item_type',
    item_type                   STRING COMMENT 'item_type',
    feed_product_type           STRING,
    contains_liquid_contents    STRING,
    is_expiration_dated_product STRING,
    delete_flag                 INT COMMENT '状态 0:正常, 1:失效',
    create_user_id              INT COMMENT '创建人id',
    update_user_id              INT COMMENT '异动人id',
    create_time                 TIMESTAMP COMMENT '创建时间',
    update_time                 TIMESTAMP COMMENT '更新时间'
)
    COMMENT '平台（亚马逊）分类与系统类目对照'
    PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');


CREATE EXTERNAL TABLE ods_listingmonitoramazon_listing_listing_info_amazon
(
    id                  BIGINT COMMENT '主键ID',
    listing_choose_id   BIGINT COMMENT '选品信息ID',
    system_product_id   BIGINT COMMENT '系统商品信息ID',
    platform_name       STRING COMMENT '平台名称',
    shop_code           STRING COMMENT '店铺编号',
    shop_name           STRING COMMENT '平台店铺名（卖家账号，例如：automotive-headlight-us）',
    sku                 STRING COMMENT '商品 sku 编码，对应 Amazon 的 Seller SKU',
    status              SMALLINT COMMENT 'listing 状态，1：初始化(listing各项数据构建中)，2：待审核(listing构建完成)，3：审核驳回(listing存在问题)，4：待上架(listing审核通过)，5：上架中(资料正在上传Amazon)，6：已上架(资料成功上传Amazon)，7：在售(资料上传Amazon完成，且在Amazon的状态为:BUYABLE)，8：不可售（例如Amazon 的 DISCOVERABLE 状态），9：下架，10：禁售',
    amazon_status       STRING COMMENT '亚马逊商品状态（BUYABLE,DISCOVERABLE）',
    quantity            INT COMMENT '库存（上架库存），如果第一次提交产品信息时留空，该产品将显示为“缺货”。',
    real_stock          INT COMMENT '真实库存（通过库存计算得来）',
    price               DECIMAL(19, 5) COMMENT '刊登价格(售价)',
    item_type           STRING COMMENT '产品类目标识，三级分类对应的平台分类',
    item_type_name      STRING COMMENT '三级分类名称',
    item_type_path      STRING COMMENT '三级分类对应的平台分类路径',
    title               STRING COMMENT '产品的简短标题。这将以粗体显示在产品页面和浏览器窗口的标题栏中。对应 Amazon 的 Product Name',
    brand_name          STRING COMMENT '平台店铺品牌名称，即 t_platform_shop.brandName',
    site                STRING COMMENT '站点',
    country             STRING COMMENT '国家代码，如中国：CN，美国：US，',
    parent_sku          STRING COMMENT '父商品 sku 编码，用于变体属性',
    variation_type      SMALLINT COMMENT '变体类型，1：单变体，2：多变提',
    variation_img       STRING COMMENT '变体图片（地址）',
    asin                STRING COMMENT '商品的亚马逊标准识别码 （ASIN）',
    currency            STRING COMMENT '刊登价格使用的币种代码，如人民币：CNY，美元：USD',
    number_of_items     INT COMMENT 'listing 里的商品数量',
    number_of_boxes     INT COMMENT '包裹的数量，listing 打包后有几个包裹。',
    fulfillment_latency INT COMMENT '下单后多少天内开始履约，默认为：2',
    marketplace_id      STRING COMMENT '市场ID。市场标识符。标识商品的亚马逊商城。',
    offer_type          STRING COMMENT '商品的选件类型：["B2C","B2B"]',
    product_type        STRING COMMENT '产品类型标识，对应《可刊登的产品变体类型信息》表里有字段',
    product_id_type     STRING COMMENT '在“product_id”字段中输入的标准、唯一标识符的类型。如果提供了Product ID，这是必填字段。可选值为：UPC、EAN',
    product_id          STRING COMMENT '唯一标识产品的标准字母数字字符串。这可以是GCID(16个字母数字字符)，UPC或EAN。如果提供了product_id_type，这是必填字段。',
    manufacturer        STRING COMMENT '产品制造商，其实就是卖家店铺品牌名称',
    part_number         STRING COMMENT '制造商零件编号，目前是同sku编号',
    condition_type      STRING COMMENT '新旧程度，默认New，可选值（Used; Like New、Used; Very Good、Used; Good、Used; Acceptable、Collectible; Like New、Collectible; Very Good、Collectible; Good、Collectible; Acceptable、New）',
    condition_note      STRING COMMENT '新旧程度说明',
    warrant_description STRING COMMENT '保证描述：默认 12 month',
    list_price          DECIMAL(19, 5) COMMENT '划线价格，建议零售价',
    update_delete       STRING COMMENT '更新删除',
    fit_type            STRING COMMENT '适合类型',
    search_terms        STRING COMMENT '检索关键词',
    shelf_time          TIMESTAMP COMMENT '上架时间',
    shelved_time        TIMESTAMP COMMENT '下架时间',
    remake              STRING COMMENT '备注，可用于记录生成listing过程中发生异常信息',
    delete_flag         SMALLINT COMMENT '删除标志，1 表示删除，0 表示未删除',
    create_time         TIMESTAMP COMMENT '创建时间',
    update_time         TIMESTAMP COMMENT '异动时间',
    create_user_id      BIGINT COMMENT '创建人',
    update_user_id      BIGINT COMMENT '异动人'
)
    COMMENT 'Amazon listing 信息'
    PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');


CREATE EXTERNAL TABLE ods_listingmonitoramazon_listing_listing_image
(
    id                BIGINT COMMENT '主键ID',
    listing_choose_id BIGINT COMMENT '选品信息ID',
    listing_id        BIGINT COMMENT 'listing 信息ID',
    platform          STRING COMMENT '销售平台编码，如：amazon、ebay',
    sku               STRING COMMENT '商品 sku 编码',
    image_url         STRING COMMENT '图片地址',
    main_picture      SMALLINT COMMENT '是否主图：0否，1是',
    delete_flag       SMALLINT COMMENT '删除标志，1 表示删除，0 表示未删除',
    create_time       TIMESTAMP COMMENT '创建时间',
    update_time       TIMESTAMP COMMENT '异动时间',
    create_user_id    BIGINT COMMENT '创建人',
    update_user_id    BIGINT COMMENT '异动人'
)
    COMMENT 'listing　图片信息'
    PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');


CREATE EXTERNAL TABLE ods_listingmonitoramazon_listing_listing_attribute_amazon
(
    id                BIGINT COMMENT '主键ID',
    listing_choose_id BIGINT COMMENT '选品信息ID',
    listing_id        BIGINT COMMENT 'listing 信息ID',
    sku               STRING COMMENT '商品 sku 编码，对应 Amazon 的 Seller SKU',
    asin              STRING COMMENT '商品的亚马逊标准识别码 （ASIN）',
    sort              INT COMMENT '排序',
    type              SMALLINT COMMENT '属性类型，1：普通属性（产品通常意义上的属性），2：五点描述属性，3：其他属性',
    name              STRING COMMENT '商品属性的名称',
    value             STRING COMMENT '商品属性的值',
    delete_flag       SMALLINT COMMENT '删除标志，1 表示删除，0 表示未删除',
    create_time       TIMESTAMP COMMENT '创建时间',
    update_time       TIMESTAMP COMMENT '异动时间',
    create_user_id    BIGINT COMMENT '创建人',
    update_user_id    BIGINT COMMENT '异动人'
)
    COMMENT 'Amazon listing 基础信息之外的数据，如商品的长、宽、高、重量及其单位还有颜色等等'
    PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');

CREATE EXTERNAL TABLE ods_listingmonitoramazon_listing_amazon_fitment_record
(
    record_id                 BIGINT COMMENT '记录表id',
    platform_shop_id          BIGINT COMMENT '中台店铺编号',
    shop_name                 STRING COMMENT '店铺名',
    sku                       STRING COMMENT 'sku',
    user_id                   BIGINT COMMENT '提交人id',
    user_name                 STRING COMMENT '提交人姓名',
    file_name                 STRING COMMENT '文件名',
    feed_id                   STRING COMMENT '刊登系统的文件id',
    sku_status                TINYINT COMMENT 'sku状态, 0-待处理,1-待上传,2-处理中,3-处理失败,4-部分失败,5-已取消,6-已完成',
    sku_processed             INT COMMENT 'fitment总数量',
    sku_successful            INT COMMENT 'fitment成功数',
    sku_successful_percentage STRING COMMENT 'fitment成功占比',
    sku_error                 INT COMMENT 'fitment失败数',
    sku_error_percentage      STRING COMMENT 'fitment失败占比',
    sku_warning               INT COMMENT 'fitment警告数',
    sku_warning_percentage    STRING COMMENT 'fitment警告占比',
    upload_time               TIMESTAMP COMMENT '上传时间',
    update_time               TIMESTAMP COMMENT '更新时间',
    create_time               TIMESTAMP COMMENT '创建时间'
) PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');

CREATE EXTERNAL TABLE ods_listingmonitoramazon_listing_amazon_a_plus
(
    shop_id                  INT COMMENT '店铺ID',
    platform_code            STRING COMMENT '平台编号',
    shop_name                STRING COMMENT '店铺名称',
    a_key                    STRING COMMENT 'A+ Key',
    product_description_name STRING COMMENT '商品描述名称',
    product_description_type STRING COMMENT '商品描述类型',
    asin_quantity            INT COMMENT 'ASIN数量',
    max_asin_quantity        INT COMMENT '最大asin数量',
    modified_date            STRING COMMENT '最后修改日期',
    state                    STRING COMMENT '状态',
    operate                  STRING COMMENT '操作',
    submit_state             SMALLINT COMMENT '上传状态',
    create_time              TIMESTAMP COMMENT '创建时间，默认为当前时间',
    update_time              TIMESTAMP COMMENT '修改时间，默认为当前时间'
) PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');


CREATE EXTERNAL TABLE ods_listingmonitoramazon_listing_listing_inventory_result_all
(
    dt                STRING COMMENT 'dt',
    platform          STRING COMMENT '平台名称',
    platform_code     STRING COMMENT '平台编码',
    shop_name         STRING COMMENT '店铺名称',
    shop_sku          STRING COMMENT 'sku',
    item_id           STRING COMMENT 'itemId',
    sale_price        DECIMAL(19, 5) COMMENT '销售价格',
    online_inventory  INT COMMENT '线上库存',
    bundle_components STRING,
    bundle_new        STRING,
    data_source       STRING COMMENT '数据来源',
    brand             STRING COMMENT 'brand',
    product_line      STRING,
    published_source  STRING COMMENT '刊登来源',
    supply_name       STRING COMMENT '供应商',
    cost_price        DECIMAL(19, 5) COMMENT '销售价格',
    stock             INT COMMENT '真实库存',
    price_change      DECIMAL(19, 5) COMMENT '价格异动',
    stock_change      DECIMAL(19, 5) COMMENT '库存异动',
    weight            STRING,
    sold_quantity     INT COMMENT '已售数量',
    published_status  STRING COMMENT '刊登状态',
    bundle_new_s      STRING,
    brands            STRING,
    part_type_s       STRING,
    listing_time      TIMESTAMP,
    create_time       TIMESTAMP,
    real_stock        INT COMMENT '真实库存',
    part_type         STRING COMMENT 'part_type',
    shop_id           INT COMMENT '店铺id',
    supplier          STRING COMMENT '供应商名称'
)
    PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');

CREATE EXTERNAL TABLE ods_listingmonitoramazon_listing_amazon_a_plus_association
(
    shop_id                  INT COMMENT '店铺ID',
    platform_code            STRING COMMENT '平台编号',
    shop_name                STRING COMMENT '店铺名称',
    a_key                    STRING COMMENT 'A+ Key',
    product_description_name STRING COMMENT '商品描述名称',
    product_description_type STRING COMMENT '商品描述类型',
    sku                      STRING COMMENT 'SKU',
    asin                     STRING COMMENT 'ASIN',
    part_type                STRING COMMENT 'part_type',
    modified_date            STRING COMMENT '最后修改日期',
    state                    STRING COMMENT '状态',
    create_time              TIMESTAMP COMMENT '创建时间，默认为当前时间',
    update_time              TIMESTAMP COMMENT '修改时间，默认为当前时间'
) PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');



CREATE EXTERNAL TABLE ods_listingmonitoramazon_shop_t_platform_shop_contrast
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
) PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');
-- review_score  ods_zt_listing_info_amazon_exp_backup中没有
-- review_num  ods_zt_listing_info_amazon_exp_backup中没有
-- 新增字段
create external table ods_zt_listing_info_amazon_exp
(
    id                       bigint comment 'ID',
    listing_id               bigint comment 'listing ID',
    positive_feedback_rating decimal(10, 2) comment '正面评价总分',
    feedback_count           int comment '评分数量',
    avg_feedback_rating      string comment '平均评分数',
    buy_box_winner           tinyint comment 'BuyBox资格： 0 无，1有',
    buy_box_listing_price    decimal(16, 4) comment 'Buy Box价格',
    buy_box_shipping_price   decimal(16, 4) comment 'Buy Box运费',
    sales_rank_cate1         string comment '分类排名1，大类',
    sales_rank_cate2         string comment '分类排名2，小类(过期需求,不会更新)',
    sales_rank1              int comment '分类排名1的值，大类',
    sales_rank2              int comment '分类排名2的值，小类(过期需求,不会更新)',
    small_sales_rankings     string comment '分类排名2，小类',
    review_num               int comment 'review数',
    review_score             decimal(3, 2) comment 'review分数',
    deleted_flag             tinyint comment '删除标志，1 表示删除，0 表示未删除',
    create_time              timestamp comment '创建时间',
    update_time              timestamp comment '异动时间',
    create_user_id           bigint comment '创建人',
    update_user_id           bigint comment '异动人'
)
    COMMENT 'listing_info_amazon拓展表,评分,分类排名,buy_box等信息'
    partitioned by (hive_dt date)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');
