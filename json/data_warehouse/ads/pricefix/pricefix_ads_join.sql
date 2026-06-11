USE %hive_db_name%;

with t_bun as(
    SELECT
        bundle,
        platform,
        brand,
        parttype,
        actualcosttotal,
        suppliername,
        source,
        shipweight
    FROM dws_pricefix_order_order_bundle_detail
    WHERE bundle != ''
      AND bundle != '**IS_NULL**'
      AND hive_dt = DATE_SUB(`current_date`(), 1)
    GROUP BY bundle,
             platform,
             brand,
             parttype,
             actualcosttotal,
             suppliername,
             source,
             shipweight
),
     -- bundle为未排序的，t1的bundle是已经排序的，该步将排序的转为未排序的
     t_bundle_base as (
         select nvl(nvl(t2.referencecode,t3.referencecode),t1.bundle) bundle,
                platform,
                brand,
                parttype,
                actualcosttotal,
                suppliername,
                t1.source,
                shipweight
         from t_bun t1
                  left join (
             select referencecode,
                    brandid,
                    source,
                    systemcategorythirdid,
                    weight,
                    CONCAT_WS(',',
                              SORT_ARRAY(
                                      SPLIT(
                                              IF(referencecode NOT LIKE '%=%' AND
                                                 referencecode != '',
                                                 CONCAT(referencecode, '=1'),
                                                 referencecode), ','
                                      ))) AS bundle
             from ods_pricefix_systemproduct_systemproduct
             WHERE hive_dt = DATE_SUB(`current_date`(), 1)
         ) t2
                            on t1.bundle = t2.bundle
                  left join (
             SELECT
                 CONCAT_WS(',',
                           SORT_ARRAY(
                                   SPLIT(
                                           IF(t1.referencecode NOT LIKE '%=%' AND
                                              t1.referencecode != '',
                                              CONCAT(t1.referencecode, '=1'),
                                              t1.referencecode), ','
                                   ))) AS bundle,
                 referencecode
             FROM (SELECT
                       referencecode
                   FROM ods_pricefix_systemproduct_multibrandsystemproduct
                   WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t1
         ) t3
                            on t1.bundle = t3.bundle
         GROUP BY nvl(nvl(t2.referencecode,t3.referencecode),t1.bundle),
                  platform,
                  brand,
                  parttype,
                  actualcosttotal,
                  suppliername,
                  t1.source,
                  shipweight
     ),
     t_bundle_u as (
         select bundle,
                platform,
                brand,
                parttype,
                actualcosttotal,
                suppliername,
                source,
                shipweight,
                if(t2.weight_freight is null,999999999.99000,t2.weight_freight) weight_freight
         from t_bundle_base t1
                  left join
              (select *
               from ads_pricefix_other_weight_freight_range
               where hive_dt = '2025-03-09') t2
              on t1.shipweight >= t2.min_weight
                  and t1.shipweight < t2.max_weight
                  and ((t1.source in ('0','1') and t2.mul_pn='0') or (t1.source in ('2','3') and t2.mul_pn = '1'))
     ),
     t_supplier_freight AS (
         -- 供应商是否免运费(y)
         SELECT
             t1.suppliername                                    AS suppliername,
             t1.brand,
             `if`(t2.supplier_name IS NULL, 0, t2.freight_free) AS supplier_freight
         FROM (SELECT
                   suppliername,
                   brand
               FROM dws_pricefix_order_order_bundle_detail
               WHERE suppliername != '**IS_NULL**'
                 AND brand != '**IS_NULL**'
                 AND hive_dt = DATE_SUB(`current_date`(), 1)
               GROUP BY suppliername, brand) t1
                  LEFT JOIN
              (SELECT
                   supplier_name,
                   brand,
                   freight_free
               FROM ods_pricefix_supply_free_freight_supplier
               WHERE hive_dt = (SELECT MAX(hive_dt) FROM ods_pricefix_supply_free_freight_supplier)) t2
              ON t1.suppliername = t2.supplier_name AND t1.brand = t2.brand),
     t_supplier_profit_rate AS (
         -- 新供应商利润率(y)
         SELECT
             t1.suppliername                              AS suppliername,
             t1.platform                                  AS platform,
             `if`(t2.supplier IS NULL, 0, t2.profit_rate) AS supplier_profit_rate
         FROM (SELECT
                   suppliername,
                   platform
               FROM dws_pricefix_order_order_bundle_detail
               WHERE suppliername != '**IS_NULL**'
                 AND platform != '**IS_NULL**'
                 AND hive_dt = DATE_SUB(`current_date`(), 1)
               GROUP BY suppliername, platform) t1
                  LEFT JOIN
              (SELECT
                   supplier,
                   platform,
                   profit_rate
               FROM ods_pricefix_supply_new_supplier_profit_rate
               WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t2
              ON t1.suppliername = t2.supplier AND t1.platform = t2.platform),
     t_source_90_avg_fright AS (
         -- 属性来源近90天平均运费(y)
         SELECT
             source,
             ROUND(AVG(actualtotalfreight), 5) AS source_90_avg_freight
         FROM dws_pricefix_order_order_bundle_detail
         WHERE actualtotalfreight != 999999999.99000
           AND actualtotalfreight != 0
           AND source != '**IS_NULL**'
           AND suppliername IN ('Parts Authority')
           AND platform IN ('eBay', 'Amazon', 'Walmart')
           AND orderdate > DATE_SUB(`current_date`(), 90)
           AND orderdate < `current_date`()
           AND hive_dt = DATE_SUB(`current_date`(), 1)
         GROUP BY source),
     t_pa_180_avg_freight AS (
         -- bundle 180天平均运费
         -- pa近180天平均运费(y)
         SELECT
             bundle,
             ROUND(AVG(actualtotalfreight) * 1.05, 5) AS pa_180_avg_freight
         FROM dws_pricefix_order_order_bundle_detail
         WHERE suppliername IN ('Parts Authority', 'MRM')
           AND actualtotalfreight != 0
           AND actualtotalfreight != 999999999.99000
           AND platform IN ('eBay', 'Amazon', 'Walmart')
           AND orderdate > DATE_SUB(`current_date`(), 180)
           AND orderdate < `current_date`()
           AND hive_dt = DATE_SUB(`current_date`(), 1)
         GROUP BY bundle),
     t_source_parttype_90_avg_freight AS (
         -- 属性来源+PartType近90天平均运费(y)
         SELECT
             source,
             parttype,
             ROUND(AVG(actualtotalfreight), 5) AS source_part_type_90_avg_freight
         FROM dws_pricefix_order_order_bundle_detail
         WHERE parttype != '**IS_NULL**'
           AND source != '**IS_NULL**'
           AND platform IN ('eBay', 'Amazon', 'Walmart')
           AND suppliername IN ('Parts Authority')
           AND actualtotalfreight != 999999999.99000
           AND actualtotalfreight != 0
           AND orderdate > DATE_SUB(`current_date`(), 90)
           AND orderdate < `current_date`()
           AND hive_dt = DATE_SUB(`current_date`(), 1)
         GROUP BY source, parttype),
     t_brand_90_avg_freight AS (
         -- Brand近90天平均运费(y)
         SELECT
             brand,
             ROUND(AVG(actualtotalfreight), 5) AS brand_90_avg_freight
         FROM dws_pricefix_order_order_bundle_detail
         WHERE brand != '**IS_NULL**'
           AND actualtotalfreight != 999999999.99000
           AND actualtotalfreight != 0
           AND platform IN ('eBay', 'Amazon', 'Walmart')
           AND suppliername IN ('Parts Authority')
           AND orderdate > DATE_SUB(`current_date`(), 90)
           AND orderdate < `current_date`()
           AND hive_dt = DATE_SUB(`current_date`(), 1)
         GROUP BY brand),
     t_bundle_90_avg_freight AS (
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
           AND hive_dt = DATE_SUB(`current_date`(), 1)
         GROUP BY bundle),
     t_bundle_profit_rate AS (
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
                                          AND orderdate != '3000-01-01'
                                          AND DATE_FORMAT(orderdate, 'yyyy-MM') >
                                              DATE_FORMAT(ADD_MONTHS(`current_date`(), -6), 'yyyy-MM')
                                          AND DATE_FORMAT(orderdate, 'yyyy-MM') !=
                                              DATE_FORMAT(`current_date`(), 'yyyy-MM')
                                          AND hive_dt = DATE_SUB(`current_date`(), 1)),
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
                  AND t1.bundle = t2.bundle),
     t_high_price AS (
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
                            AND hive_dt = DATE_SUB(`current_date`(), 1)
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
                            AND hive_dt = DATE_SUB(`current_date`(), 1)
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
                            AND hive_dt = DATE_SUB(`current_date`(), 1)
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
                                                   AND hive_dt = DATE_SUB(`current_date`(), 1)
                                                 GROUP BY clientordercode, bundle, salesprice) t2
                                                ON t1.bundle = t2.bundle),
              t_30_in_hot_bundle_price_percentile AS (SELECT
                                                          bundle,
                                                          ROUND(PERCENTILE_APPROX(salesprice, 0.25), 5) AS high_bundle_price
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
                                                   AND hive_dt = DATE_SUB(`current_date`(), 1)
                                                 GROUP BY clientordercode, bundle, salesprice) t2
                                                ON t1.bundle = t2.bundle),
              t_60_in_hot_bundle_price_percentile AS (SELECT
                                                          bundle,
                                                          ROUND(PERCENTILE_APPROX(salesprice, 0.25), 5) AS high_bundle_price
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
                                                   AND hive_dt = DATE_SUB(`current_date`(), 1)
                                                 GROUP BY clientordercode, bundle, salesprice) t2
                                                ON t1.bundle = t2.bundle),
              t_90_in_hot_bundle_price_percentile AS (SELECT
                                                          bundle,
                                                          ROUND(PERCENTILE_APPROX(salesprice, 0.25), 5) AS high_bundle_price
                                                      FROM t_90_in_hot_bundle_price
                                                      GROUP BY bundle)


         SELECT
             bundle,
             high_bundle_price
         FROM t_90_in_hot_bundle_price_percentile
         UNION
         (SELECT bundle, high_bundle_price FROM t_60_in_hot_bundle_price_percentile)
         UNION
         (SELECT bundle, high_bundle_price FROM t_30_in_hot_bundle_price_percentile)),
     t_hot_sale_price AS (
         -- 热销售价(y)
         SELECT
             t1.bundle                                            AS bundle,
             `if`(t2.bundle IS NULL, 999999999.99, t2.base_price) AS hot_price
         FROM (SELECT
                   bundle
               FROM dws_pricefix_order_order_bundle_detail
               WHERE hive_dt = DATE_SUB(`current_date`(), 1)
               GROUP BY bundle) t1
                  LEFT JOIN
              (SELECT
                   bundle,
                   base_price
               FROM ods_pricefix_goods_hot_bundle
               WHERE hive_dt = (SELECT MAX(hive_dt) FROM ods_pricefix_goods_hot_bundle)) t2
              ON t1.bundle = t2.bundle),
     t_brand_parttype_6_month_profit_rate AS (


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
--                                                   AND suppliername != '**IS_NULL**'
                                                  AND orderdate != '3000-01-01'
                                                  AND DATE_FORMAT(orderdate, 'yyyy-MM') >
                                                      DATE_FORMAT(ADD_MONTHS(`current_date`(), -7), 'yyyy-MM')
                                                  AND DATE_FORMAT(orderdate, 'yyyy-MM') !=
                                                      DATE_FORMAT(`current_date`(), 'yyyy-MM')
                                                  AND hive_dt = DATE_SUB(`current_date`(), 1)
                                                GROUP BY brand, parttype, orderdate, profit, salestotalprice),
