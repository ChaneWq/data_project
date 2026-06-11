CREATE TABLE ads_data_integration_goods_systemproduct_detail
(
    system_product_id             INT COMMENT '系统商品Id',
    multi_brand_system_product_id INT COMMENT '多品牌系统商品Id',
    reference_code                String COMMENT 'bundle',
    bundle_system_product         String COMMENT '商品系统原始bundle',
    category                      String COMMENT '品类:一级分类 > 二级分类 > 三级分类',
    category_first_name           String COMMENT '一级分类名称',
    category_second_name          String COMMENT '二级分类名称',
    category_third_name           String COMMENT '三级分类名称',
    stock                         INT COMMENT '库存数量',
    price                         DECIMAL(19, 5) COMMENT '成本价',
    weight                        DECIMAL(19, 5) COMMENT '重量',
    weight_unit                   INT COMMENT '重量单位|0:LB;1:KG',
    dt                            DATE DEFAULT today() - 1 COMMENT '数据日期'
) ENGINE = MergeTree()
      ORDER BY (system_product_id)
      COMMENT '系统商品bundle明细表';


CREATE TABLE ads_data_integration_goods_vcdb_fitment_detail
(
    reference_code String,
    fitment_code   String,
    year           INT,
    make           String,
    model          String,
    trim           String,
    engine         String,
    note           String,
    position_name  String
)
    ENGINE = MergeTree()
        ORDER BY (reference_code)
        COMMENT '系统商品vcdb_fitment详情表';