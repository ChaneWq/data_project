

SELECT
    bundle,
    brand,
    parttype
FROM dws_pricefix_order_order_bundle_detail
GROUP BY bundle, brand, parttype;


-- 供应商是否免运费(y)
SELECT
    t1.suppliername                                    AS suppliername,
    `if`(t2.supplier_name IS NULL, 0, t2.freight_free) AS supplier_freight
FROM (SELECT
          suppliername
      FROM dws_pricefix_order_order_bundle_detail
      WHERE suppliername != '**IS_NULL**'
      GROUP BY suppliername) t1
         LEFT JOIN
     (SELECT
          supplier_name,
          freight_free
      FROM ods_pricefix_supply_free_freight_supplier) t2
     ON t1.suppliername = t2.supplier_name;


-- 新供应商利润率(y)
SELECT
    t1.suppliername                                   AS suppliername,
    t1.platform                                       AS platform,
    `if`(t2.supplier_name IS NULL, 0, t2.profit_rate) AS supplier_profit_rate
FROM (SELECT
          suppliername,
          platform
      FROM dws_pricefix_order_order_bundle_detail
      WHERE suppliername != '**IS_NULL**'
        AND platform != '**IS_NULL**'
      GROUP BY suppliername, platform) t1
         LEFT JOIN
     (SELECT
          supplier_name,
          platform,
          profit_rate
      FROM ods_pricefix_supply_new_supplier_profit_rate) t2
     ON t1.suppliername = t2.supplier_name AND t1.platform = t2.platform;


-- 属性来源近90天平均运费(y)
SELECT
    source,
    ROUND(AVG(actualtotalfreight), 5) AS source_90_avg_freight
FROM dws_pricefix_order_order_bundle_detail
WHERE actualtotalfreight != 999999999.99000
  AND actualtotalfreight != 0
  AND source != '**IS_NULL**'

  AND orderdate > DATE_SUB(`current_date`(), 90)
  AND orderdate < `current_date`()
GROUP BY source;


-- pa近180天平均运费(y)
SELECT
    suppliername,
    ROUND(AVG(actualtotalfreight) * 1.05, 5) AS pa_180_avg_freight
FROM dws_pricefix_order_order_bundle_detail
WHERE suppliername = 'Parts Authority'
  AND actualtotalfreight != 0
  AND actualtotalfreight != 999999999.99000
  AND orderdate > DATE_SUB(`current_date`(), 180)
  AND orderdate < `current_date`()
GROUP BY suppliername;


-- 属性来源+PartType近90天平均运费(y)
SELECT
    source,
    parttype,
    ROUND(AVG(actualtotalfreight), 5) AS source_part_type_90_avg_freight
FROM dws_pricefix_order_order_bundle_detail
WHERE parttype != '**IS_NULL**'
  AND source != '**IS_NULL**'
  AND actualtotalfreight != 999999999.99000
  AND actualtotalfreight != 0
  AND orderdate > DATE_SUB(`current_date`(), 90)
  AND orderdate < `current_date`()
GROUP BY source, parttype;


-- Brand近90天平均运费(y)
SELECT
    brand,
    ROUND(AVG(actualtotalfreight), 5) AS brand_90_avg_freight
FROM dws_pricefix_order_order_bundle_detail
WHERE brand != '**IS_NULL**'
  AND actualtotalfreight != 999999999.99000
  AND actualtotalfreight != 0
  AND orderdate > DATE_SUB(`current_date`(), 90)
  AND orderdate < `current_date`()
GROUP BY brand;


