USE %hive_db_name%;

WITH t_week AS (
    -- 获取当前周的第一天日期
    SELECT
        DATE_ADD(`current_date`(), -1) AS              yesterday,
        DATE_FORMAT(DATE_ADD(CURRENT_DATE(), -1), 'u') day_of_week,
        DATE_ADD(`current_date`(),
                 - CAST(DATE_FORMAT(DATE_ADD(CURRENT_DATE(), -1), 'u')
                     AS INT))          AS              first_day_of_week),
     t_month AS (
         -- 获取当前月的第一天日期
         SELECT
             DATE_ADD(`current_date`(), -1)          AS yesterday,
             TRUNC(DATE_ADD(CURRENT_DATE, -1), 'MM') AS first_day_of_month),
     t_quarter AS (
         -- 获取当前季度的第一天
         SELECT
             DATE_ADD(`current_date`(), -1) AS yesterday,
             CASE
                 WHEN MONTH(DATE_ADD(CURRENT_DATE, -1)) BETWEEN 1 AND 3
                     THEN CONCAT(YEAR(DATE_ADD(CURRENT_DATE, -1)), '-01-01')
                 WHEN MONTH(DATE_ADD(CURRENT_DATE, -1)) BETWEEN 4 AND 6
                     THEN CONCAT(YEAR(DATE_ADD(CURRENT_DATE, -1)), '-04-01')
                 WHEN MONTH(DATE_ADD(CURRENT_DATE, -1)) BETWEEN 7 AND 9
                     THEN CONCAT(YEAR(DATE_ADD(CURRENT_DATE, -1)), '-07-01')
                 ELSE CONCAT(YEAR(DATE_ADD(CURRENT_DATE, -1)), '-10-01')
                 END                        AS first_day_of_quarter),
     t_new_publish_cnt_week_ebay AS (SELECT
                                         shop_name,
                                         COUNT(sku) AS new_publish_cnt_week
                                     FROM dwd_skustatistics_listing_sku_info_ebay
                                     WHERE hive_dt = DATE_SUB(`current_date`(), 1)
                                       AND DATE_FORMAT(publish_time, 'yyyy-MM-dd') >=
                                           (SELECT first_day_of_week FROM t_week)
                                       AND DATE_FORMAT(publish_time, 'yyyy-MM-dd') <= DATE_ADD(`current_date`(), -1)
                                     GROUP BY shop_name),


     t_new_publish_cnt_week_ebay_smart AS (SELECT
                                               shop_name,
                                               COUNT(sku) AS new_publish_cnt_week
                                           FROM dwd_skustatistics_listing_sku_info_ebay_smart
                                           WHERE hive_dt = DATE_SUB(`current_date`(), 1)
                                             AND DATE_FORMAT(published_time, 'yyyy-MM-dd') >=
                                                 (SELECT first_day_of_week FROM t_week)
                                             AND DATE_FORMAT(published_time, 'yyyy-MM-dd') <=
                                                 DATE_ADD(`current_date`(), -1)
                                           GROUP BY shop_name),


     t_new_publish_cnt_month_ebay AS (SELECT
                                          shop_name,
                                          COUNT(sku) AS new_publish_cnt_month
                                      FROM dwd_skustatistics_listing_sku_info_ebay
                                      WHERE hive_dt = DATE_SUB(`current_date`(), 1)
                                        AND DATE_FORMAT(publish_time, 'yyyy-MM-dd') >=
                                            (SELECT first_day_of_month FROM t_month)
                                        AND DATE_FORMAT(publish_time, 'yyyy-MM-dd') <= DATE_ADD(`current_date`(), -1)
                                      GROUP BY shop_name),

     t_new_publish_cnt_month_ebay_smart AS (SELECT
                                                shop_name,
                                                COUNT(sku) AS new_publish_cnt_month
                                            FROM dwd_skustatistics_listing_sku_info_ebay_smart
                                            WHERE hive_dt = DATE_SUB(`current_date`(), 1)
                                              AND DATE_FORMAT(published_time, 'yyyy-MM-dd') >=
                                                  (SELECT first_day_of_month FROM t_month)
                                              AND DATE_FORMAT(published_time, 'yyyy-MM-dd') <=
                                                  DATE_ADD(`current_date`(), -1)
                                            GROUP BY shop_name),

     t_new_publish_cnt_quarter_ebay AS (SELECT
                                            shop_name,
                                            COUNT(sku) AS new_publish_cnt_quarter
                                        FROM dwd_skustatistics_listing_sku_info_ebay
                                        WHERE hive_dt = DATE_SUB(`current_date`(), 1)
                                          AND DATE_FORMAT(publish_time, 'yyyy-MM-dd') >=
                                              (SELECT first_day_of_quarter FROM t_quarter)
                                          AND DATE_FORMAT(publish_time, 'yyyy-MM-dd') <= DATE_ADD(`current_date`(), -1)
                                        GROUP BY shop_name),

     t_new_publish_cnt_quarter_ebay_smart AS (SELECT
                                                  shop_name,
                                                  COUNT(sku) AS new_publish_cnt_quarter
                                              FROM dwd_skustatistics_listing_sku_info_ebay_smart
                                              WHERE hive_dt = DATE_SUB(`current_date`(), 1)
                                                AND DATE_FORMAT(published_time, 'yyyy-MM-dd') >=
                                                    (SELECT first_day_of_quarter FROM t_quarter)
                                                AND DATE_FORMAT(published_time, 'yyyy-MM-dd') <=
                                                    DATE_ADD(`current_date`(), -1)
                                              GROUP BY shop_name),

     t_sku_statistics_part_ebay AS (SELECT
                                        'eBay'                                                             AS platform,
                                        shop_name,
                                        COUNT(`if`(listing_status = 2 AND listing_sync_status = 0,
                                                   sku,
                                                   NULL))                                                  AS wait_for_publish_cnt,
                                        COUNT(`if`(online_status = 1, sku, NULL))                          AS publish_cnt,
                                        COUNT(`if`(listing_status = 3, sku, NULL)) AS can_not_sale_cnt,
                                        SUM(sale_order_cnt)                                                AS sale_cnt,
                                        COUNT(`if`(DATE_FORMAT(publish_time, 'yyyy-MM-dd') =
                                                   DATE_ADD(`current_date`(), - 1),
                                                   sku,
                                                   NULL))                                                  AS new_publish_cnt_day
                                    FROM dwd_skustatistics_listing_sku_info_ebay
                                    WHERE hive_dt = DATE_SUB(`current_date`(), 1)
                                    GROUP BY shop_name),

     t_sku_statistics_part_ebay_smart AS (SELECT
                                              'eBay'                                       AS platform,
                                              shop_name,
                                              COUNT(`if`(published_status = 0,
                                                         sku, NULL))                       AS wait_for_publish_cnt,
                                              COUNT(`if`(published_status = 1, sku, NULL)) AS publish_cnt,
                                              COUNT(`if`(quantity = 0, sku, NULL))         AS can_not_sale_cnt,
                                              SUM(sale_order_cnt)                          AS sale_cnt,
                                              COUNT(`if`(DATE_FORMAT(published_time, 'yyyy-MM-dd') =
                                                         DATE_ADD(`current_date`(), - 1),
                                                         sku, NULL))                       AS new_publish_cnt_day
                                          FROM dwd_skustatistics_listing_sku_info_ebay_smart
                                          WHERE hive_dt = DATE_SUB(`current_date`(), 1)
                                          GROUP BY shop_name),

     t_ads_ebay AS (SELECT
                        t1.platform                AS platform,
                        t1.shop_name               AS shop_name,
                        t1.wait_for_publish_cnt    AS wait_for_publish_cnt,
                        t1.publish_cnt             AS publish_cnt,
                        t1.can_not_sale_cnt        AS can_not_sale_cnt,
                        t1.sale_cnt                AS sale_cnt,
                        t1.new_publish_cnt_day     AS new_publish_cnt_day,
                        t2.new_publish_cnt_week    AS new_publish_cnt_week,
                        t3.new_publish_cnt_month   AS new_publish_cnt_month,
                        t4.new_publish_cnt_quarter AS new_publish_cnt_quarter
                    FROM t_sku_statistics_part_ebay t1
                             LEFT JOIN t_new_publish_cnt_week_ebay t2
                                       ON t1.shop_name = t2.shop_name
                             LEFT JOIN t_new_publish_cnt_month_ebay t3
                                       ON t1.shop_name = t3.shop_name
                             LEFT JOIN t_new_publish_cnt_quarter_ebay t4
                                       ON t1.shop_name = t4.shop_name),

     t_ads_ebay_smart AS (SELECT
                              t1.platform                AS platform,
                              t1.shop_name               AS shop_name,
                              t1.wait_for_publish_cnt    AS wait_for_publish_cnt,
                              t1.publish_cnt             AS publish_cnt,
                              t1.can_not_sale_cnt        AS can_not_sale_cnt,
                              t1.sale_cnt                AS sale_cnt,
                              t1.new_publish_cnt_day     AS new_publish_cnt_day,
                              t2.new_publish_cnt_week    AS new_publish_cnt_week,
                              t3.new_publish_cnt_month   AS new_publish_cnt_month,
                              t4.new_publish_cnt_quarter AS new_publish_cnt_quarter
                          FROM t_sku_statistics_part_ebay_smart t1
                                   LEFT JOIN t_new_publish_cnt_week_ebay_smart t2
                                             ON t1.shop_name = t2.shop_name
                                   LEFT JOIN t_new_publish_cnt_month_ebay_smart t3
                                             ON t1.shop_name = t3.shop_name
                                   LEFT JOIN t_new_publish_cnt_quarter_ebay_smart t4
                                             ON t1.shop_name = t4.shop_name),


     t_sku_statistics_part_amazon AS (SELECT
                                          'Amazon'                                  AS platform,
                                          shop_name,
                                          COUNT(`if`(online_status = 0, sku, NULL)) AS wait_for_publish_cnt,
                                          COUNT(`if`(online_status = 1, sku, NULL)) AS publish_cnt,
                                          COUNT(`if`(buy_box = 0, sku, NULL))       AS can_not_sale_cnt,
                                          SUM(sale_order_cnt)                       AS sale_cnt,
                                          COUNT(`if`(DATE_FORMAT(publish_time, 'yyyy-MM-dd') =
                                                     DATE_ADD(`current_date`(), - 1),
                                                     sku, NULL))                    AS new_publish_cnt_day
                                      FROM dwd_skustatistics_listing_sku_info_amazon
                                      WHERE hive_dt = DATE_SUB(`current_date`(), 1)
                                      GROUP BY shop_name),
     t_new_publish_cnt_week_amazon AS (SELECT
                                           shop_name,
                                           COUNT(sku) AS new_publish_cnt_week
                                       FROM dwd_skustatistics_listing_sku_info_amazon
                                       WHERE hive_dt = DATE_SUB(`current_date`(), 1)
                                         AND DATE_FORMAT(publish_time, 'yyyy-MM-dd') >=
                                             (SELECT first_day_of_week FROM t_week)
                                         AND DATE_FORMAT(publish_time, 'yyyy-MM-dd') <= DATE_ADD(`current_date`(), -1)
                                       GROUP BY shop_name),

     t_new_publish_cnt_month_amazon AS (SELECT
                                            shop_name,
                                            COUNT(sku) AS new_publish_cnt_month
                                        FROM dwd_skustatistics_listing_sku_info_amazon
                                        WHERE hive_dt = DATE_SUB(`current_date`(), 1)
                                          AND DATE_FORMAT(publish_time, 'yyyy-MM-dd') >=
                                              (SELECT first_day_of_month FROM t_month)
                                          AND DATE_FORMAT(publish_time, 'yyyy-MM-dd') <= DATE_ADD(`current_date`(), -1)
                                        GROUP BY shop_name),
     t_new_publish_cnt_quarter_amazon AS (SELECT
                                              shop_name,
                                              COUNT(sku) AS new_publish_cnt_quarter
                                          FROM dwd_skustatistics_listing_sku_info_amazon
                                          WHERE hive_dt = DATE_SUB(`current_date`(), 1)
                                            AND DATE_FORMAT(publish_time, 'yyyy-MM-dd') >=
                                                (SELECT first_day_of_quarter FROM t_quarter)
                                            AND DATE_FORMAT(publish_time, 'yyyy-MM-dd') <=
                                                DATE_ADD(`current_date`(), -1)
                                          GROUP BY shop_name),
     t_ads_amazon AS (SELECT
                          t1.platform                AS platform,
                          t1.shop_name               AS shop_name,
                          t1.wait_for_publish_cnt    AS wait_for_publish_cnt,
                          t1.publish_cnt             AS publish_cnt,
                          t1.can_not_sale_cnt        AS can_not_sale_cnt,
                          t1.sale_cnt                AS sale_cnt,
                          t1.new_publish_cnt_day     AS new_publish_cnt_day,
                          t2.new_publish_cnt_week    AS new_publish_cnt_week,
                          t3.new_publish_cnt_month   AS new_publish_cnt_month,
                          t4.new_publish_cnt_quarter AS new_publish_cnt_quarter
                      FROM t_sku_statistics_part_amazon t1
                               LEFT JOIN t_new_publish_cnt_week_amazon t2
                                         ON t1.shop_name = t2.shop_name
                               LEFT JOIN t_new_publish_cnt_month_amazon t3
                                         ON t1.shop_name = t3.shop_name
                               LEFT JOIN t_new_publish_cnt_quarter_amazon t4
                                         ON t1.shop_name = t4.shop_name),
     t_ads_all AS (SELECT
                       platform,
                       shop_name,
                       wait_for_publish_cnt,
                       publish_cnt,
                       can_not_sale_cnt,
                       sale_cnt,
                       new_publish_cnt_day,
                       new_publish_cnt_week,
                       new_publish_cnt_month,
                       new_publish_cnt_quarter
                   FROM t_ads_amazon
                   UNION ALL
                   SELECT
                       platform,
                       shop_name,
                       wait_for_publish_cnt,
                       publish_cnt,
                       can_not_sale_cnt,
                       sale_cnt,
                       new_publish_cnt_day,
                       new_publish_cnt_week,
                       new_publish_cnt_month,
                       new_publish_cnt_quarter
                   FROM t_ads_ebay
                   UNION ALL
                   SELECT
                       platform,
                       shop_name,
                       wait_for_publish_cnt,
                       publish_cnt,
                       can_not_sale_cnt,
                       sale_cnt,
                       new_publish_cnt_day,
                       new_publish_cnt_week,
                       new_publish_cnt_month,
                       new_publish_cnt_quarter
                   FROM t_ads_ebay_smart)
