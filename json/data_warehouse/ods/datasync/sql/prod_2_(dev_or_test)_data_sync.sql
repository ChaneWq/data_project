INSERT OVERWRITE TABLE ods_pricefix_order_salesorder_tmp
SELECT *
FROM bigdata_prod.ods_pricefix_order_salesorder_tmp;


INSERT OVERWRITE TABLE bigdata_dev.ods_pricefix_order_salesorder
SELECT *
FROM bigdata_prod.ods_pricefix_order_salesorder
WHERE hive_dt = DATE_SUB(`current_date`(), 1);