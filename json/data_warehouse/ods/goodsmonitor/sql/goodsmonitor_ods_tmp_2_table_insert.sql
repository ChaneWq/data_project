USE %hive_db_name%;

INSERT OVERWRITE TABLE ods_goodsmonitor_order_ops_shop
SELECT *,
       DATE_SUB(`current_date`(), 1) AS dt
FROM ods_goodsmonitor_order_ops_shop_tmp;

INSERT OVERWRITE TABLE ods_goodsmonitor_systemproduct_categoryfirst
SELECT *,
       DATE_SUB(`current_date`(), 1) AS dt
FROM ods_goodsmonitor_systemproduct_categoryfirst_tmp;

INSERT OVERWRITE TABLE ods_goodsmonitor_systemproduct_categorysecond
SELECT *,
       DATE_SUB(`current_date`(), 1) AS dt
FROM ods_goodsmonitor_systemproduct_categorysecond_tmp;

INSERT OVERWRITE TABLE ods_pricefix_listing_listing_online
SELECT *,
       DATE_SUB(`current_date`(), 1) AS dt
FROM ods_pricefix_listing_listing_online_tmp;


INSERT OVERWRITE TABLE ods_goodsmonitor_goods_sku_bundle
SELECT *,
       DATE_SUB(`current_date`(), 1) AS dt
FROM ods_goodsmonitor_goods_sku_bundle_tmp;


INSERT OVERWRITE TABLE ods_goodsmonitor_order_returnorder
SELECT *,
       DATE_SUB(`current_date`(), 1) AS dt
FROM ods_goodsmonitor_order_returnorder_tmp;

INSERT OVERWRITE TABLE ods_goodsmonitor_order_refundorder
SELECT *,
       DATE_SUB(`current_date`(), 1) AS dt
FROM ods_goodsmonitor_order_refundorder_tmp;

INSERT OVERWRITE TABLE ods_goodsmonitor_systemproduct_multibrandbundle
SELECT *,
       DATE_SUB(`current_date`(), 1) AS dt
FROM ods_goodsmonitor_systemproduct_multibrandbundle_tmp;

INSERT OVERWRITE TABLE ods_goodsmonitor_systemproduct_multibrandbundleproduct
SELECT *,
       DATE_SUB(`current_date`(), 1) AS dt
FROM ods_goodsmonitor_systemproduct_multibrandbundleproduct_tmp;