-- 重量运费(多PN和非多PN的合并)(y)
WITH t_order_1_sku_mul AS (SELECT
                               clientordercode
                           FROM dws_pricefix_order_order_bundle_detail
                           WHERE shipweight != 999999999.99000
                             AND orderdate > DATE_SUB(`current_date`(), 180)
                             AND orderdate < `current_date`()
                           GROUP BY clientordercode
                           HAVING COUNT(sellersku) = 1),
     t_shipweight_up_mul AS (SELECT
                                 t1.clientordercode    AS clientordercode,
                                 t2.actualtotalfreight AS actualtotalfreight,
                                 CEIL(t2.shipweight)   AS shipweight_up,
                                 t2.source             AS source
                             FROM t_order_1_sku_mul t1
                                      LEFT JOIN
                                  (SELECT
                                       clientordercode,
                                       shipweight,
                                       actualtotalfreight,
                                       source
                                   FROM dws_pricefix_order_order_bundle_detail) t2
                                  ON t1.clientordercode = t2.clientordercode),
     t_min_max_mul AS (SELECT

                           shipweight_up                            AS max,
                           ROUND(AVG(actualtotalfreight) * 1.05, 5) AS avg_actualtotalfreight
                       FROM t_shipweight_up_mul
                       WHERE shipweight_up < 300
                         AND source IN (2, 3)
                       GROUP BY shipweight_up
                       HAVING COUNT(shipweight_up) >= 6
                       ORDER BY max),
     t_order_by_mul AS (SELECT
                            max,
                            avg_actualtotalfreight,
                            MAX(avg_actualtotalfreight) OVER (ORDER BY max) AS max_order
                        FROM t_min_max_mul),
     t_order_avg_actualtotalfreight_mul AS (SELECT
                                                LAG(max, 1, 0) OVER (ORDER BY max) AS min_weight,
                                                max                                AS max_weight,
                                                avg_actualtotalfreight,
                                                'mul_pn'                           AS source
                                            FROM t_order_by_mul
                                            WHERE avg_actualtotalfreight >= max_order),
     t_order_1_sku AS (SELECT
                           clientordercode
                       FROM dws_pricefix_order_order_bundle_detail
                       WHERE shipweight != 999999999.99000
                         AND orderdate > DATE_SUB(`current_date`(), 180)
                         AND orderdate < `current_date`()
                       GROUP BY clientordercode
                       HAVING COUNT(sellersku) = 1),
     t_shipweight_up AS (SELECT
                             t1.clientordercode    AS clientordercode,
                             t2.actualtotalfreight AS actualtotalfreight,
                             CEIL(t2.shipweight)   AS shipweight_up,
                             t2.source             AS source
                         FROM t_order_1_sku t1
                                  LEFT JOIN
                              (SELECT
                                   clientordercode,
                                   shipweight,
                                   actualtotalfreight,
                                   source
                               FROM dws_pricefix_order_order_bundle_detail) t2
                              ON t1.clientordercode = t2.clientordercode),
     t_min_max AS (SELECT

                       shipweight_up                            AS max,
                       ROUND(AVG(actualtotalfreight) * 1.05, 5) AS avg_actualtotalfreight
                   FROM t_shipweight_up
                   WHERE shipweight_up < 300
                     AND source IN (0, 1)
                   GROUP BY shipweight_up
                   HAVING COUNT(shipweight_up) >= 6
                   ORDER BY max),
     t_order_by AS (SELECT
                        max,
                        avg_actualtotalfreight,
                        MAX(avg_actualtotalfreight) OVER (ORDER BY max) AS max_order
                    FROM t_min_max),
     t_order_avg_actualtotalfreight AS (SELECT
                                            LAG(max, 1, 0) OVER (ORDER BY max) AS min_weight,
                                            max                                AS max_weight,
                                            avg_actualtotalfreight,
                                            'no_mul_pn'                        AS source
                                        FROM t_order_by
                                        WHERE avg_actualtotalfreight >= max_order)

SELECT
    min_weight,
    max_weight,
    avg_actualtotalfreight,
    source
FROM t_order_avg_actualtotalfreight_mul
UNION
SELECT
    min_weight,
    max_weight,
    avg_actualtotalfreight,
    source
FROM t_order_avg_actualtotalfreight;


-- bundle近90天平均运费(y)
SELECT
    bundle,
    ROUND(AVG(actualtotalfreight), 5) AS bundle_90_avg_freight
FROM dws_pricefix_order_order_bundle_detail
WHERE bundle != ''
  AND bundle != '**IS_NULL**'
  AND actualtotalfreight != 999999999.99000
  AND actualtotalfreight != 0
  AND orderdate > DATE_SUB(`current_date`(), 90)
  AND orderdate < `current_date`()
GROUP BY brand;


-- bundle近6个月利润最高月份的利润率(y)
WITH t_bundle_month_profit AS (SELECT
                                   bundle,

                                   DATE_FORMAT(orderdate, 'yyyy-MM') AS orderdate_month,
                                   profit,
                                   salestotalprice
                               FROM dws_pricefix_order_order_bundle_detail
                               WHERE bundle != ''
                                 AND bundle != '**IS_NULL**'
                                 AND platform = 'eBay'
                                 AND profit != 999999999.99000
                                 AND profit > 0
                                 AND suppliername = 'Parts Authority'
                                 AND DATE_FORMAT(orderdate, 'yyyy-MM') >
                                     DATE_FORMAT(ADD_MONTHS(`current_date`(), -6), 'yyyy-MM')),
