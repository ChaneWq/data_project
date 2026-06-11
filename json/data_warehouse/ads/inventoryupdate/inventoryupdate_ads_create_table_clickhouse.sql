CREATE TABLE ads_inventoryupdate_sku_stock_update
(
    platform_code       String COMMENT 't_platform_shop 平台编号',
    shop_code           String COMMENT 't_platform_shop 店铺编号',
    sku                 String COMMENT 'sku',
    reference_code      String COMMENT '参考编码',
    real_stock          INT COMMENT '真实库存',
    original_stock      INT COMMENT '更新前的在线库存库存',
    online_stock_update INT COMMENT '在线库存需要更新为这个值,不用更新的sku该字段为-1',
    stock_update_reason INT COMMENT '库存更新原因|0:真实库存>=店铺最大库存;1:真实库存<店铺最大库存;-1:无需更新库存',
    dt                  DATE DEFAULT today() - 1 COMMENT '数据日期'
) ENGINE = MergeTree()
      ORDER BY (sku)
      COMMENT 'sku库存更新表';


CREATE TABLE ads_inventoryupdate_sku_stock_update_bi
(
    platform_name       String COMMENT '平台名称',
    shop_name           String COMMENT '店铺名',
    sku                 String COMMENT 'sku',
    reference_code      String COMMENT '参考编码',
    real_stock          INT COMMENT '真实库存',
    original_stock      INT COMMENT '更新前的在线库存库存',
    online_stock_update INT COMMENT '在线库存需要更新为这个值,不用更新的sku该字段为-1',
    stock_update_reason INT COMMENT '库存更新原因|0:真实库存>=店铺最大库存;1:真实库存<店铺最大库存;-1:无需更新库存',
    dt                  DATE DEFAULT today() - 1 COMMENT '数据日期'
) ENGINE = MergeTree()
      ORDER BY (sku)
      COMMENT 'sku库存更新表';