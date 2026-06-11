CREATE EXTERNAL TABLE dwd_autopublishstatistics_listing_auto_publish_choose_detail_ebay
(
    choose_id              BIGINT COMMENT '选品id,smart_choose_goods.id',
    choose_date            TIMESTAMP COMMENT '选品日期',
    shop_name              STRING COMMENT '店铺名',
    sku                    STRING COMMENT 'sku',
    reference_code         STRING COMMENT '参考编码',
    choose_valid           SMALLINT COMMENT '选品是否有效,0:无效;1:有效',
    choose_price           DECIMAL(19, 5) COMMENT '售价',
    prohibited_label       STRING COMMENT '客服禁售标签',
    high_return_rate_label STRING COMMENT '高退单率标签',
    title                  STRING COMMENT '标题',
    choose_status          INT COMMENT '选品状态,smart_goods.status,-1-已抛弃,1-已导入、2-已计算库存与价格、3-已生成fitment、4-标题已生成、5-已进行刊登拦截、6-图片已生成、7-已生成listing待推送、8-已完成
状态为5的即为已拦截',
    error_code             INT COMMENT '错误代码',
    error_reason           STRING COMMENT '异常原因',
    audit_status           SMALLINT COMMENT '审核状态:0待审核 1通过 -1拒绝',
    PublishedStatus        SMALLINT COMMENT 'smart_listing_ebay.published_status,刊登状态:0待刊登 1已刊登 2下架',
    push_status            SMALLINT COMMENT '推送状态:0待推送 1已推送 2推送失败',
    sale_order_cnt         INT COMMENT '销售单数量',
    after_sale_cnt         INT COMMENT '售后单数量,包括退货和退款(已审核,已退货/退款)'
) COMMENT '自动刊登-eBay-选品明细表 '
    PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001 '
    STORED AS ORC
    TBLPROPERTIES (' ORC.compress ' = ' SNAPPY ');


CREATE EXTERNAL TABLE dwd_autopublishstatistics_order_auto_publish_sale_return_refund_info
(
    client_order_code STRING COMMENT '平台单号',
    platform          STRING COMMENT '平台名称',
    shop_name         STRING COMMENT '店铺名称',
    sku               STRING COMMENT 'sku',
    is_return         STRING COMMENT '是否退货|0:否;1:是',
    is_refund         STRING COMMENT '是否退款|0:否;1:是'

) COMMENT '自动刊登-sku销售,退货,退款表'
    PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001 '
    STORED AS ORC
    TBLPROPERTIES (' ORC.compress ' = ' SNAPPY ');


CREATE EXTERNAL TABLE dwd_autopublishstatistics_listing_auto_publish_choose_detail_amazon
(
    choose_date     TIMESTAMP COMMENT ' 选品日期 ',
    shop_name       STRING COMMENT ' 店铺名 ',
    choose_id       BIGINT COMMENT '选品id,listing_choose.id',
    sku             STRING COMMENT 'sku',
    reference_code  STRING COMMENT '参考编码',
    is_valid        SMALLINT COMMENT '选品是否有效:1:有效;0:无效',
    choose_price    DECIMAL(19, 5) COMMENT '选品定价价格',
    title           STRING COMMENT '标题',
    remake          STRING COMMENT '备注，可用于记录生成listing过程中发生异常信息',
    status          SMALLINT COMMENT 'listing 状态,listing_info_amazon.status -- 1：初始化(listing各项数据构建中)，2：待审核(listing构建完成)，3：审核驳回(listing存在问题)，4：待上架(listing审核通过)，5：上架中(资料正在上传Amazon)，6：已上架(资料成功上传Amazon)，7：在售(资料上传Amazon完成，且在Amazon的状态为:BUYABLE)，8：不可售（例如Amazon 的 DISCOVERABLE 状态），9：下架，10：禁售',
    feed_error_type STRING COMMENT '刊登 Excel feed 报告的错误类型（上架成功后会置空）',
    sale_order_cnt  INT COMMENT '销售单数量',
    after_sale_cnt  INT COMMENT '售后单数量,包括退货和退款(已审核,已退货/退款)'
) COMMENT ' 自动刊登 Amazon 选品明细表 '
    PARTITIONED BY (hive_dt DATE)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001 '
    STORED AS ORC
    TBLPROPERTIES (' ORC.compress ' = ' SNAPPY ');