--     6个月内每个月的利润求和
     t_bundle_month_sum_profit AS (SELECT
                                       bundle,

                                       orderdate_month,
                                       SUM(profit) AS sum_profit
                                   FROM t_bundle_month_profit
                                   GROUP BY bundle, orderdate_month),
--     最大利润月份
     t_bundle_max_profit AS (SELECT
                                 bundle,

                                 MAX(sum_profit) AS max_sum_profit
                             FROM t_bundle_month_sum_profit
                             GROUP BY bundle),
     t_max_profit_month AS (SELECT
                                t2.bundle          AS bundle,

                                t1.orderdate_month AS max_profit_orderdate_month,-- 最大利润的月份
                                t2.max_sum_profit  AS max_sum_profit             -- 最大利润月份的利润
                            FROM t_bundle_month_sum_profit t1
                                     RIGHT JOIN
                                 t_bundle_max_profit t2
                                 ON t1.bundle = t2.bundle
                                     AND t1.sum_profit = t2.max_sum_profit),
     t_bundle_month_sum_saleprice AS (SELECT
                                          bundle,

                                          orderdate_month,
                                          SUM(salestotalprice) AS sum_salestotalprice
                                      FROM t_bundle_month_profit
                                      GROUP BY bundle, orderdate_month)
SELECT
    t1.bundle                                            AS bundle,
    'eBay'                                               AS platform,
    ROUND(t1.max_sum_profit / t2.sum_salestotalprice, 5) AS profit_rate -- 近6个月利润最高月份的利润率
FROM t_max_profit_month t1
         LEFT JOIN
     t_bundle_month_sum_saleprice t2
     ON t1.max_profit_orderdate_month = t2.orderdate_month
         AND t1.bundle = t2.bundle
;


-- 热销售价(y)
SELECT
    t1.bundle                                            AS bundle,
    `if`(t2.bundle IS NULL, 999999999.99, t2.base_price) AS hot_price
FROM (SELECT bundle FROM dws_pricefix_order_order_bundle_detail GROUP BY bundle) t1
         LEFT JOIN
         (SELECT bundle, base_price FROM ods_pricefix_goods_hot_bundle) t2
         ON t1.bundle = t2.bundle;


-- 高频售价

