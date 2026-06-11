USE %hive_db_name%;

INSERT OVERWRITE TABLE ods_onlineinventoryupdate_listing_publish_listing
SELECT *,
       `current_date`() AS dt
FROM ods_onlineinventoryupdate_listing_publish_listing_tmp;


INSERT OVERWRITE TABLE ods_onlineinventoryupdate_listing_listing_online
SELECT *,
       `current_date`() AS dt
FROM ods_onlineinventoryupdate_listing_listing_online_tmp;

INSERT OVERWRITE TABLE ods_onlineinventoryupdate_supply_supply_stock_batu_gsp
SELECT *,
       `current_date`() AS dt
FROM ods_onlineinventoryupdate_supply_supply_stock_batu_gsp_tmp;

INSERT OVERWRITE TABLE ods_onlineinventoryupdate_supply_supply_stock_batu_usa
SELECT *,
       `current_date`() AS dt
FROM ods_onlineinventoryupdate_supply_supply_stock_batu_usa_tmp;

INSERT OVERWRITE TABLE ods_onlineinventoryupdate_supply_supply_stock_jinbo
SELECT *,
       `current_date`() AS dt
FROM ods_onlineinventoryupdate_supply_supply_stock_jinbo_tmp;

INSERT OVERWRITE TABLE ods_onlineinventoryupdate_supply_supply_stock_pa
SELECT *,
       `current_date`() AS dt
FROM ods_onlineinventoryupdate_supply_supply_stock_pa_tmp;

INSERT OVERWRITE TABLE ods_onlineinventoryupdate_supply_supply_stock_mrm
SELECT *,
       `current_date`() AS dt
FROM ods_onlineinventoryupdate_supply_supply_stock_mrm_tmp;

INSERT OVERWRITE TABLE ods_onlineinventoryupdate_supply_supply_stock_self
SELECT *,
       `current_date`() AS dt
FROM ods_onlineinventoryupdate_supply_supply_stock_self_tmp;

INSERT OVERWRITE TABLE ods_ck_gzqp_supply_stock_import
SELECT *,
       `current_date`() AS dt
FROM ods_ck_gzqp_supply_stock_import_tmp;