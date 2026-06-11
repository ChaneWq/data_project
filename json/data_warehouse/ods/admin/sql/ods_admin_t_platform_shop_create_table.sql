
CREATE EXTERNAL TABLE ods_admin_t_platform_shop_tmp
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
    daily_start_time         STRING COMMENT '每日刊登时间节点，多个使用英文逗号隔开',
    title_rule_chain_id      INT,
    preposition              STRING COMMENT '介词',
    image_url                STRING COMMENT '图片域名',
    daily_publication_volume INT COMMENT '日刊登量',
    brand_name               STRING COMMENT '品牌名称',
    api_url                  STRING,
    sku_chain_id             BIGINT COMMENT '店铺sku规则生成规则引擎规则id',
    sku_code                 STRING COMMENT '店铺sku代码缩写',
    create_user_id           INT COMMENT '创建人id',
    update_user_id           INT COMMENT '异动人id',
    delete_flag              INT COMMENT '状态 0:正常, 1:失效',
    status                   TINYINT COMMENT '1=启用，2=禁用，3=可自动刊登',
    image_rule_chain_id      INT,
    surcharge_rate           DOUBLE COMMENT '附加费用率, 用于自动定价计算建议售价',
    auto_publish             TINYINT COMMENT '是否自动刊登店铺'
)
    comment ''
    ROW FORMAT DELIMITED
        FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY'
        );



CREATE EXTERNAL TABLE ods_admin_t_platform_shop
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
    daily_start_time         STRING COMMENT '每日刊登时间节点，多个使用英文逗号隔开',
    title_rule_chain_id      INT,
    preposition              STRING COMMENT '介词',
    image_url                STRING COMMENT '图片域名',
    daily_publication_volume INT COMMENT '日刊登量',
    brand_name               STRING COMMENT '品牌名称',
    api_url                  STRING,
    sku_chain_id             BIGINT COMMENT '店铺sku规则生成规则引擎规则id',
    sku_code                 STRING COMMENT '店铺sku代码缩写',
    create_user_id           INT COMMENT '创建人id',
    update_user_id           INT COMMENT '异动人id',
    delete_flag              INT COMMENT '状态 0:正常, 1:失效',
    status                   TINYINT COMMENT '1=启用，2=禁用，3=可自动刊登',
    image_rule_chain_id      INT,
    surcharge_rate           DOUBLE COMMENT '附加费用率, 用于自动定价计算建议售价',
    auto_publish             TINYINT COMMENT '是否自动刊登店铺'
)
    comment ''
    PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED
        FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY'
        );