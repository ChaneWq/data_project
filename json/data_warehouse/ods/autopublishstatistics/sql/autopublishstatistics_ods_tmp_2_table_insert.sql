USE %hive_db_name%;

INSERT OVERWRITE TABLE ods_autopublishstatistics_goods_smart_choose_goods
SELECT *,
       DATE_SUB(`current_date`(), 1) AS dt
FROM ods_autopublishstatistics_goods_smart_choose_goods_tmp;


INSERT OVERWRITE TABLE ods_autopublishstatistics_goods_smart_goods
SELECT *,
       DATE_SUB(`current_date`(), 1) AS dt
FROM ods_autopublishstatistics_goods_smart_goods_tmp;


INSERT OVERWRITE TABLE ods_autopublishstatistics_listing_listing_publish_record_amazon
SELECT *,
       DATE_SUB(`current_date`(), 1) AS dt
FROM ods_autopublishstatistics_listing_listing_publish_record_amazon_tmp;


INSERT OVERWRITE TABLE ods_autopublishstatistics_listing_smart_choose_goods_price
SELECT *,
       DATE_SUB(`current_date`(), 1) AS dt
FROM ods_autopublishstatistics_listing_smart_choose_goods_price_tmp;