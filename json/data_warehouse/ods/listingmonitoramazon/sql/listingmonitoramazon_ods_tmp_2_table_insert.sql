USE %hive_db_name%;

INSERT OVERWRITE TABLE ods_listingmonitoramazon_listing_t_platform_category_amazon
SELECT *,
       DATE_SUB(`current_date`(), 1) AS dt
FROM ods_listingmonitoramazon_listing_t_platform_category_amazon_tmp;

INSERT OVERWRITE TABLE ods_listingmonitoramazon_listing_t_platform_category_amazon_contrast
SELECT *,
       DATE_SUB(`current_date`(), 1) AS dt
FROM ods_listingmonitoramazon_listing_t_platform_category_amazon_contrast_tmp;

INSERT OVERWRITE TABLE ods_listingmonitoramazon_listing_listing_info_amazon
SELECT *,
       DATE_SUB(`current_date`(), 1) AS dt
FROM ods_listingmonitoramazon_listing_listing_info_amazon_tmp;

INSERT OVERWRITE TABLE ods_listingmonitoramazon_listing_listing_image
SELECT *,
       DATE_SUB(`current_date`(), 1) AS dt
FROM ods_listingmonitoramazon_listing_listing_image_tmp;


INSERT OVERWRITE TABLE ods_listingmonitoramazon_listing_listing_attribute_amazon
SELECT *,
       DATE_SUB(`current_date`(), 1) AS dt
FROM ods_listingmonitoramazon_listing_listing_attribute_amazon_tmp;

INSERT OVERWRITE TABLE ods_listingmonitoramazon_listing_amazon_fitment_record
SELECT *,
       DATE_SUB(`current_date`(), 1) AS dt
FROM ods_listingmonitoramazon_listing_amazon_fitment_record_tmp;

INSERT OVERWRITE TABLE ods_listingmonitoramazon_listing_amazon_a_plus
SELECT *,
       DATE_SUB(`current_date`(), 1) AS dt
FROM ods_listingmonitoramazon_listing_amazon_a_plus_tmp;

INSERT OVERWRITE TABLE ods_listingmonitoramazon_listing_listing_inventory_result_all
SELECT *,
       DATE_SUB(`current_date`(), 1) AS dt
FROM ods_listingmonitoramazon_listing_listing_inventory_result_all_tmp;

INSERT OVERWRITE TABLE ods_listingmonitoramazon_listing_amazon_a_plus_association
SELECT *,
       DATE_SUB(`current_date`(), 1) AS dt
FROM ods_listingmonitoramazon_listing_amazon_a_plus_association_tmp;

INSERT OVERWRITE TABLE ods_zt_listing_info_amazon_exp
SELECT *,
       DATE_SUB(`current_date`(), 1) AS dt
FROM ods_zt_listing_info_amazon_exp_tmp;