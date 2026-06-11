create external table ads_amazon_everyday_bundle_calculate
(
    bundle                 string comment '参考编码',
    categorythirdname      string comment '三级分类',
    brand                  string comment '品牌',
    source                 string comment '来源',
    stock_systemprouct     int comment '系统商品库存',
    price_systemprodct     decimal(19, 5) comment '系统商品成本',
    isvalid                string comment '状态',
    suppliername           string comment '发货仓库',
    freight                decimal(19, 5) comment '运费',
    weight                 string comment 'Weight',
    trialstatus            string comment '试算状态',
    trialreason            string comment '试算异常原因',
    billsstatus            string comment '单据状态',
    billserrorreason       string comment '异常原因',
    createdatetime         string comment '创建时间',
    trdatetime             timestamp comment '异动时间',
    stock_real             int comment '实际库存',
    price_real             decimal(19, 5) comment '实际成本',
    supplier_name          string comment '供应商',
    ebay_shop_cnt          int comment 'ebay门店数量',
    ebay_listing_cnt       int comment 'ebaylisting数量',
    ebay_smart_shop_cnt    int comment 'ebay自动刊登门店数量',
    ebay_smart_listing_cnt int comment 'ebay自动刊登listing数量',
    amazon_shop_cnt        int comment 'amazon门店数量',
    amazon_listing_cnt     int comment 'Amazon listing数量',
    sale_order_cnt         int comment '参考编码销售订单量',
    return_order_cnt       int comment '参考编码退货单量',
    amazon_image_remark    string comment '亚马逊图片库',
    exist_amazon_image     string comment 'Amazon图片库是否存在',
    max_sale_date          timestamp comment '最新销售时间',
    max_return_date        timestamp comment '最新退货时间',
    fitment_code_cnt       int comment 'Fitment数量',
    spilt_file             string comment '拆分文件,Bundle:Bundle,多PartNo:多PartNo,ACES-1,ACES-2,ACES-3,ACES-4,跨品牌,不在系统',
    bundlestatus           string comment 'bundle状态',
    prohibited_categories  string comment 'Amazon禁止类目'
) comment '参考编码计算-追加Amazon图片库'
    partitioned by (dt string)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');
-- 临时表
create external table ads_amazon_everyday_bundle_calculate_tmp
(
    bundle                 string comment '参考编码',
    categorythirdname      string comment '三级分类',
    brand                  string comment '品牌',
    source                 string comment '来源',
    stock_systemprouct     int comment '系统商品库存',
    price_systemprodct     decimal(19, 5) comment '系统商品成本',
    isvalid                string comment '状态',
    suppliername           string comment '发货仓库',
    freight                decimal(19, 5) comment '运费',
    weight                 string comment 'Weight',
    trialstatus            string comment '试算状态',
    trialreason            string comment '试算异常原因',
    billsstatus            string comment '单据状态',
    billserrorreason       string comment '异常原因',
    createdatetime         string comment '创建时间',
    trdatetime             timestamp comment '异动时间',
    stock_real             int comment '实际库存',
    price_real             decimal(19, 5) comment '实际成本',
    supplier_name          string comment '供应商',
    ebay_shop_cnt          int comment 'ebay门店数量',
    ebay_listing_cnt       int comment 'ebaylisting数量',
    ebay_smart_shop_cnt    int comment 'ebay自动刊登门店数量',
    ebay_smart_listing_cnt int comment 'ebay自动刊登listing数量',
    amazon_shop_cnt        int comment 'amazon门店数量',
    amazon_listing_cnt     int comment 'Amazon listing数量',
    sale_order_cnt         int comment '参考编码销售订单量',
    return_order_cnt       int comment '参考编码退货单量',
    amazon_image_remark    string comment '亚马逊图片库',
    exist_amazon_image     string comment 'Amazon图片库是否存在',
    max_sale_date          timestamp comment '最新销售时间',
    max_return_date        timestamp comment '最新退货时间',
    fitment_code_cnt       int comment 'Fitment数量',
    spilt_file             string comment '拆分文件,Bundle:Bundle,多PartNo:多PartNo,ACES-1,ACES-2,ACES-3,ACES-4,跨品牌,不在系统',
    bundlestatus           string comment 'bundle状态',
    prohibited_categories  string comment 'Amazon禁止类目'
) comment '参考编码计算-追加Amazon图片库'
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


