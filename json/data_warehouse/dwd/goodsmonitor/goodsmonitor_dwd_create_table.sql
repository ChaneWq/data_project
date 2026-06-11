CREATE EXTERNAL TABLE dwd_goodsmonitor_systemproduct_bundle_detail
(
    systemproductid           STRING COMMENT '系统商品Id',
    multibrandsystemproductid STRING COMMENT '多品牌系统商品Id',
    ReferenceCode             STRING COMMENT '参考编码',
    Source                    SMALLINT COMMENT '来源类型|0:Bundle;1:ACES;2:多PartNo;3:多Brand多PartNo',
    brand                     STRING COMMENT '品牌名称',
    category                  STRING COMMENT '分类:一级分类 > 二级分类 > 三级分类',
    categoryfirstname         STRING COMMENT '一级分类名称',
    categorysecondname        STRING COMMENT '二级分类名称',
    categorythirdname         STRING COMMENT '三级分类名称',
    SupplierName              STRING COMMENT '发货仓库',
    Price                     DECIMAL(19, 5) COMMENT '成本价',
    Freight                   DECIMAL(19, 5) COMMENT '运费',
    Stock                     INT COMMENT '库存',
    IsValid                   SMALLINT COMMENT '状态|0/1,禁用/启用',
    TrialStatus               SMALLINT COMMENT '试算状态0:待试算;1:试算成功;2:试算失败',
    BillsStatus               SMALLINT COMMENT '单据状态(0:正常;1:异常)',
    TrialReason               SMALLINT COMMENT '原因:0:无;1无对应供应商;2:无对应试算规则;3:无供应商运费标准',
    BillsErrorReason          SMALLINT COMMENT '原因:0:无;1:无主图;2:主图尺寸不正确;3:图片尺寸不正确;4:无图片',
    CreateDateTime            TIMESTAMP COMMENT '创建时间',
    TrDateTime                TIMESTAMP COMMENT '异动时间'

) COMMENT '系统商品bundle统计表'
    PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');


CREATE EXTERNAL TABLE dwd_goodsmonitor_order_sale_order_detail
(
    clientordercode STRING COMMENT '平台订单号',
    bundle          STRING COMMENT '参考编码',
    salestotalprice DECIMAL(19, 5) COMMENT '销售额',
    platform        STRING COMMENT '平台',
    platform_fee    DECIMAL(19, 5) COMMENT '平台费率',
    isrefund        INT COMMENT '是否退款(0:否;1:是)',
    isreturngoods   INT COMMENT '是否退货(0:否;1:是)'

) COMMENT '销售订单详情表'
    PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');



CREATE EXTERNAL TABLE dwd_goodsmonitor_listing_listing_info
(
    sku              STRING COMMENT 'sku',
    bundle           STRING COMMENT '参考编码',
    part_type        STRING COMMENT 'parttype(三级分类)',
    publish_platform STRING COMMENT '上架的平台',
    shop             STRING COMMENT '店铺',
    price            DECIMAL(19, 5) COMMENT 'listing的售价'
) COMMENT '在线listing信息表'
    PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');

CREATE EXTERNAL TABLE dwd_goodsmonitor_systemproduct_fitment_info
(
    systemproductid BIGINT COMMENT '系统商品Id',
    year            STRING COMMENT '',
    make            STRING COMMENT '',
    model           STRING COMMENT ''
) COMMENT '在线listing信息表'
    PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY')