USE %hive_db_name%;

WITH t_sku_sale_cnt AS (SELECT
                            sku,
                            SUM(qty) AS sale_cnt
                        FROM dwd_ebaysale_order_ebay_sale_detail
                        WHERE hive_dt = DATE_SUB(`current_date`(), 1)
                          AND sku != ''
                        GROUP BY sku),
     t_sku_sale_cnt_30_day AS (SELECT
                                   sku,
                                   SUM(qty) AS sale_cnt_30_day
                               FROM dwd_ebaysale_order_ebay_sale_detail
                               WHERE hive_dt = DATE_SUB(`current_date`(), 1)
                                 AND sku != ''
                                 AND order_date >= DATE_SUB(`current_date`(), 30)
                                 AND order_date < `current_date`()
                               GROUP BY sku),
     t_sku_max_day AS (SELECT
                           sku,
                           MAX(TO_DATE(order_date)) AS max_order_date
                       FROM dwd_ebaysale_order_ebay_sale_detail
                       WHERE hive_dt = DATE_SUB(`current_date`(), 1)
                         AND sku != ''
                       GROUP BY sku),
     t_result AS (SELECT
                      'ebay'                                                  AS plarform,
                      t1.shop_name                                            AS shop_name,
                      t1.sku                                                  AS sku,
                      t1.item_id                                              AS item_id,
                      t1.bundle                                               AS bundle,
                      t1.publish_time                                         AS publish_time,
                      `if`(t2.sale_cnt IS NULL, 0, t2.sale_cnt)               AS sale_cnt,
                      `if`(t3.sale_cnt_30_day IS NULL, 0, t3.sale_cnt_30_day) AS sale_cnt_30_day,
                      `if`(t4.max_order_date IS NULL,
                           DATEDIFF(`current_date`(), t1.publish_time),
                           DATEDIFF(`current_date`(), t4.max_order_date))     AS no_sale_day
                  FROM (SELECT
                            sku,
                            bundle,
                            shop_name,
                            item_id,
                            publish_time
                        FROM dwd_ebaysale_listing_ebay_online_detail
                        WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t1
                           LEFT JOIN
                       (SELECT
                            sku,
                            sale_cnt
                        FROM t_sku_sale_cnt) t2
                       ON t1.sku = t2.sku
                           LEFT JOIN
                       (SELECT
                            sku,
                            sale_cnt_30_day
                        FROM t_sku_sale_cnt_30_day) t3
                       ON t1.sku = t3.sku
                           LEFT JOIN
                       (SELECT
                            sku,
                            max_order_date
                        FROM t_sku_max_day) t4
                       ON t1.sku = t4.sku)
INSERT
OVERWRITE
TABLE
ads_ebaysale_listing_ebay_online_sale_statistics
SELECT *,
       DATE_SUB(`current_date`(), 1)
FROM t_result;