--     6个月内每个月的利润求和
              t_brand_parttype_month_sum_profit AS (SELECT
                                                        brand,
                                                        parttype,
                                                        orderdate_month,
                                                        SUM(profit)                        AS sum_profit,
                                                        SUM(profit) / SUM(salestotalprice) AS profit_rate
                                                    FROM t_brand_parttype_month_profit
                                                    GROUP BY brand,
                                                             parttype, orderdate_month),
--     最大利润月份
              t_brand_parttype_max_profit AS (SELECT
                                                  brand,
                                                  parttype,
                                                  MAX(sum_profit) AS max_sum_profit
                                              FROM t_brand_parttype_month_sum_profit
                                              WHERE profit_rate >= 0.005
                                                AND profit_rate <= 0.3
                                              GROUP BY brand, parttype),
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
           AND t1.parttype != '**IS_NULL**'),
     t_brand_6_month_profit_rate AS (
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
                                                  AND orderdate != '3000-01-01'
--                                                   AND suppliername != '**IS_NULL**'
                                                  AND DATE_FORMAT(orderdate, 'yyyy-MM') >
                                                      DATE_FORMAT(ADD_MONTHS(`current_date`(), -7), 'yyyy-MM')
                                                  AND DATE_FORMAT(orderdate, 'yyyy-MM') !=
                                                      DATE_FORMAT(`current_date`(), 'yyyy-MM')
                                                  AND hive_dt = DATE_SUB(`current_date`(), 1)
                                                GROUP BY brand, orderdate, profit, salestotalprice),
