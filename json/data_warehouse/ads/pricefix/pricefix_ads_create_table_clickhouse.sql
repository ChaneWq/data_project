CREATE TABLE ads_pricefix_order_bundle_sale_detail
(
    bundle                             String COMMENT '参考编码',
    platform                           String COMMENT '平台',
    brand                              String COMMENT '品牌',
    part_type                          String COMMENT 'PartType',
    goods_cost                         DECIMAL(19, 5) COMMENT '商品成本',
    supplier_freight                   DECIMAL(19, 5) COMMENT '供应商是否免运费|1:免运费;0:不免运费',
    supplier_profit_rate               DECIMAL(19, 5) COMMENT '新供应商利润率,不是新供应商就取0',
    source_90_avg_freight              DECIMAL(19, 5) COMMENT '属性来源近90天平均运费',
    pa_180_avg_freight                 DECIMAL(19, 5) COMMENT 'PA近180天平均运费',
    source_parttype_90_avg_freight     DECIMAL(19, 5) COMMENT '属性来源+PartType近90天平均运费',
    brand_90_avg_freight               DECIMAL(19, 5) COMMENT 'Brand近90天平均运费',
    weight_freight                     DECIMAL(19, 5) COMMENT '重量运费',
    bundle_90_avg_freight              DECIMAL(19, 5) COMMENT 'bundle近90天平均运费',
    bundle_profit_rate                 DECIMAL(19, 5) COMMENT 'bundle近6个月利润最高月份的利润率',
    high_frequency_price               DECIMAL(19, 5) COMMENT '高频售价',
    hot_sale_price                     DECIMAL(19, 5) COMMENT '热销售价',
    brand_parttype_6_month_profit_rate DECIMAL(19, 5) COMMENT '近6个月最高利润的月份Brand+PartType利润率',
    brand_6_month_profit_rate          DECIMAL(19, 5) COMMENT '近6个月最高利润的月份Brand利润率',
    source_6_month_profit_rate         DECIMAL(19, 5) COMMENT '近6个月最高利润的月份来源利润率',
    sale_price_90_in_latest            DECIMAL(19, 5) COMMENT '90 天内最新一单的单价',
    sale_price_120_in_latest           DECIMAL(19, 5) COMMENT '120天内最新一单的单价',
    sale_price_180_in_latest           DECIMAL(19, 5) COMMENT '180天内最新一单的单价',
    sale_price_240_in_latest           DECIMAL(19, 5) COMMENT '240天内最新一单的单价',
    sale_price_300_in_latest           DECIMAL(19, 5) COMMENT '300天内最新一单的单价',
    sale_price_360_in_latest           DECIMAL(19, 5) COMMENT '360天内最新一单的单价',
    sale_price_360_out_latest          DECIMAL(19, 5) COMMENT '360天外最新一单的单价',
    order_cnt_30_in                    INT COMMENT '30天内订单数',
    order_cnt_60_in                    INT COMMENT '60天内订单数',
    order_cnt_90_in                    INT COMMENT '90天内订单数',
    no_order_date                      INT COMMENT '无动销天数',
    dt                                 DATE DEFAULT today() - 1 COMMENT '数据日期'
) ENGINE = MergeTree()
      ORDER BY (bundle)
      COMMENT 'bundle销售明细表';



CREATE TABLE `t_platform_shop_fee_rate`
(
    `id`                   String         DEFAULT generateUUIDv4() COMMENT '主键ID',
    `platform_name`        VARCHAR(255)   DEFAULT NULL COMMENT '平台名称',
    `platform_code`        VARCHAR(255)   DEFAULT NULL COMMENT '平台编码',
    `platform_shop_name`   VARCHAR(255)   DEFAULT NULL COMMENT '平台店铺名',
    `system_shop_name`     VARCHAR(255)   DEFAULT NULL COMMENT '系统店铺名',
    `deal_inter_fee_rate`  DECIMAL(19, 5) DEFAULT NULL COMMENT '成交费用+国际费用占比',
    `adv_fee_rate`         DECIMAL(19, 5) DEFAULT NULL COMMENT '广告费占比',
    `platform_fee`         DECIMAL(19, 5) DEFAULT NULL COMMENT '平台费率',
    `transaction_fee_rate` DECIMAL(19, 5) DEFAULT NULL COMMENT '成交费率',
    `profit_rate`          DECIMAL(19, 5) DEFAULT NULL COMMENT '利润率',
    `dt`                   DATE           DEFAULT NULL COMMENT '数据日期',
    `delete_flag`          SMALLINT       DEFAULT '0' COMMENT '删除标志，1 表示删除，0 表示未删除',
    `create_time`          TIMESTAMP      DEFAULT now() COMMENT '创建时间',
    `update_time`          TIMESTAMP      DEFAULT now() COMMENT '异动时间',
    `create_user_id`       INT UNSIGNED   DEFAULT '1' COMMENT '创建人',
    `update_user_id`       INT UNSIGNED   DEFAULT '1' COMMENT '异动人'

) ENGINE = MergeTree()
      ORDER BY (id)
      COMMENT '平台店铺费率信息';


CREATE TABLE ods_pricefix_supply_new_supplier_profit_rate
(
    platform    String COMMENT '平台',
    supplier    String COMMENT '供应商',
    brand       String COMMENT '品牌',
    part_type   String COMMENT 'parttype',
    source      String COMMENT '来源',
    all_msg     String COMMENT '平台+Brand+Bundle属性',
    profit_rate DECIMAL(19, 5) COMMENT '利润率'
) ENGINE = MergeTree()
      ORDER BY (supplier)
      COMMENT '新供应商利润率表';


CREATE TABLE ads_pricefix_other_weight_freight_range
(
    min_weight     INT COMMENT '最小值',
    max_weight     INT COMMENT '最大值',
    weight_freight DECIMAL(19, 5) COMMENT '重量运费',
    mul_pn         INT COMMENT '是否多PN|1:是;0:不是'
) ENGINE = MergeTree()
      ORDER BY (mul_pn)
      COMMENT '重量运费范围表';
