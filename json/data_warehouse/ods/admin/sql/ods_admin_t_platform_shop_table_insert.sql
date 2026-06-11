USE %hive_db_name%;

INSERT OVERWRITE TABLE
    ods_admin_t_platform_shop
SELECT *,
       DATE_SUB(`current_date`(), 1) AS dt
FROM ods_admin_t_platform_shop_tmp;
