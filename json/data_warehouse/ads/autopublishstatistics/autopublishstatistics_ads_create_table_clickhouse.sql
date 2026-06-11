CREATE TABLE ads_autopublishstatistics_listing_auto_publish_choose_statistics
(
    choose_date           DATE COMMENT '选品日期',
    platform              String COMMENT '平台',
    shop_name             String COMMENT '店铺名',
    choose_total_cnt      INT COMMENT '选品总数量',
    choose_valid_cnt      INT COMMENT '选品有效数量',
    price_qualified_cnt   INT COMMENT '定价合格数量',
    price_unqualified_cnt INT COMMENT '定价不合格数量',
    title_normal_cnt      INT COMMENT '标题正常数量',
    title_error_cnt       INT COMMENT '标题异常数量',
    title_qualified_cnt   INT COMMENT '标题合格数量',
    image_normal_cnt      INT COMMENT '图片正常数量',
    image_error_cnt       INT COMMENT '图片异常数量',
    wait_for_examine_cnt  INT COMMENT '待审核数量',
    refuse_examine_cnt    INT COMMENT '审核拒绝数量',
    wait_for_publish_cnt  INT COMMENT '待刊登数量',
    intercept_cnt         INT COMMENT '已拦截数量',
    publish_cnt           INT COMMENT '已刊登数量',
    fail_publish_cnt      INT COMMENT '刊登失败数量',
    online_cnt            INT COMMENT '在线数量',
    remove_cnt            INT COMMENT '已下架数量',
    sale_order_cnt        INT COMMENT '订单数量',
    after_sale_cnt        INT COMMENT '售后数量',
        dt DATE DEFAULT today() - 1 COMMENT '数据日期'
)
    ENGINE = MergeTree()
        ORDER BY (choose_date)
        COMMENT '自动刊登选品统计表';