-- 30天内订单数
WITH t_30_in AS (SELECT
                     bundle,
                     COUNT(`if`(orderdate > DATE_SUB(`current_date`(), 30) AND
                                orderdate < `current_date`(),
                                clientordercode,
                                NULL)
                         ) AS order_cnt_30_in
                 FROM dws_pricefix_order_order_bundle_detail
                 WHERE bundle != ''
                   AND bundle != '**IS_NULL**'
                   AND platform = 'eBay'
                 GROUP BY bundle),


     -- 60天内订单数
     t_60_in AS (SELECT
                     bundle,
                     COUNT(`if`(orderdate > DATE_SUB(`current_date`(), 60) AND
                                orderdate < `current_date`(),
                                clientordercode,
                                NULL)
                         ) AS order_cnt_60_in
                 FROM dws_pricefix_order_order_bundle_detail
                 WHERE bundle != ''
                   AND bundle != '**IS_NULL**'
                   AND platform = 'eBay'
                 GROUP BY bundle),
     -- 90天内订单数
     t_90_in AS (SELECT
                     bundle,
                     COUNT(`if`(orderdate > DATE_SUB(`current_date`(), 90) AND
                                orderdate < `current_date`(),
                                clientordercode,
                                NULL)
                         ) AS order_cnt_90_in
                 FROM dws_pricefix_order_order_bundle_detail
                 WHERE bundle != ''
                   AND bundle != '**IS_NULL**'
                   AND platform = 'eBay'
                 GROUP BY bundle),
     t_30_in_hot_bundle AS (SELECT
                                bundle
                            FROM t_30_in
                            WHERE order_cnt_30_in >= 5),
     t_30_in_hot_bundle_price AS (SELECT
                                      t1.bundle     AS bundle,
                                      t2.salesprice AS salesprice
                                  FROM t_30_in_hot_bundle t1
                                           LEFT JOIN
                                       (SELECT
                                            bundle,
                                            salesprice
                                        FROM dwm_pricefix_order_sales_order_integration_part
                                        WHERE orderdate > DATE_SUB(`current_date`(), 30)
                                          AND orderdate < `current_date`()
                                        GROUP BY clientordercode, bundle, salesprice) t2
                                       ON t1.bundle = t2.bundle),
     t_30_in_hot_bundle_price_percentile AS (SELECT
                                                 bundle,
                                                 ROUND(PERCENTILE_APPROX(salesprice, 0.25), 5) AS hot_price
                                             FROM t_30_in_hot_bundle_price
                                             GROUP BY bundle),

     t_60_in_hot_bundle AS (SELECT
                                bundle
                            FROM t_60_in
                            WHERE order_cnt_60_in >= 9
                              AND bundle NOT IN (SELECT bundle FROM t_30_in_hot_bundle)),
     t_60_in_hot_bundle_price AS (SELECT
                                      t1.bundle     AS bundle,
                                      t2.salesprice AS salesprice
                                  FROM t_60_in_hot_bundle t1
                                           LEFT JOIN
                                       (SELECT
                                            bundle,
                                            salesprice
                                        FROM dwm_pricefix_order_sales_order_integration_part
                                        WHERE orderdate > DATE_SUB(`current_date`(), 60)
                                          AND orderdate < `current_date`()
                                        GROUP BY clientordercode, bundle, salesprice) t2
                                       ON t1.bundle = t2.bundle),
     t_60_in_hot_bundle_price_percentile AS (SELECT
                                                 bundle,
                                                 ROUND(PERCENTILE_APPROX(salesprice, 0.25), 5) AS hot_price
                                             FROM t_60_in_hot_bundle_price
                                             GROUP BY bundle),

     t_90_in_hot_bundle AS (SELECT
                                bundle
                            FROM t_90_in
                            WHERE order_cnt_90_in >= 7
                              AND bundle NOT IN (SELECT bundle FROM t_30_in_hot_bundle)
                              AND bundle NOT IN (SELECT bundle FROM t_60_in_hot_bundle)),
     t_90_in_hot_bundle_price AS (SELECT
                                      t1.bundle     AS bundle,
                                      t2.salesprice AS salesprice
                                  FROM t_90_in_hot_bundle t1
                                           LEFT JOIN
                                       (SELECT
                                            bundle,
                                            salesprice
                                        FROM dwm_pricefix_order_sales_order_integration_part
                                        WHERE orderdate > DATE_SUB(`current_date`(), 90)
                                          AND orderdate < `current_date`()
                                        GROUP BY clientordercode, bundle, salesprice) t2
                                       ON t1.bundle = t2.bundle),
     t_90_in_hot_bundle_price_percentile AS (SELECT
                                                 bundle,
                                                 ROUND(PERCENTILE_APPROX(salesprice, 0.25), 5) AS hot_price
                                             FROM t_90_in_hot_bundle_price
                                             GROUP BY bundle)


SELECT *
FROM t_90_in_hot_bundle_price_percentile
UNION
(SELECT * FROM t_60_in_hot_bundle_price_percentile)
UNION
(SELECT * FROM t_30_in_hot_bundle_price_percentile);
;


-- 90天内最新出单售价(y)
WITH bundle_max_orderdate AS (SELECT
                                  bundle,
                                  MAX(orderdate) AS max_order_date
                              FROM dws_pricefix_order_order_bundle_detail
                              WHERE bundle != ''
                                AND bundle != '**IS_NULL**'
                                AND orderdate > DATE_SUB(`current_date`(), 90)
                                AND orderdate < `current_date`()
                              GROUP BY bundle)
SELECT
    t2.bundle                                            AS bundle,
    `if`(t1.bundle IS NULL, 999999999.99, t2.salesprice) AS latest_order_price
FROM bundle_max_orderdate t1
         RIGHT JOIN
     (SELECT
          bundle,
          orderdate,
          salesprice
      FROM dwm_pricefix_order_sales_order_integration_part
      WHERE bundle != ''
        AND bundle != '**IS_NULL**'
      GROUP BY bundle, orderdate, salesprice) t2
     ON t1.bundle = t2.bundle AND t1.max_order_date = t2.orderdate;