--     6个月内每个月的利润求和
              t_brand_parttype_month_sum_profit AS (SELECT
                                                        brand,
                                                        orderdate_month,
                                                        SUM(profit)                        AS sum_profit,
                                                        SUM(profit) / SUM(salestotalprice) AS profit_rate
                                                    FROM t_brand_parttype_month_profit
                                                    GROUP BY brand, orderdate_month),
--     最大利润月份
              t_brand_parttype_max_profit AS (SELECT
                                                  brand,
                                                  MAX(sum_profit) AS max_sum_profit
                                              FROM t_brand_parttype_month_sum_profit
                                              WHERE profit_rate >= 0.005
                                                AND profit_rate <= 0.3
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
         WHERE t1.brand != '**IS_NULL**'),
     t_source_6_month_profit_rate AS (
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
                                                  AND orderdate != '3000-01-01'
--                                                   AND suppliername != '**IS_NULL**'
                                                  AND DATE_FORMAT(orderdate, 'yyyy-MM') >
                                                      DATE_FORMAT(ADD_MONTHS(`current_date`(), -7), 'yyyy-MM')
                                                  AND DATE_FORMAT(orderdate, 'yyyy-MM') !=
                                                      DATE_FORMAT(`current_date`(), 'yyyy-MM')
                                                  AND hive_dt = DATE_SUB(`current_date`(), 1)
                                                GROUP BY source, orderdate, profit, salestotalprice),
