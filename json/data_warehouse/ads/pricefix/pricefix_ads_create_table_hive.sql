CREATE EXTERNAL TABLE ads_pricefix_order_bundle_sale_detail
(
    bundle                             STRING COMMENT '参考编码',
    platform                           STRING COMMENT '平台',
    brand                              STRING COMMENT '品牌',
    part_type                          STRING COMMENT 'PartType',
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
    no_order_date                      INT COMMENT '无动销天数'
) COMMENT 'bundle销售明细表'
    PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES ('orc.compress' = 'SNAPPY');



CREATE EXTERNAL TABLE ads_pricefix_order_bundle_sale_detail_tmp
(
    bundle                             STRING COMMENT '参考编码',
    platform                           STRING COMMENT '平台',
    brand                              STRING COMMENT '品牌',
    part_type                          STRING COMMENT 'PartType',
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
    hive_dt                            DATE
) COMMENT '销售订单发货单明细表'
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');



CREATE EXTERNAL TABLE ads_pricefix_other_weight_freight_range
(
    min_weight     INT COMMENT '最小值',
    max_weight     INT COMMENT '最大值',
    weight_freight DECIMAL(19, 5) COMMENT '重量运费',
    mul_pn         INT COMMENT '是否多PN|1:是;0:不是'
) COMMENT '重量运费范围表'
    PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');

CREATE EXTERNAL TABLE ads_pricefix_other_weight_freight_range_tmp
(
    min_weight     DOUBLE COMMENT '最小值',
    max_weight     DOUBLE COMMENT '最大值',
    weight_freight DOUBLE COMMENT '重量运费',
    mul_pn         DOUBLE COMMENT '是否多PN|1:是;0:不是'
) COMMENT '重量运费范围表'
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');