-- 近6个月最高利润的月份Brand+PartType利润率
WITH t_brand_parttype_month_profit AS (SELECT
                                           brand,
                                           parttype,
                                           DATE_FORMAT(orderdate, 'yyyy-MM') AS orderdate_month,
                                           profit,
                                           salestotalprice
                                       FROM dws_pricefix_order_order_bundle_detail
                                       WHERE bundle != ''
                                         AND bundle != '**IS_NULL**'
                                         AND platform = 'eBay'
                                         AND profit != 999999999.99000
                                         AND actualcosttotal != 999999999.99000
                                         AND actualtotalfreight != 999999999.99000
                                         AND shipweight != 999999999.99000
                                         AND suppliername != '**IS_NULL**'
                                         AND DATE_FORMAT(orderdate, 'yyyy-MM') >
                                             DATE_FORMAT(ADD_MONTHS(`current_date`(), -7), 'yyyy-MM')),
--     6个月内每个月的利润求和
     t_brand_parttype_month_sum_profit AS (SELECT
                                               brand,
                                               parttype,
                                               orderdate_month,
                                               SUM(profit) AS sum_profit
                                           FROM t_brand_parttype_month_profit
                                           GROUP BY brand,
                                                    parttype, orderdate_month),
--     最大利润月份
     t_brand_parttype_max_profit AS (SELECT
                                         brand,
                                         parttype,
                                         MAX(sum_profit) AS max_sum_profit
                                     FROM t_brand_parttype_month_sum_profit
                                     GROUP BY brand,
                                              parttype),
     t_brand_parttype_max_profit_month AS (SELECT
                                               t2.brand           AS brand,
                                               t2.parttype        AS parttype,

                                               t1.orderdate_month AS max_profit_orderdate_month,-- 最大利润的月份
                                               t2.max_sum_profit  AS max_sum_profit             -- 最大利润月份的利润
                                           FROM t_brand_parttype_month_sum_profit t1
                                                    RIGHT JOIN
                                                t_brand_parttype_max_profit t2
                                                ON t1.brand = t2.brand
                                                    AND t1.parttype = t2.parttype
                                                    AND t1.sum_profit = t2.max_sum_profit),
     t_brand_parttype_month_sum_saleprice AS (SELECT
                                                  brand,
                                                  parttype,
                                                  orderdate_month,
                                                  SUM(salestotalprice) AS sum_salestotalprice
                                              FROM t_brand_parttype_month_profit
                                              GROUP BY brand,
                                                       parttype, orderdate_month)
SELECT
    t1.brand                                             AS brand,
    t1.parttype                                          AS parttype,
    'eBay'                                               AS platform,
    ROUND(t1.max_sum_profit / t2.sum_salestotalprice, 5) AS profit_rate -- 近6个月利润最高月份的利润率
FROM t_brand_parttype_max_profit_month t1
         LEFT JOIN
     t_brand_parttype_month_sum_saleprice t2
     ON t1.max_profit_orderdate_month = t2.orderdate_month
         AND t1.brand = t2.brand AND t1.parttype = t2.parttype
WHERE t1.brand != '**IS_NULL**'
  AND t1.parttype != '**IS_NULL**';


-- 近6个月最高利润的月份Brand利润率
WITH t_brand_parttype_month_profit AS (SELECT
                                           brand,
                                           DATE_FORMAT(orderdate, 'yyyy-MM') AS orderdate_month,
                                           profit,
                                           salestotalprice
                                       FROM dws_pricefix_order_order_bundle_detail
                                       WHERE bundle != ''
                                         AND bundle != '**IS_NULL**'
                                         AND platform = 'eBay'
                                         AND profit != 999999999.99000
                                         AND actualcosttotal != 999999999.99000
                                         AND actualtotalfreight != 999999999.99000
                                         AND shipweight != 999999999.99000
                                         AND suppliername != '**IS_NULL**'
                                         AND DATE_FORMAT(orderdate, 'yyyy-MM') >
                                             DATE_FORMAT(ADD_MONTHS(`current_date`(), -7), 'yyyy-MM')),
--     6个月内每个月的利润求和
     t_brand_parttype_month_sum_profit AS (SELECT
                                               brand,
                                               orderdate_month,
                                               SUM(profit) AS sum_profit
                                           FROM t_brand_parttype_month_profit
                                           GROUP BY brand, orderdate_month),