--     6个月内每个月的利润求和
              t_brand_parttype_month_sum_profit AS (SELECT
                                                        source,
                                                        orderdate_month,
                                                        SUM(profit)                        AS sum_profit,
                                                        SUM(profit) / SUM(salestotalprice) AS profit_rate
                                                    FROM t_brand_parttype_month_profit
                                                    GROUP BY source, orderdate_month),
--     最大利润月份
              t_brand_parttype_max_profit AS (SELECT
                                                  source,
                                                  MAX(sum_profit) AS max_sum_profit
                                              FROM t_brand_parttype_month_sum_profit
                                              WHERE profit_rate >= 0.005
                                                AND profit_rate <= 0.3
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
         WHERE t1.source != '**IS_NULL**'),
     t_sale_price_90_in_latest AS (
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
                        AND hive_dt = DATE_SUB(`current_date`(), 1)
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
                 AND platform = 'eBay'
                 AND bundle != '**IS_NULL**'
                 AND hive_dt = DATE_SUB(`current_date`(), 1)
               GROUP BY bundle, orderdate, salesprice) t2
              ON t1.bundle = t2.bundle AND t1.max_order_date = t2.orderdate),
     t_sale_price_120_in_latest AS (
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
                        AND hive_dt = DATE_SUB(`current_date`(), 1)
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
                 AND platform = 'eBay'
                 AND hive_dt = DATE_SUB(`current_date`(), 1)
               GROUP BY bundle, orderdate, salesprice) t2
              ON t1.bundle = t2.bundle AND t1.max_order_date = t2.orderdate),
     t_sale_price_180_in_latest AS (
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
                        AND hive_dt = DATE_SUB(`current_date`(), 1)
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
                 AND platform = 'eBay'
                 AND hive_dt = DATE_SUB(`current_date`(), 1)
               GROUP BY bundle, orderdate, salesprice) t2
              ON t1.bundle = t2.bundle AND t1.max_order_date = t2.orderdate),
     t_sale_price_240_in_latest AS (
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
                        AND hive_dt = DATE_SUB(`current_date`(), 1)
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
                 AND platform = 'eBay'
                 AND hive_dt = DATE_SUB(`current_date`(), 1)
               GROUP BY bundle, orderdate, salesprice) t2
              ON t1.bundle = t2.bundle AND t1.max_order_date = t2.orderdate),
     t_sale_price_300_in_latest AS (
         -- 300天内最新一单的单价
         WITH bundle_max_orderdate_300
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
                        AND orderdate > DATE_SUB(`current_date`(), 300)
                        AND orderdate < `current_date`()
                        AND hive_dt = DATE_SUB(`current_date`(), 1)
                      GROUP BY bundle)
         SELECT
             t2.bundle                                            AS bundle,
             t1.max_order_date,
             `if`(t1.bundle IS NULL, 999999999.99, t2.salesprice) AS latest_order_300_sale_price
         FROM bundle_max_orderdate_300 t1
                  LEFT JOIN
              (SELECT
                   bundle,
                   orderdate,
                   salesprice
               FROM dwm_pricefix_order_sales_order_integration_part
               WHERE bundle != ''
                 AND bundle != '**IS_NULL**'
                 AND platform = 'eBay'
                 AND hive_dt = DATE_SUB(`current_date`(), 1)
               GROUP BY bundle, orderdate, salesprice) t2
              ON t1.bundle = t2.bundle AND t1.max_order_date = t2.orderdate),
     t_sale_price_360_in_latest AS (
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
                        AND hive_dt = DATE_SUB(`current_date`(), 1)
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
                 AND platform = 'eBay'
                 AND hive_dt = DATE_SUB(`current_date`(), 1)
               GROUP BY bundle, orderdate, salesprice) t2
              ON t1.bundle = t2.bundle AND t1.max_order_date = t2.orderdate),
     t_sale_price_360_out_latest AS (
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
                        AND hive_dt = DATE_SUB(`current_date`(), 1)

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
                 AND platform = 'eBay'
                 AND bundle != '**IS_NULL**'
                 AND hive_dt = DATE_SUB(`current_date`(), 1)
               GROUP BY bundle, orderdate, salesprice) t2
              ON t1.bundle = t2.bundle AND t1.max_order_date = t2.orderdate),
     t_order_cnt_30_in AS (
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
           AND hive_dt = DATE_SUB(`current_date`(), 1)
         GROUP BY bundle),
     t_order_cnt_60_in AS (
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
           AND hive_dt = DATE_SUB(`current_date`(), 1)
         GROUP BY bundle),
     t_order_cnt_90_in AS (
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
           AND hive_dt = DATE_SUB(`current_date`(), 1)
         GROUP BY bundle),
     t_not_order_date AS (SELECT
                              bundle,
                              MAX(orderdate) AS max_order_date
                          FROM dws_pricefix_order_order_bundle_detail
                          WHERE bundle != ''
                            AND bundle != '**IS_NULL**'
                            AND orderdate != '3000-01-01'
                            AND hive_dt = DATE_SUB(`current_date`(), 1)
                          GROUP BY bundle)

