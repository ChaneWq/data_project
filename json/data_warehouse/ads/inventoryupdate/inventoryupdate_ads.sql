USE %hive_db_name%;


INSERT OVERWRITE TABLE ads_inventoryupdate_sku_stock_update
SELECT
    platform_code,
    shop_code,
    sku,
    bundle                        AS reference_code,
    real_stock,
    online_stock                  AS original_stock,
    CASE
        WHEN real_stock != online_stock AND real_stock >= shop_max_stock THEN shop_max_stock
        WHEN real_stock != online_stock AND real_stock < shop_max_stock THEN real_stock
        ELSE -1
        END                       AS online_stock_update,
    CASE
        WHEN real_stock != online_stock AND real_stock >= shop_max_stock THEN 0
        WHEN real_stock != online_stock AND real_stock < shop_max_stock THEN 1
        ELSE -1
        END                       AS stock_update_reason,
    DATE_SUB(`current_date`(), 1) AS dt

FROM dwd_inventoryupdate_listing_stock_detail
WHERE hive_dt = DATE_SUB(`current_date`(), 1);

INSERT OVERWRITE TABLE ads_inventoryupdate_sku_stock_update_tmp
SELECT
    platform_code,
    shop_code,
    sku,
    reference_code,
    real_stock,
    original_stock,
    online_stock_update,
    stock_update_reason
FROM ads_inventoryupdate_sku_stock_update
WHERE hive_dt = DATE_SUB(`current_date`(), 1)
GROUP BY platform_code, shop_code, sku, reference_code, real_stock, original_stock, online_stock_update,
         stock_update_reason;


INSERT OVERWRITE TABLE ads_inventoryupdate_sku_stock_update_bi
SELECT
    t2.platform_name,
    t2.shop_name,
    t1.sku,
    t1.reference_code,
    t1.real_stock,
    t1.original_stock,
    t1.online_stock_update,
    t1.stock_update_reason
FROM (SELECT
          platform_code,
          shop_code,
          sku,
          reference_code,
          real_stock,
          original_stock,
          online_stock_update,
          stock_update_reason
      FROM ads_inventoryupdate_sku_stock_update
      WHERE hive_dt = DATE_SUB(`current_date`(), 1)
      GROUP BY platform_code, shop_code, sku, reference_code, real_stock,
               original_stock, online_stock_update,
               stock_update_reason) t1
         LEFT JOIN
     (SELECT
          shop_code,
          shop_name,
          platform_name
      FROM ods_skustatistics_shop_t_platform_shop
      WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t2
     ON t1.shop_code = t2.shop_code;