--     最大利润月份
     t_brand_parttype_max_profit AS (SELECT
                                         brand,
                                         MAX(sum_profit) AS max_sum_profit
                                     FROM t_brand_parttype_month_sum_profit
                                     GROUP BY brand),
     t_brand_parttype_max_profit_month AS (SELECT
                                               t2.brand           AS brand,
                                               t2.max_sum_profit  AS max_profit,

                                               t1.orderdate_month AS max_profit_orderdate_month,-- 最大利润的月份
                                               t2.max_sum_profit  AS max_sum_profit             -- 最大利润月份的利润
                                           FROM t_brand_parttype_month_sum_profit t1
                                                    RIGHT JOIN
                                                t_brand_parttype_max_profit t2
                                                ON t1.brand = t2.brand
                                                    AND t1.sum_profit = t2.max_sum_profit),
     t_brand_parttype_month_sum_saleprice AS (SELECT
                                                  brand,
                                                  orderdate_month,
                                                  SUM(salestotalprice) AS sum_salestotalprice
                                              FROM t_brand_parttype_month_profit
                                              GROUP BY brand, orderdate_month)
SELECT
    t1.brand                                             AS brand,
    'eBay'                                               AS platform,
    ROUND(t1.max_sum_profit / t2.sum_salestotalprice, 5) AS profit_rate -- 近6个月利润最高月份的利润率
FROM t_brand_parttype_max_profit_month t1
         LEFT JOIN
     t_brand_parttype_month_sum_saleprice t2
     ON t1.max_profit_orderdate_month = t2.orderdate_month
         AND t1.brand = t2.brand
WHERE t1.brand != '**IS_NULL**';


-- 近6个月最高利润的月份来源利润率
WITH t_brand_parttype_month_profit AS (SELECT
                                           source,
                                           DATE_FORMAT(orderdate, 'yyyy-MM') AS orderdate_month,
                                           profit,
                                           salestotalprice
                                       FROM dws_pricefix_order_order_bundle_detail
                                       WHERE bundle != ''
                                         AND bundle != '**IS_NULL**'
                                         AND platform = 'eBay'
                                         AND profit != 999999999.99000
                                         AND actualcosttotal != 999999999.99000
                                         AND actualtotalfreight != 999999999.99000
                                         AND shipweight != 999999999.99000
                                         AND suppliername != '**IS_NULL**'
                                         AND DATE_FORMAT(orderdate, 'yyyy-MM') >
                                             DATE_FORMAT(ADD_MONTHS(`current_date`(), -7), 'yyyy-MM')),
--     6个月内每个月的利润求和
     t_brand_parttype_month_sum_profit AS (SELECT
                                               source,
                                               orderdate_month,
                                               SUM(profit) AS sum_profit
                                           FROM t_brand_parttype_month_profit
                                           GROUP BY source, orderdate_month),
--     最大利润月份
     t_brand_parttype_max_profit AS (SELECT
                                         source,
                                         MAX(sum_profit) AS max_sum_profit
                                     FROM t_brand_parttype_month_sum_profit
                                     GROUP BY source),
     t_brand_parttype_max_profit_month AS (SELECT
                                               t2.source          AS source,
                                               t1.orderdate_month AS max_profit_orderdate_month,-- 最大利润的月份
                                               t2.max_sum_profit  AS max_sum_profit             -- 最大利润月份的利润
                                           FROM t_brand_parttype_month_sum_profit t1
                                                    RIGHT JOIN
                                                t_brand_parttype_max_profit t2
                                                ON t1.source = t2.source
                                                    AND t1.sum_profit = t2.max_sum_profit),
     t_brand_parttype_month_sum_saleprice AS (SELECT
                                                  source,
                                                  orderdate_month,
                                                  SUM(salestotalprice) AS sum_salestotalprice
                                              FROM t_brand_parttype_month_profit
                                              GROUP BY source, orderdate_month)
SELECT
    t1.source                                            AS source,
    'eBay'                                               AS platform,
    ROUND(t1.max_sum_profit / t2.sum_salestotalprice, 5) AS profit_rate -- 近6个月利润最高月份的利润率
FROM t_brand_parttype_max_profit_month t1
         LEFT JOIN
     t_brand_parttype_month_sum_saleprice t2
     ON t1.max_profit_orderdate_month = t2.orderdate_month
         AND t1.source = t2.source
WHERE t1.source != '**IS_NULL**';


