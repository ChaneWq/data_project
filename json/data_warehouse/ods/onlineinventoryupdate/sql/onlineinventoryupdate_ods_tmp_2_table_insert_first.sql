USE %hive_db_name%;

INSERT OVERWRITE TABLE ods_onlineinventoryupdate_order_onlinecodecontrast
SELECT *,
       `current_date`() AS dt
FROM ods_onlineinventoryupdate_order_onlinecodecontrast_tmp;


INSERT OVERWRITE TABLE ods_onlineinventoryupdate_order_onlinecodecontrastdetail
SELECT *,
       `current_date`() AS dt
FROM ods_onlineinventoryupdate_order_onlinecodecontrastdetail_tmp;


INSERT OVERWRITE TABLE ods_onlineinventoryupdate_systemproduct_publishedgoods
SELECT *,
       `current_date`() AS dt
FROM ods_onlineinventoryupdate_systemproduct_publishedgoods_tmp;

INSERT OVERWRITE TABLE ods_onlineinventoryupdate_systemproduct_multibrandpublishedgoods
SELECT *,
       `current_date`() AS dt
FROM ods_onlineinventoryupdate_systemproduct_multibrandpublishedgoods_tmp;


INSERT OVERWRITE TABLE ods_onlineinventoryupdate_systemproduct_systemproduct
SELECT *,
       `current_date`() AS dt
FROM ods_onlineinventoryupdate_systemproduct_systemproduct_tmp;


INSERT OVERWRITE TABLE ods_onlineinventoryupdate_systemproduct_multibrandsystemproduct
SELECT *,
       `current_date`() AS dt
FROM ods_onlineinventoryupdate_systemproduct_multibrandsystemproduct_tmp;

INSERT OVERWRITE TABLE ods_onlineinventoryupdate_systemproduct_multibrandsystemproductdetail
SELECT *,
       `current_date`() AS dt
FROM ods_onlineinventoryupdate_systemproduct_multibrandsystemproductdetail_tmp;

INSERT OVERWRITE TABLE ods_onlineinventoryupdate_systemproduct_multibrandbundleproduct
SELECT *,
       `current_date`() AS dt
FROM ods_onlineinventoryupdate_systemproduct_multibrandbundleproduct_tmp;

INSERT OVERWRITE TABLE ods_onlineinventoryupdate_systemproduct_categorythird
SELECT *,
       `current_date`() AS dt
FROM ods_onlineinventoryupdate_systemproduct_categorythird_tmp;


INSERT OVERWRITE TABLE ods_onlineinventoryupdate_supply_sku_match_code
SELECT *,
       `current_date`() AS dt
FROM ods_onlineinventoryupdate_supply_sku_match_code_tmp;


INSERT OVERWRITE TABLE ods_onlineinventoryupdate_supply_supply_config_price
SELECT *,
       `current_date`() AS dt
FROM ods_onlineinventoryupdate_supply_supply_config_price_tmp;

INSERT OVERWRITE TABLE ods_onlineinventoryupdate_supply_suppliergoods
SELECT *,
       `current_date`() AS dt
FROM ods_onlineinventoryupdate_supply_suppliergoods_tmp;

INSERT OVERWRITE TABLE ods_onlineinventoryupdate_supply_piesmanagement
SELECT *,
       `current_date`() AS dt
FROM ods_onlineinventoryupdate_supply_piesmanagement_tmp;

INSERT OVERWRITE TABLE ods_onlineinventoryupdate_supply_supplier
SELECT *,
       `current_date`() AS dt
FROM ods_onlineinventoryupdate_supply_supplier_tmp;

INSERT OVERWRITE TABLE ods_onlineinventoryupdate_shop_t_platform_shop
SELECT *,
       `current_date`() AS dt
FROM ods_onlineinventoryupdate_shop_t_platform_shop_tmp;

INSERT OVERWRITE TABLE ods_onlineinventoryupdate_systemproduct_brand
SELECT *,
       `current_date`() AS dt
FROM ods_onlineinventoryupdate_systemproduct_brand_tmp;


INSERT OVERWRITE TABLE ods_onlineinventoryupdate_shop_shop_contrast
SELECT *,
       `current_date`() AS dt
FROM ods_onlineinventoryupdate_shop_shop_contrast_tmp;