INSERT
    OVERWRITE
    TABLE
        ads_pricefix_order_bundle_sale_detail
SELECT
    t1.bundle                                                                    AS bundle,
    t1.platform                                                                  AS platform,
    t1.brand                                                                     AS brand,
    t1.parttype                                                                  AS part_type,
    `if`(t1.actualcosttotal > 999999, 0, t1.actualcosttotal)                     AS goods_cost,
    `if`(t2.suppliername IS NULL, 0, t2.supplier_freight)                        AS supplier_freight,
    `if`(t3.suppliername IS NULL, 0, t3.supplier_profit_rate)                    AS supplier_profit_rate,
    `if`(t4.source IS NULL, 999999999.99000, t4.source_90_avg_freight)           AS source_90_avg_freight,
    `if`(t5.bundle IS NULL, 999999999.99000,
         t5.pa_180_avg_freight)                                                  AS pa_180_avg_freight,
    `if`(t6.parttype IS NULL OR t6.source IS NULL, 999999999.99000,
         t6.source_part_type_90_avg_freight)                                     AS source_part_type_90_avg_freight,
    `if`(t7.brand IS NULL, 999999999.99000, t7.brand_90_avg_freight)             AS brand_90_avg_freight,
    weight_freight                                                                 AS weight_freight,
    `if`(t9.bundle IS NULL, 999999999.99000, t9.bundle_90_avg_freight)           AS bundle_90_avg_freight,
    `if`(t10.bundle IS NULL, 999999999.99000, t10.profit_rate)                   AS bundle_profit_rate,
    `if`(t11.bundle IS NULL, 999999999.99000, t11.high_bundle_price)             AS high_frequency_price,
    `if`(t12.bundle IS NULL, 999999999.99000, t12.hot_price)                     AS hot_sale_price,
    `if`(t13.platform IS NULL OR t13.brand IS NULL OR t13.parttype IS NULL, 999999999.99000,
         t13.profit_rate)                                                        AS brand_parttype_6_month_profit_rate,
    `if`(t14.platform IS NULL OR t14.brand IS NULL, 999999999.99000,
         t14.profit_rate)                                                        AS brand_6_month_profit_rate,
    `if`(t15.platform IS NULL OR t15.source IS NULL, 999999999.99000,
         t15.profit_rate)                                                        AS source_6_month_profit_rate,
    `if`(t16.bundle IS NULL, 999999999.99000,
         t16.latest_order_90_sale_price)                                         AS sale_price_90_in_latest,
    `if`(t17.bundle IS NULL, 999999999.99000,
         t17.latest_order_120_sale_price)                                        AS sale_price_120_in_latest,
    `if`(t18.bundle IS NULL, 999999999.99000,
         t18.latest_order_180_sale_price)                                        AS sale_price_180_in_latest,
    `if`(t19.bundle IS NULL, 999999999.99000,
         t19.latest_order_240_sale_price)                                        AS sale_price_240_in_latest,
    `if`(t20.bundle IS NULL, 999999999.99000,
         t20.latest_order_300_sale_price)                                        AS sale_price_300_in_latest,
    `if`(t21.bundle IS NULL, 999999999.99000,
         t21.latest_order_360_sale_price)                                        AS sale_price_360_in_latest,
    `if`(t22.bundle IS NULL, 999999999.99000,
         t22.latest_order_360_out_sale_price)                                    AS sale_price_360_out_latest,
    `if`(t23.bundle IS NULL, 999999999.99000, t23.order_cnt_30_in)               AS order_cnt_30_in,
    `if`(t24.bundle IS NULL, 999999999.99000, t24.order_cnt_60_in)               AS order_cnt_60_in,
    `if`(t25.bundle IS NULL, 999999999.99000, t25.order_cnt_90_in)               AS order_cnt_90_in,
    `if`(t26.bundle IS NULL, -1, DATEDIFF(`current_date`(), t26.max_order_date)) AS no_order_date,
    DATE_SUB(`current_date`(), 1)                                                AS dt
