USE %hive_db_name%;

WITH t_order AS (SELECT

                     bundle                                                       AS referencecode,
                     SUM(salestotalprice)                                         AS total_sale_price,
                     SUM(`if`(platform = 'eBay', salestotalprice, 0))             AS total_sale_price_ebay,
                     SUM(`if`(platform = 'Amazon', salestotalprice, 0))           AS total_sale_price_amazon,
                     SUM(`if`(platform = 'Walmart', salestotalprice, 0))          AS total_sale_price_walmart,
                     COUNT(DISTINCT clientordercode)                              AS sale_order_count,
                     COUNT(DISTINCT `if`(isreturngoods = 1, clientordercode, NULL)) AS return_good_count,
                     COUNT(DISTINCT `if`(isreturngoods = 1, clientordercode, NULL)) /
                     COUNT(DISTINCT clientordercode)                              AS return_good_count_rate,
                     COUNT(DISTINCT `if`(isrefund = 1, clientordercode, NULL))           AS refund_count,
                     COUNT(DISTINCT `if`(isrefund = 1, clientordercode, NULL)) /
                     COUNT(DISTINCT clientordercode)                              AS refund_rate


                 FROM dwd_goodsmonitor_order_sale_order_detail
                 WHERE platform_fee < 100
                   AND hive_dt = DATE_SUB(`current_date`(), 1)
                 GROUP BY bundle),
     t_order_refund_order AS (SELECT
                                  t1.bundle            AS bundle,
                                  SUM(t2.refundamount) AS refundamount
                              FROM (SELECT
                                        clientordercode,
                                        bundle
                                    FROM dwd_goodsmonitor_order_sale_order_detail
                                    WHERE isrefund = 1
                                      AND hive_dt = DATE_SUB(`current_date`(), 1)) t1
                                       LEFT JOIN
                                   (SELECT
                                        clientordercode,
                                        refundamount
                                    FROM ods_goodsmonitor_order_refundorder
                                    WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t2
                                   ON t1.clientordercode = t2.clientordercode
                              GROUP BY t1.bundle),


     t_dws_order AS (SELECT
                         t1.referencecode                            AS bundle,
                         total_sale_price,
                         total_sale_price_ebay,
                         total_sale_price_amazon,
                         total_sale_price_walmart,
                         sale_order_count,
                         return_good_count,
                         return_good_count_rate,
                         `if`(t2.bundle IS NULL, 0, t2.refundamount) AS return_price,
                         refund_count,
                         refund_rate
                     FROM t_order t1
                              LEFT JOIN
                          t_order_refund_order t2
                          ON t1.referencecode = t2.bundle),
     t_dws_order_all AS (SELECT
                             bundle,
                             total_sale_price,
                             total_sale_price_ebay,
                             total_sale_price_amazon,
                             total_sale_price_walmart,
                             sale_order_count,
                             return_good_count,
                             return_good_count_rate,
                             return_price,
                             refund_count,
                             refund_rate
                         FROM t_dws_order
                         GROUP BY bundle, total_sale_price, total_sale_price_ebay,
                                  total_sale_price_amazon, total_sale_price_walmart,
                                  sale_order_count, return_good_count, return_good_count_rate,
                                  return_price, refund_count, refund_rate)


INSERT
OVERWRITE
TABLE
dws_goodsmonitor_order_bundle_statistics
SELECT *,
       DATE_SUB(`current_date`(), 1) AS dt
FROM t_dws_order_all
;


WITH t_listing AS (SELECT
                       bundle,
                       COUNT(DISTINCT publish_platform)                              AS publish_platform_count,
                       COUNT(DISTINCT `if`(publish_platform = 'ebay', shop, NULL))   AS publish_shop_count_ebay,
                       COUNT(DISTINCT `if`(publish_platform = 'ebay', sku, NULL))    AS listing_count_ebay,
                       COUNT(DISTINCT `if`(publish_platform = 'Amazon', shop, NULL)) AS publish_shop_count_amazon,
                       COUNT(DISTINCT `if`(publish_platform = 'Amazon', sku, NULL))  AS listing_count_amazon
                   FROM dwd_goodsmonitor_listing_listing_info
                   WHERE hive_dt = DATE_SUB(`current_date`(), 1)
                   GROUP BY bundle)
INSERT
OVERWRITE
TABLE
dws_goodsmonitor_listing_listing_bundle_statistics
SELECT *,
       DATE_SUB(`current_date`(), 1) AS dt
FROM t_listing
WHERE bundle != ''
  AND bundle IS NOT NULL;



WITH t_bundle_platform_fee AS (SELECT
                                   t1.bundle       AS bundle,
                                   t2.platform_fee AS platform_fee
                               FROM (SELECT
                                         bundle,
                                         publish_platform,
                                         shop
                                     FROM dwd_goodsmonitor_listing_listing_info
                                     WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t1
                                        LEFT JOIN
                                    (SELECT *
                                     FROM ods_pricefix_goods_platform_fee
                                     WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t2
                                    ON t1.shop = t2.seller AND t1.publish_platform = t2.platform_name),
-- 排除一个订单有多个sku的订单
     t_order_bundle AS (SELECT
                            t1.clientordercode AS clientordercode,
                            t2.bundle          AS bundle
                        FROM (SELECT
                                  clientordercode
                              FROM dwd_pricefix_order_sales_order_integration_part
                              WHERE hive_dt = DATE_SUB(`current_date`(), 1)
                              GROUP BY clientordercode
                              HAVING COUNT(DISTINCT bundle) = 1) t1
                                 LEFT JOIN
                             (SELECT
                                  clientordercode,
                                  bundle
                              FROM dwd_pricefix_order_sales_order_integration_part
                              WHERE hive_dt = DATE_SUB(`current_date`(), 1)
                              GROUP BY clientordercode, bundle) t2
                             ON t1.clientordercode = t2.clientordercode),
--     运费，取发货单的运费,多个发货单取平均值
     t_bundle_freight AS (SELECT
                              t1.referencecode           AS bundle,
                              AVG(t3.actualtotalfreight) AS freight
                          FROM (SELECT
                                    referencecode,
                                    brand
                                FROM dwd_goodsmonitor_systemproduct_bundle_detail
                                WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t1
                                   LEFT JOIN
                               (SELECT
                                    clientordercode,
                                    bundle
                                FROM t_order_bundle
                                GROUP BY clientordercode, bundle) t2
                               ON t1.referencecode = t2.bundle
                                   LEFT JOIN
                               (SELECT
                                    clientordercode,
                                    salesinvoiceid,
                                    actualtotalfreight
                                FROM ods_pricefix_order_salesinvoice
                                WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t3
                               ON t2.clientordercode = t3.clientordercode
                          GROUP BY t1.referencecode),
--     销售价，取最小值
     t_bundle_sale_price AS (SELECT
                                 bundle,
                                 MIN(CASE WHEN price != 0 THEN price END) AS sale_price
                             FROM dwd_goodsmonitor_listing_listing_info
                             WHERE hive_dt = DATE_SUB(`current_date`(), 1)
                             GROUP BY bundle),
     t_bundle_cost AS (SELECT
                           bundle          AS bundle,
                           MAX(goods_cost) AS cost
                       FROM ads_pricefix_order_bundle_sale_detail
                       WHERE hive_dt = DATE_SUB(`current_date`(), 1)
                       GROUP BY bundle),

     t_bundle_price AS (SELECT
                            t1.referencecode                                              AS bundle,
                            `if`(t2.sale_price IS NULL, 0, t2.sale_price)                 AS sale_price,
                            t6.cost                                                       AS bundle_cost,
                            t3.platform_fee                                               AS platform_fee,
                            `if`(t4.freight IS NULL, t5.brand_90_avg_freight, t4.freight) AS freight
                        FROM (SELECT
                                  referencecode,
                                  price,
                                  freight,
                                  brand
                              FROM dwd_goodsmonitor_systemproduct_bundle_detail
                              WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t1
                                 LEFT JOIN
                                 (SELECT bundle, sale_price FROM t_bundle_sale_price) t2
                                 ON t1.referencecode = t2.bundle
                                 LEFT JOIN
                             (SELECT
                                  bundle,
                                  AVG(platform_fee) AS platform_fee
                              FROM t_bundle_platform_fee
                              GROUP BY bundle) t3
                             ON t1.referencecode = t3.bundle
                                 LEFT JOIN
                             (SELECT
                                  bundle,
                                  freight
                              FROM t_bundle_freight
                              GROUP BY bundle, freight) t4
                             ON t1.referencecode = t4.bundle
                                 LEFT JOIN
                             (SELECT
                                  brand,
                                  MIN(brand_90_avg_freight) AS brand_90_avg_freight
                              FROM ads_pricefix_order_bundle_sale_detail
                              WHERE hive_dt = DATE_SUB(`current_date`(), 1)
                              GROUP BY brand) t5
                             ON t1.brand = t5.brand
                                 LEFT JOIN
                                 (SELECT bundle, cost FROM t_bundle_cost) t6
                                 ON t6.bundle = t1.referencecode),
     t_bundle_price_all AS (SELECT
                                bundle,
                                sale_price,
                                bundle_cost,
                                platform_fee,
                                freight
                            FROM t_bundle_price
                            GROUP BY bundle, sale_price, bundle_cost, platform_fee, freight)
INSERT
OVERWRITE
TABLE
dws_goodsmonitor_bundle_gross_profit_statistics
SELECT
    bundle,
    sale_price,
    bundle_cost,
    freight,
    `if`(sale_price = 0 OR bundle_cost = 0 OR freight > 999999999,
         0,
         sale_price - bundle_cost - freight - platform_fee * sale_price)                AS gross_profit,
    `if`(sale_price = 0 OR bundle_cost = 0 OR freight > 999999999,
         0,
         (sale_price - bundle_cost - freight - platform_fee * sale_price) / sale_price) AS gross_profit_rate,
    DATE_SUB(`current_date`(), 1)                                                       AS dt
FROM t_bundle_price_all;








