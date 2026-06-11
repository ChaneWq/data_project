create table ads_amazon_everyday_bundle_calculate
(
    bundle                 String comment '参考编码',
    categorythirdname      String comment '三级分类',
    brand                  String comment '品牌',
    source                 String comment '来源',
    stock_systemprouct     Int32 comment '系统商品库存',
    price_systemprodct     decimal(19, 5) comment '系统商品成本',
    isvalid                String comment '状态',
    suppliername           String comment '发货仓库',
    freight                decimal(19, 5) comment '运费',
    weight                 String comment 'Weight',
    trialstatus            String comment '试算状态',
    trialreason            String comment '试算异常原因',
    billsstatus            String comment '单据状态',
    billserrorreason       String comment '异常原因',
    createdatetime         String comment '创建时间',
    trdatetime             Nullable(String) comment '异动时间',
    stock_real             Int32 comment '实际库存',
    price_real             decimal(19, 5) comment '实际成本',
    supplier_name          String comment '供应商',
    ebay_shop_cnt          Int32 comment 'ebay门店数量',
    ebay_listing_cnt       Int32 comment 'ebaylisting数量',
    ebay_smart_shop_cnt    Int32 comment 'ebay自动刊登门店数量',
    ebay_smart_listing_cnt Int32 comment 'ebay自动刊登listing数量',
    amazon_shop_cnt        Int32 comment 'amazon门店数量',
    amazon_listing_cnt     Int32 comment 'Amazon listing数量',
    sale_order_cnt         Int32 comment '参考编码销售订单量',
    return_order_cnt       Int32 comment '参考编码退货单量',
    amazon_image_remark    String comment '亚马逊图片库',
    exist_amazon_image     String comment 'Amazon图片库是否存在',
    max_sale_date          Nullable(String) comment '最新销售时间',
    max_return_date        Nullable(String) comment '最新退货时间',
    fitment_code_cnt       Int32 comment 'Fitment数量',
    spilt_file             String comment '拆分文件,Bundle:Bundle,多PartNo:多PartNo,ACES-1,ACES-2,ACES-3,ACES-4,跨品牌,不在系统',
    bundlestatus Nullable(String) DEFAULT null,
    dt                   Date default today() comment '数据日期'
)engine = MergeTree
    partition by dt
    ORDER BY spilt_file
     SETTINGS index_granularity = 8192
     comment '参考编码计算-追加Amazon图片库'
;