-- 90天内最新一单的单价
WITH bundle_max_orderdate_90
         AS (SELECT
                 bundle,
                 MAX(orderdate) AS max_order_date
             FROM dws_pricefix_order_order_bundle_detail
             WHERE bundle != ''
               AND bundle != '**IS_NULL**'
               AND platform = 'eBay'
               AND profit != 999999999.99000
               AND actualcosttotal != 999999999.99000
               AND actualtotalfreight != 999999999.99000
               AND shipweight != 999999999.99000
               AND orderdate > DATE_SUB(`current_date`(), 90)
               AND orderdate < `current_date`()
             GROUP BY bundle)
SELECT
    t2.bundle                                            AS bundle,
    t1.max_order_date,
    `if`(t1.bundle IS NULL, 999999999.99, t2.salesprice) AS latest_order_90_sale_price
FROM bundle_max_orderdate_90 t1
         LEFT JOIN
     (SELECT
          bundle,
          orderdate,
          salesprice
      FROM dwm_pricefix_order_sales_order_integration_part
      WHERE bundle != ''
        AND bundle != '**IS_NULL**'
      GROUP BY bundle, orderdate, salesprice) t2
     ON t1.bundle = t2.bundle AND t1.max_order_date = t2.orderdate;


-- 120天内最新一单的单价
WITH bundle_max_orderdate_120
         AS (SELECT
                 bundle,
                 MAX(orderdate) AS max_order_date
             FROM dws_pricefix_order_order_bundle_detail
             WHERE bundle != ''
               AND bundle != '**IS_NULL**'
               AND platform = 'eBay'
               AND profit != 999999999.99000
               AND actualcosttotal != 999999999.99000
               AND actualtotalfreight != 999999999.99000
               AND shipweight != 999999999.99000
               AND orderdate > DATE_SUB(`current_date`(), 120)
               AND orderdate < `current_date`()
             GROUP BY bundle)
SELECT
    t2.bundle                                            AS bundle,
    t1.max_order_date,
    `if`(t1.bundle IS NULL, 999999999.99, t2.salesprice) AS latest_order_120_sale_price
FROM bundle_max_orderdate_120 t1
         LEFT JOIN
     (SELECT
          bundle,
          orderdate,
          salesprice
      FROM dwm_pricefix_order_sales_order_integration_part
      WHERE bundle != ''
        AND bundle != '**IS_NULL**'
      GROUP BY bundle, orderdate, salesprice) t2
     ON t1.bundle = t2.bundle AND t1.max_order_date = t2.orderdate;


-- 180天内最新一单的单价
WITH bundle_max_orderdate_180
         AS (SELECT
                 bundle,
                 MAX(orderdate) AS max_order_date
             FROM dws_pricefix_order_order_bundle_detail
             WHERE bundle != ''
               AND bundle != '**IS_NULL**'
               AND platform = 'eBay'
               AND profit != 999999999.99000
               AND actualcosttotal != 999999999.99000
               AND actualtotalfreight != 999999999.99000
               AND shipweight != 999999999.99000
               AND orderdate > DATE_SUB(`current_date`(), 180)
               AND orderdate < `current_date`()
             GROUP BY bundle)
SELECT
    t2.bundle                                            AS bundle,
    t1.max_order_date,
    `if`(t1.bundle IS NULL, 999999999.99, t2.salesprice) AS latest_order_180_sale_price
FROM bundle_max_orderdate_180 t1
         LEFT JOIN
     (SELECT
          bundle,
          orderdate,
          salesprice
      FROM dwm_pricefix_order_sales_order_integration_part
      WHERE bundle != ''
        AND bundle != '**IS_NULL**'
      GROUP BY bundle, orderdate, salesprice) t2
     ON t1.bundle = t2.bundle AND t1.max_order_date = t2.orderdate;


-- 240天内最新一单的单价
WITH bundle_max_orderdate_240
         AS (SELECT
                 bundle,
                 MAX(orderdate) AS max_order_date
             FROM dws_pricefix_order_order_bundle_detail
             WHERE bundle != ''
               AND bundle != '**IS_NULL**'
               AND platform = 'eBay'
               AND profit != 999999999.99000
               AND actualcosttotal != 999999999.99000
               AND actualtotalfreight != 999999999.99000
               AND shipweight != 999999999.99000
               AND orderdate > DATE_SUB(`current_date`(), 240)
               AND orderdate < `current_date`()
             GROUP BY bundle)
