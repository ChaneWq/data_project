USE %hive_db_name%;

WITH t_amazon_all_sku AS (SELECT
                              sku
                          FROM ((SELECT
                                     sku
                                 FROM ods_pricefix_listing_listing_online
                                 WHERE hive_dt = DATE_SUB(`current_date`(), 1)
                                   AND LOWER(platform) = 'amazon')
                                UNION ALL
                                (SELECT
                                     shop_sku AS sku
                                 FROM ods_skustatistics_listing_publish_listing
                                 WHERE hive_dt = DATE_SUB(`current_date`(), 1))) t1
                          GROUP BY sku),
     t_amazon_sale_order_cnt AS (SELECT
                                     t1.sku                    AS sku,
                                     COUNT(t2.clientordercode) AS sale_order_cnt
                                 FROM (SELECT sku FROM t_amazon_all_sku GROUP BY sku) t1
                                          LEFT JOIN
                                      (SELECT
                                           sellersku,
                                           clientordercode
                                       FROM dwd_pricefix_order_sales_order_integration_part
                                       WHERE hive_dt = DATE_SUB(`current_date`(), 1)
                                       GROUP BY sellersku, clientordercode) t2
                                      ON t1.sku = t2.sellersku
                                 GROUP BY t1.sku),
     t_amazon_listing AS (SELECT
                              t1.sku                                  AS sku,
                              t6.shop_name                            AS shop_name,
                              `if`(t2.sku IS NOT NULL, 1, 0)          AS online_status,
                              `if`(t3.buy_box IS NULL, 0, t3.buy_box) AS buy_box,
                              t4.shelf_time                           AS publish_time,
                              t5.sale_order_cnt                       AS sale_order_cnt


                          FROM (SELECT sku FROM t_amazon_all_sku GROUP BY sku) t1
                                   LEFT JOIN
                               (SELECT
                                    sku,
                                    shop_name
                                FROM ods_pricefix_listing_listing_online
                                WHERE hive_dt = DATE_SUB(`current_date`(), 1)
                                  AND LOWER(platform) = 'amazon'
                                GROUP BY sku, shop_name) t2
                               ON t1.sku = t2.sku
                                   LEFT JOIN
                               (SELECT
                                    sku,
                                    buy_box
                                FROM ads_listingmonitoramazon_listing_amazon_listing_monitor
                                WHERE hive_dt = DATE_SUB(`current_date`(), 1)
                                GROUP BY sku, buy_box) t3
                               ON t1.sku = t3.sku
                                   LEFT JOIN
                               (SELECT
                                    sku,
                                    shelf_time
                                FROM ods_listingmonitoramazon_listing_listing_info_amazon
                                WHERE hive_dt = DATE_SUB(`current_date`(), 1)
                                  AND delete_flag = 0
                                GROUP BY sku, shelf_time) t4
                               ON t1.sku = t4.sku
                                   LEFT JOIN
                               (SELECT
                                    sku,
                                    sale_order_cnt
                                FROM t_amazon_sale_order_cnt) t5
                               ON t1.sku = t5.sku
                                   LEFT JOIN
                               (SELECT
                                    shop_name,
                                    shop_name_alias
                                FROM ods_skustatistics_shop_t_platform_shop
                                WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t6
                               ON INSTR(t6.shop_name_alias, t2.shop_name) > 0)
INSERT
OVERWRITE
TABLE
dwd_skustatistics_listing_sku_info_amazon
SELECT
    sku,
    shop_name,
    online_status,
    buy_box,
    sale_order_cnt,
    publish_time,
    DATE_SUB(`current_date`(), 1)
FROM t_amazon_listing
GROUP BY sku, shop_name, online_status, buy_box, sale_order_cnt, publish_time;

WITH t_ebay_sku_sale_order_cnt AS (SELECT
                                       t1.sku                    AS sku,
                                       COUNT(t2.clientordercode) AS sku_sale_order_cnt
                                   FROM (SELECT
                                             skus AS sku
                                         FROM ods_skustatistics_listing_item
                                         WHERE hive_dt = DATE_SUB(`current_date`(), 1)
                                           AND isdelete = 0
                                         GROUP BY skus) t1
                                            LEFT JOIN
                                        (SELECT
                                             sellersku,
                                             clientordercode
                                         FROM dwd_pricefix_order_sales_order_integration_part
                                         WHERE hive_dt = DATE_SUB(`current_date`(), 1)
                                         GROUP BY sellersku, clientordercode) t2
                                        ON t1.sku = t2.sellersku
                                   GROUP BY t1.sku),


     t_all_ebay_sku AS (SELECT
                            t1.sku                         AS sku,
                            t2.shop_name                   AS shop_name,
                            `if`(t2.sku IS NOT NULL, 1, 0) AS online_status,
                            t1.itemstatus                  AS listing_status,
                            t1.syncstatus                  AS listing_sync_status,
                            t1.starttime                   AS publish_time,
                            t3.sku_sale_order_cnt          AS sale_order_cnt
                        FROM (SELECT
                                  skus                                                                          AS sku,
                                  itemstatus,
                                  syncstatus,
                                  platformaccountname,
                                  FROM_UNIXTIME(UNIX_TIMESTAMP(starttime, 'yyyy-MM-dd HH:mm:ss') + 8 * 60 * 60) AS starttime
                              FROM ods_skustatistics_listing_item
                              WHERE hive_dt = DATE_SUB(`current_date`(), 1)
                                AND isdelete = 0
                              GROUP BY skus, itemstatus, syncstatus, starttime,platformaccountname) t1
                                 LEFT JOIN
                             (SELECT
                                  sku,
                                  shop_name
                              FROM ods_pricefix_listing_listing_online
                              WHERE hive_dt = DATE_SUB(`current_date`(), 1)
                                AND LOWER(platform) = 'ebay') t2
                             ON t1.sku = t2.sku
                                 LEFT JOIN
                             (SELECT
                                  sku,
                                  sku_sale_order_cnt
                              FROM t_ebay_sku_sale_order_cnt) t3
                             ON t1.sku = t3.sku
                                 LEFT JOIN
                             (SELECT
                                  shop_name,
                                  shop_name_alias
                              FROM ods_skustatistics_shop_t_platform_shop
                              WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t4
                             ON INSTR(t4.shop_name_alias, t2.shop_name) > 0)
INSERT
OVERWRITE
TABLE
dwd_skustatistics_listing_sku_info_ebay
SELECT
    sku,
    shop_name,
    online_status,
    listing_status,
    listing_sync_status,
    sale_order_cnt,
    publish_time,
    DATE_SUB(`current_date`(), 1)
FROM t_all_ebay_sku
GROUP BY sku, shop_name, online_status, listing_status,
         listing_sync_status, sale_order_cnt, publish_time;



WITH t_ebay_sku_sale_order_cnt_smart AS (SELECT
                                             t1.sku                    AS sku,
                                             COUNT(t2.clientordercode) AS sku_sale_order_cnt
                                         FROM (SELECT
                                                   sku
                                               FROM ods_inventoryupdate_smart_listing_ebay
                                               WHERE hive_dt = DATE_SUB(`current_date`(), 1)

                                               GROUP BY sku) t1
                                                  LEFT JOIN
                                              (SELECT
                                                   sellersku,
                                                   clientordercode
                                               FROM dwd_pricefix_order_sales_order_integration_part
                                               WHERE hive_dt = DATE_SUB(`current_date`(), 1)
                                               GROUP BY sellersku, clientordercode) t2
                                              ON t1.sku = t2.sellersku
                                         GROUP BY t1.sku)


INSERT
OVERWRITE
TABLE
dwd_skustatistics_listing_sku_info_ebay_smart
SELECT
    t1.sku,
    t2.shop_name,
    t1.published_status,
    t1.quantity,
    t1.published_time,
    t3.sku_sale_order_cnt,
    DATE_SUB(`current_date`(), 1)
FROM (SELECT
          sku,
          quantity,
          published_status,
          shop_id,
          published_time
      FROM ods_inventoryupdate_smart_listing_ebay
      WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t1
         LEFT JOIN
     (SELECT
          id,
          shop_name
      FROM ods_skustatistics_shop_t_platform_shop
      WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t2
     ON t1.shop_id = t2.id
         LEFT JOIN
     t_ebay_sku_sale_order_cnt_smart t3
     ON t1.sku = t3.sku
GROUP BY t1.sku, t2.shop_name, t1.published_status,
         t1.quantity, t1.published_time, t3.sku_sale_order_cnt;
