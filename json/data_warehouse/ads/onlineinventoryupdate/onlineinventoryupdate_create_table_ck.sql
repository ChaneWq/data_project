CREATE TABLE listing_inventory_result_all_update_white_list
(
    sku      String COMMENT '挂单编码',
    operator String COMMENT '运营人员'
) ENGINE = MergeTree ORDER BY (sku)
      COMMENT '白名单sku';


CREATE TABLE listing_inventory_result_all_update_black_list
(
    bundle              String COMMENT 'bundle',
    stock_update_amount Int64 COMMENT '库存更新数量',
    remark              String COMMENT '备注'
) ENGINE = MergeTree ORDER BY (bundle)
      COMMENT '黑名单bundle';

CREATE TABLE listing_inventory_result_all_update_ebay
(
    shop_name String COMMENT '刊登门店',
    sku       String COMMENT '挂单编码',
    stock     Int64 COMMENT '库存,需要更新到的值',
    price     String COMMENT '售价,全部为空',
    dt        DATE COMMENT '数据日期'
) ENGINE = MergeTree ORDER BY (sku)
      COMMENT 'listing库存表-库存更新-ebay';


CREATE TABLE listing_inventory_result_all_update_amazon
(
    shop_name           String COMMENT '店铺名',
    sku                 String COMMENT '挂单编码',
    price               String COMMENT '售价,全部为空',
    minimum             String COMMENT 'minimum-seller-allowed-price,全部为空',
    maximum             String COMMENT 'maximum-seller-allowed-price,全部为空',
    quantity            Int64 COMMENT '库存,需要更新到的值',
    handling_time       Int64 COMMENT 'handling-time,全部为2',
    fulfillment_channel String COMMENT 'fulfillment-channel,全部为空',
    dt                  DATE COMMENT '数据日期'
) ENGINE = MergeTree ORDER BY (sku)
      COMMENT 'listing库存表-库存更新-ebay';

CREATE TABLE listing_inventory_result_all_update_walmart
(
    sku          String COMMENT 'sku',
    new_quantity Int64 COMMENT 'New Quantity*,库存,需要更新到的值',
    fulfillment  String COMMENT 'Fulfillment Center ID,全部固定为FC-10001095113',
    dt           DATE COMMENT '数据日期'


) ENGINE = MergeTree ORDER BY (sku)
      COMMENT 'listing库存表-库存更新-walmart';
