USE %hive_db_name%;

WITH t_listing_detail_ebay AS (SELECT
                                   t2.platform_code                    AS platform_code,
                                   t2.platform_name                    AS platform_name,
                                   t2.shop_code                        AS shop_code,
                                   t2.shop_name                        AS shop_name,
                                   t1.sku                              AS sku,
                                   t1.reference_code                   AS bundle,
                                   `if`(t1.published_status = 1, 1, 0) AS inventory_cal_status,
                                   t1.quantity                         AS online_stock,
                                   t3.stock                            AS real_stock,
                                   t2.max_online_stock                 AS shop_max_stock

                               FROM (SELECT
                                         'ebay'                    AS platform_name,
                                         sku,
                                         reference_code,
                                         CONCAT_WS(',',
                                                   SORT_ARRAY(
                                                           SPLIT(
                                                                   IF(reference_code NOT LIKE '%=%' AND
                                                                      reference_code != '',
                                                                      CONCAT(reference_code, '=1'),
                                                                      reference_code), ','
                                                               ))) AS reference_code_sort,
                                         quantity,
                                         account,
                                         shop_id,
                                         published_status
                                     FROM ods_inventoryupdate_smart_listing_ebay
                                     WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t1
                                        LEFT JOIN
                                    (SELECT
                                         id,
                                         shop_name,
                                         shop_code,
                                         platform_code,
                                         platform_name,
                                         shop_name_alias,
                                         max_online_stock
                                     FROM ods_skustatistics_shop_t_platform_shop
                                     WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t2
                                    ON t1.shop_id = t2.id
                                        LEFT JOIN
                                    (SELECT
                                         bundle,
                                         stock
                                     FROM ads_data_integration_goods_systemproduct_detail
                                     WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t3
                                    ON t1.reference_code_sort = t3.bundle
                                        LEFT JOIN
                                    (SELECT
                                         sku,
                                         quantity
                                     FROM ods_inventoryupdate_smart_listing_ebay
                                     WHERE hive_dt = DATE_SUB(`current_date`(), 2)) t4
                                    ON t1.sku = t4.sku
                                        LEFT JOIN
                                    (SELECT
                                         sku,
                                         quantity
                                     FROM ods_inventoryupdate_smart_listing_ebay
                                     WHERE hive_dt = DATE_SUB(`current_date`(), 3)) t5
                                    ON t1.sku = t5.sku),
     t_listing_detail_amazon AS (SELECT
                                     t3.platform_code                   AS platform_code,
                                     t3.platform_name                   AS platform_name,
                                     t3.shop_code                       AS shop_code,
                                     t3.shop_name                       AS shop_name,
                                     t1.sku                             AS sku,
                                     t2.bundle                          AS bundle,
                                     `if`(t1.status IN (6, 7, 8), 1, 0) AS inventory_cal_status,
                                     t1.quantity                        AS online_stock,
                                     t4.real_stock                      AS real_stock,
                                     t3.max_online_stock                AS shop_max_stock
                                 FROM (SELECT
                                           sku,
                                           status,
                                           quantity,
                                           listing_choose_id,
                                           platform_name,
                                           shop_code,
                                           shop_name
                                       FROM ods_listingmonitoramazon_listing_listing_info_amazon
                                       WHERE hive_dt = DATE_SUB(`current_date`(), 1)
                                       and delete_flag=0) t1
                                          LEFT JOIN
                                      (SELECT
                                           id,
                                           CONCAT_WS(',',
                                                     SORT_ARRAY(
                                                             SPLIT(
                                                                     IF(reference_code NOT LIKE '%=%' AND
                                                                        reference_code != '',
                                                                        CONCAT(reference_code, '=1'),
                                                                        reference_code), ','
                                                                 ))) AS reference_code_sort,
                                           reference_code            AS bundle
                                       FROM ods_inventoryupdate_smart_listing_listing_choose
                                       WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t2
                                      ON t1.listing_choose_id = t2.id
                                          LEFT JOIN
                                      (SELECT
                                           id,
                                           shop_name,
                                           shop_code,
                                           platform_name,
                                           platform_code,
                                           shop_name_alias,
                                           max_online_stock
                                       FROM ods_skustatistics_shop_t_platform_shop
                                       WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t3
                                      ON t1.shop_code = t3.shop_code
                                          LEFT JOIN
                                      (SELECT
                                           bundle,
                                           stock AS real_stock
                                       FROM ads_data_integration_goods_systemproduct_detail
                                       WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t4
                                      ON t2.reference_code_sort = t4.bundle)
INSERT
OVERWRITE
TABLE
dwd_inventoryupdate_listing_stock_detail
SELECT *,
       DATE_SUB(`current_date`(), 1) AS dt
FROM (SELECT
          platform_code,
          platform_name,
          shop_code,
          shop_name,
          sku,
          bundle,
          inventory_cal_status,
          online_stock,
          real_stock,
          shop_max_stock
      FROM t_listing_detail_ebay
      UNION ALL
      SELECT
          platform_code,
          platform_name,
          shop_code,
          shop_name,
          sku,
          bundle,
          inventory_cal_status,
          online_stock,
          real_stock,
          shop_max_stock
      FROM t_listing_detail_amazon) t1;