FROM t_bundle_u t1
         LEFT JOIN
     t_supplier_freight t2
     ON t1.suppliername = t2.suppliername AND t1.brand = t2.brand
         LEFT JOIN
     t_supplier_profit_rate t3
     ON t1.suppliername = t3.suppliername AND t1.platform = t3.platform
         LEFT JOIN
     t_source_90_avg_fright t4
     ON t1.source = t4.source
         LEFT JOIN
     t_pa_180_avg_freight t5
     ON t1.bundle = t5.bundle
         LEFT JOIN
     t_source_parttype_90_avg_freight t6
     ON t1.source = t6.source AND t1.parttype = t6.parttype
         LEFT JOIN
     t_brand_90_avg_freight t7
     ON t1.brand = t7.brand
         LEFT JOIN
     t_bundle_90_avg_freight t9
     ON t1.bundle = t9.bundle
         LEFT JOIN
     t_bundle_profit_rate t10
     ON t1.bundle = t10.bundle
         LEFT JOIN
     t_high_price t11
     ON t1.bundle = t11.bundle
         LEFT JOIN
     t_hot_sale_price t12
     ON t1.bundle = t12.bundle
         LEFT JOIN
     t_brand_parttype_6_month_profit_rate t13
     ON t1.brand = t13.brand AND t1.parttype = t13.parttype
         LEFT JOIN
     t_brand_6_month_profit_rate t14
     ON t1.brand = t14.brand
         LEFT JOIN
     t_source_6_month_profit_rate t15
     ON t1.source = t15.source
         LEFT JOIN
     t_sale_price_90_in_latest t16
     ON t1.bundle = t16.bundle
         LEFT JOIN
     t_sale_price_120_in_latest t17
     ON t1.bundle = t17.bundle
         LEFT JOIN
     t_sale_price_180_in_latest t18
     ON t1.bundle = t18.bundle
         LEFT JOIN
     t_sale_price_240_in_latest t19
     ON t1.bundle = t19.bundle
         LEFT JOIN
     t_sale_price_300_in_latest t20
     ON t1.bundle = t20.bundle
         LEFT JOIN
     t_sale_price_360_in_latest t21
     ON t1.bundle = t21.bundle
         LEFT JOIN
     t_sale_price_360_out_latest t22
     ON t1.bundle = t22.bundle
         LEFT JOIN
     t_order_cnt_30_in t23
     ON t1.bundle = t23.bundle
         LEFT JOIN
     t_order_cnt_60_in t24
     ON t1.bundle = t24.bundle
         LEFT JOIN
     t_order_cnt_90_in t25
     ON t1.bundle = t25.bundle
         LEFT JOIN
     t_not_order_date t26
     ON t1.bundle = t26.bundle;


