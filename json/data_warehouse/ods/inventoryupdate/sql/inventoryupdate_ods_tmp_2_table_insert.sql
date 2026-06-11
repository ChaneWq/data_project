USE %hive_db_name%;


INSERT OVERWRITE TABLE ods_inventoryupdate_smart_listing_listing_choose
SELECT *,
       DATE_SUB(`current_date`(), 1) AS dt
FROM ods_inventoryupdate_smart_listing_listing_choose_tmp;



INSERT OVERWRITE TABLE ods_skustatistics_shop_t_platform_shop
SELECT *,
       DATE_SUB(`current_date`(), 1) AS dt
FROM ods_skustatistics_shop_t_platform_shop_tmp;


-- 由于sku_statistics需要用到则个表，所以把这个表的同步提前，
-- 临时表到分区表的插入语句移动至：datasync_ods_tmp_2_table_insert.sql
-- INSERT OVERWRITE TABLE ods_inventoryupdate_smart_listing_ebay
-- SELECT *,
--        DATE_SUB(`current_date`(), 1) AS dt
-- FROM ods_inventoryupdate_smart_listing_ebay_tmp;