SELECT
    t2.bundle                                            AS bundle,
    t1.max_order_date,
    `if`(t1.bundle IS NULL, 999999999.99, t2.salesprice) AS latest_order_240_sale_price
FROM bundle_max_orderdate_240 t1
         LEFT JOIN
     (SELECT
          bundle,
          orderdate,
          salesprice
      FROM dwm_pricefix_order_sales_order_integration_part
      WHERE bundle != ''
        AND bundle != '**IS_NULL**'
      GROUP BY bundle, orderdate, salesprice) t2
     ON t1.bundle = t2.bundle AND t1.max_order_date = t2.orderdate;


-- 360天内最新一单的单价
WITH bundle_max_orderdate_360
         AS (SELECT
                 bundle,
                 MAX(orderdate) AS max_order_date
             FROM dws_pricefix_order_order_bundle_detail
             WHERE bundle != ''
               AND bundle != '**IS_NULL**'
               AND platform = 'eBay'
               AND profit != 999999999.99000
               AND actualcosttotal != 999999999.99000
               AND actualtotalfreight != 999999999.99000
               AND shipweight != 999999999.99000
               AND orderdate > DATE_SUB(`current_date`(), 360)
               AND orderdate < `current_date`()
             GROUP BY bundle)
SELECT
    t2.bundle                                            AS bundle,
    t1.max_order_date,
    `if`(t1.bundle IS NULL, 999999999.99, t2.salesprice) AS latest_order_360_sale_price
FROM bundle_max_orderdate_360 t1
         LEFT JOIN
     (SELECT
          bundle,
          orderdate,
          salesprice
      FROM dwm_pricefix_order_sales_order_integration_part
      WHERE bundle != ''
        AND bundle != '**IS_NULL**'
      GROUP BY bundle, orderdate, salesprice) t2
     ON t1.bundle = t2.bundle AND t1.max_order_date = t2.orderdate;

-- 360天外最新一单的单价
WITH bundle_max_orderdate_360_out
         AS (SELECT
                 bundle,
                 MAX(orderdate) AS max_order_date
             FROM dws_pricefix_order_order_bundle_detail
             WHERE bundle != ''
               AND bundle != '**IS_NULL**'
               AND platform = 'eBay'
               AND profit != 999999999.99000
               AND actualcosttotal != 999999999.99000
               AND actualtotalfreight != 999999999.99000
               AND shipweight != 999999999.99000
               AND orderdate < DATE_SUB(`current_date`(), 360)

             GROUP BY bundle)
SELECT
    t2.bundle                                            AS bundle,
    t1.max_order_date,
    `if`(t1.bundle IS NULL, 999999999.99, t2.salesprice) AS latest_order_360_out_sale_price
FROM bundle_max_orderdate_360_out t1
         LEFT JOIN
     (SELECT
          bundle,
          orderdate,
          salesprice
      FROM dwm_pricefix_order_sales_order_integration_part
      WHERE bundle != ''
        AND bundle != '**IS_NULL**'
      GROUP BY bundle, orderdate, salesprice) t2
     ON t1.bundle = t2.bundle AND t1.max_order_date = t2.orderdate;

-- 30天内订单数
SELECT
    bundle,
    COUNT(`if`(orderdate > DATE_SUB(`current_date`(), 30) AND
               orderdate < `current_date`(),
               clientordercode,
               NULL)
        ) AS order_cnt_30_in
FROM dws_pricefix_order_order_bundle_detail
WHERE bundle != ''
  AND bundle != '**IS_NULL**'
GROUP BY bundle;

-- 60天内订单数
SELECT
    bundle,
    COUNT(`if`(orderdate > DATE_SUB(`current_date`(), 60) AND
               orderdate < `current_date`(),
               clientordercode,
               NULL)
        ) AS order_cnt_60_in
FROM dws_pricefix_order_order_bundle_detail
WHERE bundle != ''
  AND bundle != '**IS_NULL**'
GROUP BY bundle;

-- 90天内订单数
SELECT
    bundle,
    COUNT(`if`(orderdate > DATE_SUB(`current_date`(), 90) AND
               orderdate < `current_date`(),
               clientordercode,
               NULL)
        ) AS order_cnt_90_in
FROM dws_pricefix_order_order_bundle_detail
WHERE bundle != ''
  AND bundle != '**IS_NULL**'
GROUP BY bundle;