INSERT
OVERWRITE
TABLE
ads_skustatistics_listing_sku_statistics_detail
SELECT
    platform,
    shop_name,
    wait_for_publish_cnt,
    publish_cnt,
    can_not_sale_cnt,
    sale_cnt,
    `if`(new_publish_cnt_day IS NULL, 0, new_publish_cnt_day)         AS new_publish_cnt_day,
    `if`(new_publish_cnt_week IS NULL, 0, new_publish_cnt_week)       AS new_publish_cnt_week,
    `if`(new_publish_cnt_month IS NULL, 0, new_publish_cnt_month)     AS new_publish_cnt_month,
    `if`(new_publish_cnt_quarter IS NULL, 0, new_publish_cnt_quarter) AS new_publish_cnt_quarter,
    DATE_SUB(`current_date`(), 1)
FROM t_ads_all
;

INSERT OVERWRITE TABLE ads_skustatistics_listing_sku_statistics_detail_tmp
SELECT
    platform,
    shop_name,
    wait_for_publish_cnt,
    publish_cnt,
    can_not_sale_cnt,
    sale_cnt,
    new_publish_cnt_day,
    new_publish_cnt_week,
    new_publish_cnt_month,
    new_publish_cnt_quarter
FROM ads_skustatistics_listing_sku_statistics_detail
WHERE hive_dt = DATE_SUB(`current_date`(), 1);





