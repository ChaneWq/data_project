USE %hive_db_name%;

INSERT OVERWRITE TABLE ods_datasync_systemproduct_product
SELECT *,
       DATE_SUB(`current_date`(), 1) AS dt
FROM ods_datasync_systemproduct_product_tmp;


INSERT OVERWRITE TABLE ods_datasync_systemproduct_positioninfo
SELECT *,
       DATE_SUB(`current_date`(), 1) AS dt
FROM ods_datasync_systemproduct_positioninfo_tmp;

INSERT OVERWRITE TABLE ods_datasync_systemproduct_bundle
SELECT *,
       DATE_SUB(`current_date`(), 1) AS dt
FROM ods_datasync_systemproduct_bundle_tmp;

INSERT OVERWRITE TABLE ods_datasync_systemproduct_bundleproduct
SELECT *,
       DATE_SUB(`current_date`(), 1) AS dt
FROM ods_datasync_systemproduct_bundleproduct_tmp;



-- 由于sku_statistics需要用到则个表，所以把这个表的同步提前，
-- 临时表到分区表的插入语句移动至：datasync_ods_tmp_2_table_insert.sql
INSERT OVERWRITE TABLE ods_inventoryupdate_smart_listing_ebay
SELECT *,
       DATE_SUB(`current_date`(), 1) AS dt
FROM ods_inventoryupdate_smart_listing_ebay_tmp;

-- 这个表的同步任务已移动到 data_sync_prod
-- 插入脚本已移动到  datasync_ods_tmp_2_table_insert.sql,
INSERT OVERWRITE TABLE ods_skustatistics_shop_t_platform_shop
SELECT *,
       DATE_SUB(`current_date`(), 1) AS dt
FROM ods_skustatistics_shop_t_platform_shop_tmp;



INSERT OVERWRITE TABLE ods_datasync_systemproduct_publishedgoods
SELECT *,
       DATE_SUB(`current_date`(), 1) AS dt
FROM ods_datasync_systemproduct_publishedgoods_tmp;


INSERT OVERWRITE TABLE ods_datasync_systemproduct_multibrandpublishedgoods
SELECT *,
       DATE_SUB(`current_date`(), 1) AS dt
FROM ods_datasync_systemproduct_multibrandpublishedgoods_tmp;


INSERT OVERWRITE TABLE ods_datasync_goods_amazon_image_product
SELECT *,
       DATE_SUB(`current_date`(), 1) AS dt
FROM ods_datasync_goods_amazon_image_product_tmp;

insert overwrite table ods_dbqp_systemproductimage
select *, date_sub(`current_date`(), 1) as dt
from ods_dbqp_systemproductimage_tmp;
insert overwrite table ods_dbqp_multibrandsystemproductimage
select *, date_sub(`current_date`(), 1) as dt
from ods_dbqp_multibrandsystemproductimage_tmp;