INSERT OVERWRITE TABLE ads_pricefix_order_bundle_sale_detail_tmp
SELECT
    `if`(bundle NOT LIKE '%,%' AND bundle RLIKE '=1$', SPLIT(bundle, '=')[0], bundle) AS bundle,
    platform,
    brand,
    part_type,
    goods_cost,
    supplier_freight,
    supplier_profit_rate,
    source_90_avg_freight,
    pa_180_avg_freight,
    source_parttype_90_avg_freight,
    brand_90_avg_freight,
    weight_freight,
    bundle_90_avg_freight,
    bundle_profit_rate,
    high_frequency_price,
    hot_sale_price,
    brand_parttype_6_month_profit_rate,
    brand_6_month_profit_rate,
    source_6_month_profit_rate,
    sale_price_90_in_latest,
    sale_price_120_in_latest,
    sale_price_180_in_latest,
    sale_price_240_in_latest,
    sale_price_300_in_latest,
    sale_price_360_in_latest,
    sale_price_360_out_latest,
    order_cnt_30_in,
    order_cnt_60_in,
    order_cnt_90_in,
    no_order_date,
    DATE_SUB(`current_date`(), 1)                                                     AS dt
FROM ads_pricefix_order_bundle_sale_detail
WHERE hive_dt = DATE_SUB(`current_date`(), 1);


-- ops店铺名改为系统店铺名
WITH t_name_code AS ((SELECT
                          platform_code,
                          platform_name,
                          ops_shop_name    AS ops_shop_name,
                          goods_shop_name  AS system_shop_name,
                          amazon_shop_name AS platform_shop_name
                      FROM ods_pricefix_shop_shop_contrast
                      WHERE hive_dt = DATE_SUB(`current_date`(), 1)
                        AND platform_name = 'amazon')
                     UNION
                     (SELECT
                          platform_code,
                          platform_name,
                          ops_shop_name   AS ops_shop_name,
                          goods_shop_name AS system_shop_name,
                          ebay_shop_name  AS platform_shop_name

                      FROM ods_pricefix_shop_shop_contrast
                      WHERE hive_dt = DATE_SUB(`current_date`(), 1)
                        AND platform_name = 'ebay')
                     UNION
                     (SELECT
                          platform_code,
                          platform_name,
                          ops_shop_name   AS ops_shop_name,
                          goods_shop_name AS system_shop_name,
                          goods_shop_name AS platform_shop_name
                      FROM ods_pricefix_shop_shop_contrast
                      WHERE hive_dt = DATE_SUB(`current_date`(), 1)
                        AND platform_name = 'walmart'))
INSERT
OVERWRITE
TABLE
ods_pricefix_goods_platform_fee_tmp_sync
SELECT
    t1.system_shop_name                                       AS shop,
    t1.platform_shop_name                                     AS seller,
    t1.platform_code,
    `if`(deal_inter_fee_rate IS NULL, 0, deal_inter_fee_rate) AS deal_inter_fee_rate,
    `if`(adv_fee_rate IS NULL, 0.02, adv_fee_rate)            AS adv_fee_rate,
    `if`(platform_fee IS NULL AND t1.platform_name = 'amazon', 0.15,
         `if`(platform_fee IS NULL AND t1.platform_name = 'ebay', 0.17 + t2.surcharge_rate * 1.5,
              platform_fee))                                  AS platform_fee,
    t1.platform_name                                          AS platform_name
