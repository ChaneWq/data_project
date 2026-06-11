CREATE EXTERNAL TABLE dwd_dataintegration_systemproduct_systemproduct_detail
(
    systemproduct_id            STRING COMMENT '单品牌系统商品Id',
    multibrand_systemproduct_id STRING COMMENT '多品牌系统商品Id',
    reference_code              STRING COMMENT '参考编码',
    source                      SMALLINT COMMENT '来源类型|0:Bundle;1:ACES;2:多PartNo;3:多品牌',
    brand                       STRING COMMENT '品牌名称,多品牌使用|隔开',
    category                    STRING COMMENT '类目:一级类目 > 二级类目 > 三级类目,多个类目使用|隔开',
    supplier_name               STRING COMMENT '供应商名称',
    price                       DECIMAL(19, 5) COMMENT '单价',
    currency                    STRING COMMENT '币别',
    length                      STRING COMMENT 'Length',
    height                      STRING COMMENT 'Height',
    width                       STRING COMMENT 'Width',
    size_unit                   INT COMMENT '尺寸单位 |0/1,IN/MM',
    weight                      STRING COMMENT '重量',
    weight_unit                 INT COMMENT '重量单位 |0/1,LB/KG',
    freight                     DECIMAL(19, 5) COMMENT '运费',
    stock                       INT COMMENT '库存',
    is_valid                    SMALLINT COMMENT '状态|0/1,禁用/启用',
    trial_status                SMALLINT COMMENT '试算状态0:待试算;1:试算成功;2:试算失败',
    bills_status                SMALLINT COMMENT '单据状态(0:正常;1:异常)',
    trial_reason                SMALLINT COMMENT '原因:0:无;1无对应供应商;2:无对应试算规则;3:无供应商运费标准',
    bills_errorReason           SMALLINT COMMENT '原因:0:无;1:无主图;2:主图尺寸不正确;3:图片尺寸不正确;4:无图片',
    create_datetime             TIMESTAMP COMMENT '创建时间',
    create_man                  STRING COMMENT '创建人',
    tr_datetime                 TIMESTAMP COMMENT '异动时间',
    tr_man                      STRING COMMENT '异动人'
) COMMENT '商品系统详情表'
    PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');

CREATE EXTERNAL TABLE dwd_dataintegration_systemproduct_bundle_fitment_detail
(
    referenceCode STRING COMMENT '参考编码',
    `year`        STRING COMMENT 'year',
    make          STRING COMMENT 'make',
    model         STRING COMMENT 'model',
    Position      STRING COMMENT 'position'
) COMMENT '商品系统bundle-fitment详情表'
    PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');

CREATE EXTERNAL TABLE dwd_dataintegration_order_sale_order_detail
(
    order_no                  STRING COMMENT '订单号',
    client_order_code         STRING COMMENT '平台订单号',
    seller_sku                STRING COMMENT 'sku',
    bundle                    STRING COMMENT '参考编码',
    platform                  STRING COMMENT '平台',
    shop_name                 STRING COMMENT '店铺名称',
    supplier_name             STRING COMMENT '发货单供应商',
    order_pay_status          INT COMMENT '付款状态(0:待付款;1:已付款)',
    order_status              INT COMMENT '订单状态(0:正常;1:待审核2:作废;3:锁定;4:已完成;5:取消)',
    is_disassembly            INT COMMENT '是否拆单(0:否;1:是)',
    order_date                TIMESTAMP COMMENT '销售时间',
    sales_total_price         DOUBLE COMMENT '销售金额',
    platform_fee              DECIMAL(19, 5) COMMENT '平台费率',
    actual_cost_total         DECIMAL(19, 5) COMMENT '商品成本',
    actual_total_freight      DECIMAL(19, 5) COMMENT '总运费',
    create_datetime           TIMESTAMP COMMENT '创建时间',
    tr_man                    STRING COMMENT '异动人',
    tr_datetime               TIMESTAMP COMMENT '异动时间',
    error_type                INT COMMENT '异常类型|0:无;1:商品无库存;2:发货方式异常;9:其他',
    error_message             STRING COMMENT '异常原因',
    return_goods_status       INT COMMENT '退货状态(0:未生成;1:待审核;2:待退货;3:完结)',
    is_retransmission         INT COMMENT '是否重发(0:否;1:是)',
    retransmission_status     INT COMMENT '重发状态(0:未生成;1:待审核;2:待重发;3:完结)',
    is_exchange_goods         INT COMMENT '是否换货(0:否;1:是)',
    exchange_goods_status     INT COMMENT '换货状态(0:未生成;1:待审核;2:待换货;3:完结)',
    is_wrong_hair_leakage     INT COMMENT '是否错漏发(0:否;1:是)',
    wrong_hair_leakage_status INT COMMENT '错漏发状态(0:未生成;1:待审核;;2:完结)',
    order_type                INT COMMENT '订单类型(0:销售订单;1:客服订单)',
    is_gsp                    SMALLINT COMMENT 'GSP订单：0|否；1|是',
--需要判断或计算的字段
    refund_price              BIGINT COMMENT '退款金额',
    refund_status             INT COMMENT '是否退款(0:无退款;1:部分退款;2:全部退款)',
    is_return_goods           INT COMMENT '是否退货(0:无退货;1:部分退货;2:全部退货)'
) COMMENT '销售订单详情表'
    PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');