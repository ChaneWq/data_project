USE %hive_db_name%;


INSERT OVERWRITE TABLE ods_systemproducttrial_goods_productstock
SELECT *,
       DATE_SUB(`current_date`(), 1) AS dt
FROM ods_systemproducttrial_goods_productstock_tmp;


INSERT OVERWRITE TABLE ods_systemproducttrial_goods_supplier
SELECT *,
       DATE_SUB(`current_date`(), 1) AS dt
FROM ods_systemproducttrial_goods_supplier_tmp;