FROM t_name_code t1
         LEFT JOIN
     (SELECT
          shop_name,
          `if`(surcharge_rate IS NULL, 0, surcharge_rate) AS surcharge_rate
      FROM ods_skustatistics_shop_t_platform_shop
      WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t2
     ON t1.system_shop_name = t2.shop_name
         LEFT JOIN
     (SELECT *
      FROM ods_pricefix_goods_platform_fee
      WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t3
     ON t1.ops_shop_name = t3.seller;


INSERT OVERWRITE TABLE ods_pricefix_goods_platform_fee
SELECT *,
       DATE_SUB(`current_date`(), 1) AS dt
FROM ods_pricefix_goods_platform_fee_tmp_sync;


-- 重量运费范围表
WITH t_order_1_sku_mul AS (SELECT
                               clientordercode
                           FROM dws_pricefix_order_order_bundle_detail
                           WHERE shipweight != 999999999.99000
                             AND orderdate > DATE_SUB(`current_date`(), 180)
                             AND suppliername IN ('Parts Authority')
                             AND orderdate < `current_date`()
                             AND hive_dt = DATE_SUB(`current_date`(), 1)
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
                                   FROM dws_pricefix_order_order_bundle_detail
                                   WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t2
                                  ON t1.clientordercode = t2.clientordercode),
     t_min_max_mul AS (SELECT

                           shipweight_up                            AS max,
                           ROUND(AVG(actualtotalfreight) * 1.05, 5) AS avg_actualtotalfreight
                       FROM t_shipweight_up_mul
                       WHERE shipweight_up < 300
                         AND actualtotalfreight < 999999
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
                         AND hive_dt = DATE_SUB(`current_date`(), 1)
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
                               FROM dws_pricefix_order_order_bundle_detail
                               WHERE hive_dt = DATE_SUB(`current_date`(), 1)
                                 AND actualtotalfreight < 999999) t2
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
                                        WHERE avg_actualtotalfreight >= max_order),
     t_weight_freight AS (SELECT
                              min_weight,
                              max_weight,
                              avg_actualtotalfreight        AS weight_freight,
                              `if`(source = 'mul_pn', 1, 0) AS mul_pn
                          FROM t_order_avg_actualtotalfreight_mul
                          UNION
                          SELECT
                              min_weight,
                              max_weight,
                              avg_actualtotalfreight,
                              `if`(source = 'mul_pn', 1, 0) AS mul_pn
                          FROM t_order_avg_actualtotalfreight),

     t_row_desc AS (SELECT
                        min_weight,
                        max_weight,
                        weight_freight,
                        mul_pn,
                        ROW_NUMBER() OVER (PARTITION BY mul_pn ORDER BY min_weight DESC ) AS col_row
                    FROM t_weight_freight),
     t_row AS (SELECT
                   t2.min_weight     AS min_weight,
                   t2.max_weight     AS max_weight,
                   t2.weight_freight AS weight_freight,
                   t1.mul_pn         AS mul_pn,
                   t1.col_row
               FROM (SELECT mul_pn, col_row FROM t_row_desc) t1
                        LEFT JOIN
                    (SELECT
                         min_weight,
                         max_weight,
                         weight_freight,
                         mul_pn
                     FROM t_row_desc
                     WHERE col_row = 1) t2
                    ON t1.mul_pn = t2.mul_pn),

     -- 每行需要加多少
     t_row_add AS (SELECT
                       `ceil`((t1.max_weight - t2.max_weight) / 4) AS max_weight,
                       (t1.weight_freight - t2.weight_freight) / 4 AS weight_freight,
                       t1.mul_pn                                   AS mul_pn
                   FROM (SELECT
                             min_weight,
                             max_weight,
                             weight_freight,
                             mul_pn,
                             col_row
                         FROM t_row_desc
                         WHERE col_row = 1) t1
                            LEFT JOIN
                        (SELECT
                             min_weight,
                             max_weight,
                             weight_freight,
                             mul_pn,
                             col_row
                         FROM t_row_desc
                         WHERE col_row = 5) t2
                        ON t1.mul_pn = t2.mul_pn),
     t_add_result AS (SELECT
                          t1.max_weight + t2.max_weight * t1.col_row         AS max_weight,
                          t1.weight_freight + t2.weight_freight * t1.col_row AS weight_freight,
                          t1.mul_pn

                      FROM t_row t1
                               LEFT JOIN t_row_add t2
                                         ON t1.mul_pn = t2.mul_pn),
     t_add_result_all AS (SELECT
                              max_weight,
                              weight_freight,
                              mul_pn
                          FROM t_add_result
                          UNION ALL
                          SELECT
                              max_weight,
                              weight_freight,
                              mul_pn
                          FROM t_row_desc)
INSERT
OVERWRITE
TABLE
ads_pricefix_other_weight_freight_range
SELECT
    LAG(max_weight, 1, 0) OVER (PARTITION BY mul_pn ORDER BY max_weight) AS min_weight,
    max_weight,
    ROUND(weight_freight, 5)                                             AS weight_freight,
    mul_pn,
    DATE_SUB(`current_date`(), 1)                                        AS dt
FROM t_add_result_all;



INSERT OVERWRITE TABLE ads_pricefix_other_weight_freight_range_tmp
SELECT
    min_weight,
    max_weight,
    weight_freight,
    mul_pn
FROM ads_pricefix_other_weight_freight_range
WHERE hive_dt = DATE_SUB(`current_date`(), 1);


