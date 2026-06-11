USE %hive_db_name%;

INSERT OVERWRITE TABLE ods_dbqp_bundlecategoryparttype
SELECT *,
       DATE_SUB(`current_date`(), 1) AS dt
FROM ods_dbqp_bundlecategoryparttype_tmp;