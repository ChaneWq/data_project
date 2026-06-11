USE %hive_db_name%;


WITH ads_ebay AS (SELECT
                      choose_date,
                      'eBay'                                                           AS platform,
                      shop_name,
                      COUNT(DISTINCT choose_id)                                        AS choose_total_cnt,
                      COUNT(DISTINCT `if`(choose_valid = 1, choose_id, NULL))          AS choose_valid_cnt,
                      COUNT(DISTINCT `if`(prohibited_label NOT IN ('禁售')
                                              AND prohibited_label IS NOT NULL
                                              AND high_return_rate_label NOT IN ('中售后商品', '高售后商品'),
                                          sku,
                                          NULL))                                       AS price_qualified_cnt,
                      COUNT(DISTINCT `if`((high_return_rate_label IN ('中售后商品', '高售后商品'))
                                              OR
                                          (prohibited_label IN ('禁售')),
                                          sku,
                                          NULL))                                       AS price_unqualified_cnt,
                      COUNT(DISTINCT `if`(choose_status > 2, choose_id, NULL))         AS title_normal_cnt,
                      COUNT(DISTINCT `if`(choose_status = 2 AND error_code != 0
                                              AND error_reason LIKE '%标题%',
                                          choose_id, NULL))                            AS title_error_cnt,
                      COUNT(DISTINCT `if`(LENGTH(title) >= 75 AND LENGTH(title) <= 80,
                                          choose_id, NULL))                            AS title_qualified_cnt,
                      COUNT(DISTINCT `if`(error_code = 0 OR error_reason NOT LIKE '%图片%',
                                          choose_id, NULL))                            AS image_normal_cnt,
                      COUNT(DISTINCT `if`(choose_status = 5 AND error_code != 0
                                              AND error_reason LIKE '%图片%',
                                          choose_id, NULL))                            AS image_error_cnt,
                      COUNT(DISTINCT `if`(audit_status = 0, choose_id, NULL))          AS wait_for_examine_cnt,
                      COUNT(DISTINCT `if`(audit_status = -1, choose_id, NULL))         AS refuse_examine_cnt,
                      COUNT(DISTINCT `if`(publishedstatus = 0, choose_id, NULL))       AS wait_for_publish_cnt,
                      COUNT(DISTINCT `if`(choose_status = 5, choose_id, NULL))         AS intercept_cnt,
                      COUNT(DISTINCT `if`(publishedstatus IN (1, 2), choose_id, NULL)) AS publish_cnt,
                      COUNT(DISTINCT `if`(push_status = 2, choose_id, NULL))           AS fail_publish_cnt,
                      COUNT(DISTINCT `if`(publishedstatus = 1, choose_id, NULL))       AS online_cnt,
                      COUNT(DISTINCT `if`(publishedstatus = 2, choose_id, NULL))       AS remove_cnt,
                      SUM(sale_order_cnt)                                              AS sale_order_cnt,
                      SUM(after_sale_cnt)                                              AS after_sale_cnt


                  FROM dwd_autopublishstatistics_listing_auto_publish_choose_detail_ebay
                  WHERE hive_dt = DATE_SUB(`current_date`(), 1)
                  GROUP BY choose_date, shop_name),
     ads_amazon AS (SELECT
                        choose_date,
                        'Amazon'                                                      AS platform,
                        shop_name,
                        COUNT(DISTINCT choose_id)                                     AS choose_total_cnt,
                        COUNT(DISTINCT `if`(is_valid = 1, choose_id, NULL))           AS choose_valid_cnt,
                        COUNT(DISTINCT `if`(choose_price > 0 AND choose_price < 100000,
                                            choose_id, NULL))                         AS price_qualified_cnt,
                        COUNT(DISTINCT `if`(choose_price = 0 OR choose_price >= 100000,
                                            choose_id, NULL))                         AS price_unqualified_cnt,
                        COUNT(DISTINCT `if`((remake NOT LIKE '%标题%' OR remake IS NULL) AND is_valid = 1,
                                            choose_id, NULL))                         AS title_normal_cnt,
                        COUNT(DISTINCT `if`(remake LIKE '%标题%', choose_id, NULL))   AS title_error_cnt,
                        COUNT(DISTINCT `if`(LENGTH(title) >= 75
                                                AND LENGTH(title) <= 80,
                                            choose_id, NULL))                         AS title_qualified_cnt,
                        COUNT(DISTINCT `if`((remake NOT LIKE '%图%' OR remake IS NULL) AND is_valid = 1,
                                            choose_id, NULL))                         AS image_normal_cnt,
                        COUNT(DISTINCT `if`(remake LIKE '%图%', choose_id, NULL))     AS image_error_cnt,
                        COUNT(DISTINCT `if`(status = 2,
                                            choose_id, NULL))                         AS wait_for_examine_cnt,
                        COUNT(DISTINCT `if`(status = 3, choose_id, NULL))             AS refuse_examine_cnt,
                        COUNT(DISTINCT `if`(status = 4, choose_id, NULL))             AS wait_for_publish_cnt,
                        0                                                             AS intercept_cnt,
                        COUNT(DISTINCT `if`(status IN (6, 7, 8, 9), choose_id, NULL)) AS publish_cnt,
                        COUNT(DISTINCT `if`(feed_error_type = 'ERROR',
                                            choose_id, NULL))                         AS fail_publish_cnt,
                        COUNT(DISTINCT `if`(status = 7, choose_id, NULL))             AS online_cnt,
                        COUNT(DISTINCT `if`(status = 9, choose_id, NULL))             AS remove_cnt,
                        SUM(sale_order_cnt)                                           AS sale_order_cnt,
                        SUM(after_sale_cnt)                                           AS after_sale_cnt
                    FROM dwd_autopublishstatistics_listing_auto_publish_choose_detail_amazon
                    WHERE hive_dt = DATE_SUB(`current_date`(), 1)
                    GROUP BY choose_date, shop_name)
INSERT
OVERWRITE
TABLE
ads_autopublishstatistics_listing_auto_publish_choose_statistics
SELECT *,
       DATE_SUB(`current_date`(), 1)
FROM ads_ebay
UNION ALL
SELECT *,
       DATE_SUB(`current_date`(), 1)
FROM ads_amazon;



INSERT OVERWRITE TABLE ads_autopublishstatistics_listing_auto_publish_choose_statistics_tmp
SELECT
    choose_date,
    platform,
    shop_name,
    choose_total_cnt,
    choose_valid_cnt,
    price_qualified_cnt,
    price_unqualified_cnt,
    title_normal_cnt,
    title_error_cnt,
    title_qualified_cnt,
    image_normal_cnt,
    image_error_cnt,
    wait_for_examine_cnt,
    refuse_examine_cnt,
    wait_for_publish_cnt,
    intercept_cnt,
    publish_cnt,
    fail_publish_cnt,
    online_cnt,
    remove_cnt,
    `if`(sale_order_cnt IS NULL, 0, sale_order_cnt) AS sale_order_cnt,
    `if`(after_sale_cnt IS NULL, 0, after_sale_cnt) AS after_sale_cnt
FROM ads_autopublishstatistics_listing_auto_publish_choose_statistics
WHERE hive_dt = DATE_SUB(`current_date`(), 1);