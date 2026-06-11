USE %hive_db_name%;

INSERT OVERWRITE TABLE ods_zt_common_prohibited_categories
SELECT *,
       DATE_SUB(`current_date`(), 1) AS dt
FROM ods_zt_common_prohibited_categories_tmp;