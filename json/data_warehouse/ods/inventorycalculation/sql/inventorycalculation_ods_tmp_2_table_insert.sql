USE %hive_db_name%;

INSERT OVERWRITE TABLE ods_inventorycalculation_supply_supplier
SELECT *,
       DATE_SUB(`current_date`(), 1) AS dt
FROM ods_inventorycalculation_supply_supplier_tmp;

INSERT OVERWRITE TABLE ods_inventorycalculation_supply_sku_match_code
SELECT *,
       DATE_SUB(`current_date`(), 1) AS dt
FROM ods_inventorycalculation_supply_sku_match_code_tmp;

INSERT OVERWRITE TABLE ods_inventorycalculation_supply_suppliergoods
SELECT *,
       DATE_SUB(`current_date`(), 1) AS dt
FROM ods_inventorycalculation_supply_suppliergoods_tmp;


INSERT OVERWRITE TABLE ods_inventorycalculation_supply_supply_stock_pa
SELECT *,
       DATE_SUB(`current_date`(), 1) AS dt
FROM ods_inventorycalculation_supply_supply_stock_pa_tmp;

INSERT OVERWRITE TABLE ods_inventorycalculation_supply_supply_config_price
SELECT *,
       DATE_SUB(`current_date`(), 1) AS dt
FROM ods_inventorycalculation_supply_supply_config_price_tmp;


INSERT OVERWRITE TABLE ods_inventorycalculation_supply_supply_stock_batu_gsp
SELECT *,
       DATE_SUB(`current_date`(), 1) AS dt
FROM ods_inventorycalculation_supply_supply_stock_batu_gsp_tmp;

INSERT OVERWRITE TABLE ods_inventorycalculation_supply_supply_stock_batu_usa
SELECT *,
       DATE_SUB(`current_date`(), 1) AS dt
FROM ods_inventorycalculation_supply_supply_stock_batu_usa_tmp;

INSERT OVERWRITE TABLE ods_inventorycalculation_supply_supply_stock_jinbo
SELECT *,
       DATE_SUB(`current_date`(), 1) AS dt
FROM ods_inventorycalculation_supply_supply_stock_jinbo_tmp;

INSERT OVERWRITE TABLE ods_inventorycalculation_supply_supply_stock_mrm
SELECT *,
       DATE_SUB(`current_date`(), 1) AS dt
FROM ods_inventorycalculation_supply_supply_stock_mrm_tmp;

INSERT OVERWRITE TABLE ods_inventorycalculation_supply_supply_stock_self
SELECT *,
       DATE_SUB(`current_date`(), 1) AS dt
FROM ods_inventorycalculation_supply_supply_stock_self_tmp;

INSERT OVERWRITE TABLE ods_inventorycalculation_supply_piesmanagement
SELECT *,
       DATE_SUB(`current_date`(), 1) AS dt
FROM ods_inventorycalculation_supply_piesmanagement_tmp;

INSERT OVERWRITE TABLE ods_ck_gzqp_supply_stock_import
SELECT *,
       DATE_SUB(`current_date`(), 1) AS dt
FROM ods_ck_gzqp_supply_stock_import_tmp;