create external table ads_everyday_referencecode_calculate_tmp
(
    bundle                 string comment '参考编码',
    categorythirdname      string comment '三级分类',
    brand                  string comment '品牌',
    source                 string comment '来源',
    stock_systemprouct     int comment '系统商品库存',
    price_systemprodct     decimal(19, 5) comment '系统商品成本',
    isvalid                string comment '状态',
    suppliername           string comment '发货仓库',
    freight                decimal(19, 5) comment '运费',
    weight                 string comment 'Weight',
    trialstatus            string comment '试算状态',
    trialreason            string comment '试算异常原因',
    billsstatus            string comment '单据状态',
    billserrorreason       string comment '异常原因',
    createdatetime         string comment '创建时间',
    trdatetime             timestamp comment '异动时间',
    stock_real             int comment '实际库存',
    price_real             decimal(19, 5) comment '实际成本',
    supplier_name          string comment '供应商',
    ebay_shop_cnt          int comment 'ebay门店数量',
    ebay_listing_cnt       int comment 'ebaylisting数量',
    ebay_smart_shop_cnt    int comment 'ebay自动刊登门店数量',
    ebay_smart_listing_cnt int comment 'ebay自动刊登listing数量',
    amazon_shop_cnt        int comment 'amazon门店数量',
    amazon_listing_cnt     int comment 'Amazon listing数量',
    sale_order_cnt         int comment '参考编码销售订单量',
    return_order_cnt       int comment '参考编码退货单量',
    amazon_image_remark    string comment '亚马逊图片库',
    exist_amazon_image     string comment 'Amazon图片库是否存在',
    max_sale_date          timestamp comment '最新销售时间',
    max_return_date        timestamp comment '最新退货时间',
    fitment_code_cnt       int comment 'Fitment数量',
    split_file             string comment '拆分文件,Bundle:Bundle,多PartNo:多PartNo,ACES-1,ACES-2,ACES-3,ACES-4,跨品牌,不在系统',
    bundlestatus           string comment 'bundle状态',
    prohibited_categories  string comment 'Amazon禁止类目',
    min_sale_quantity      int comment '最小销售数量',
    ismainpicture          int comment '是否有主图Y/N:1/0',
    before_1970            string comment '1970前日期'

) comment '参考编码计算'
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');



create external table ads_everyday_referencecode_calculate
(
    bundle                 string comment '参考编码',
    categorythirdname      string comment '三级分类',
    brand                  string comment '品牌',
    source                 string comment '来源',
    stock_systemprouct     int comment '系统商品库存',
    price_systemprodct     decimal(19, 5) comment '系统商品成本',
    isvalid                string comment '状态',
    suppliername           string comment '发货仓库',
    freight                decimal(19, 5) comment '运费',
    weight                 string comment 'Weight',
    trialstatus            string comment '试算状态',
    trialreason            string comment '试算异常原因',
    billsstatus            string comment '单据状态',
    billserrorreason       string comment '异常原因',
    createdatetime         string comment '创建时间',
    trdatetime             timestamp comment '异动时间',
    stock_real             int comment '实际库存',
    price_real             decimal(19, 5) comment '实际成本',
    supplier_name          string comment '供应商',
    ebay_shop_cnt          int comment 'ebay门店数量',
    ebay_listing_cnt       int comment 'ebaylisting数量',
    ebay_smart_shop_cnt    int comment 'ebay自动刊登门店数量',
    ebay_smart_listing_cnt int comment 'ebay自动刊登listing数量',
    amazon_shop_cnt        int comment 'amazon门店数量',
    amazon_listing_cnt     int comment 'Amazon listing数量',
    sale_order_cnt         int comment '参考编码销售订单量',
    return_order_cnt       int comment '参考编码退货单量',
    amazon_image_remark    string comment '亚马逊图片库',
    exist_amazon_image     string comment 'Amazon图片库是否存在',
    max_sale_date          timestamp comment '最新销售时间',
    max_return_date        timestamp comment '最新退货时间',
    fitment_code_cnt       int comment 'Fitment数量',
    spilt_file             string comment '拆分文件,Bundle:Bundle,多PartNo:多PartNo,ACES-1,ACES-2,ACES-3,ACES-4,跨品牌,不在系统',
    bundlestatus           string comment 'bundle状态',
    prohibited_categories  string comment 'Amazon禁止类目',
    min_sale_quantity      int comment '最小销售数量',
    ismainpicture          int comment '是否有主图Y/N:1/0',
    before_1970            string comment '1970前日期'
) comment '参考编码计算'
    partitioned by (dt date)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');

