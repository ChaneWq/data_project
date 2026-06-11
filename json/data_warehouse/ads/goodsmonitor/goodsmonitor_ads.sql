USE %hive_db_name%;

WITH t_goodsmonitor_ads AS (SELECT
                                t1.referencecode                                                AS referencecode,
                                source,
                                brand,
                                `if`(category IS NULL, '', category)                            AS category,
                                suppliername,
                                `if`(t3.bundle IS NULL, 0, t3.bundle_cost)                      AS price,
                                freight,
                                stock,
                                isvalid,
                                trialstatus,
                                billsstatus,
                                trialreason,
                                billserrorreason,
                                createdatetime,
                                trdatetime,
                                0                                                               AS fitment_count,
                                `if`(t2.referencecode IS NULL, 0, t2.publish_platform_count)    AS publish_platform_count,
                                `if`(t2.referencecode IS NULL, 0, t2.publish_shop_count_ebay)   AS publish_shop_count_ebay,
                                `if`(t2.referencecode IS NULL, 0, t2.listing_count_ebay)        AS listing_count_ebay,
                                `if`(t2.referencecode IS NULL, 0, t2.publish_shop_count_amazon) AS publish_shop_count_amazon,
                                `if`(t2.referencecode IS NULL, 0, t2.listing_count_amazon)      AS listing_count_amazon,
                                `if`(t4.referencecode IS NULL, 0, t4.total_sale_price)          AS total_sale_price,
                                `if`(t4.referencecode IS NULL, 0, t4.total_sale_price_ebay)     AS total_sale_price_ebay,
                                `if`(t4.referencecode IS NULL, 0, t4.total_sale_price_amazon)   AS total_sale_price_amazon,
                                `if`(t4.referencecode IS NULL, 0, t4.total_sale_price_walmart)  AS total_sale_price_walmart,
                                `if`(t4.referencecode IS NULL, 0, t4.sale_order_count)          AS sale_order_count,
                                `if`(t3.bundle IS NULL OR t3.gross_profit IS NULL, 0,
                                     t3.gross_profit)                                           AS gross_profit,
                                `if`(t3.bundle IS NULL OR t3.gross_profit_rate IS NULL, 0,
                                     t3.gross_profit_rate)                                      AS gross_profit_rate,
                                `if`(t4.referencecode IS NULL, 0, t4.return_good_count)         AS return_good_count,
                                `if`(t4.referencecode IS NULL, 0, t4.return_good_count_rate)    AS return_good_count_rate,
                                `if`(t4.referencecode IS NULL, 0, t4.refund_price)              AS refund_price,
                                `if`(t4.referencecode IS NULL, 0, t4.refund_count)              AS refund_count,
                                `if`(t4.referencecode IS NULL, 0, t4.refund_rate)               AS refund_rate

                            FROM (SELECT
                                      referencecode,
                                      source,
                                      brand,
                                      category,
                                      suppliername,
                                      price,
                                      freight,
                                      stock,
                                      isvalid,
                                      trialstatus,
                                      billsstatus,
                                      trialreason,
                                      billserrorreason,
                                      createdatetime,
                                      trdatetime
                                  FROM dwd_goodsmonitor_systemproduct_bundle_detail
                                  WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t1
                                     LEFT JOIN
                                 (SELECT
                                      referencecode,
                                      publish_platform_count,
                                      publish_shop_count_ebay,
                                      listing_count_ebay,
                                      publish_shop_count_amazon,
                                      listing_count_amazon
                                  FROM dws_goodsmonitor_listing_listing_bundle_statistics
                                  WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t2
                                 ON t1.referencecode = t2.referencecode
                                     LEFT JOIN
                                 (SELECT
                                      bundle,
                                      gross_profit,
                                      gross_profit_rate,
                                      bundle_cost
                                  FROM dws_goodsmonitor_bundle_gross_profit_statistics
                                  WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t3
                                 ON t1.referencecode = t3.bundle
                                     LEFT JOIN
                                 (SELECT
                                      referencecode,
                                      total_sale_price,
                                      total_sale_price_ebay,
                                      total_sale_price_amazon,
                                      total_sale_price_walmart,
                                      sale_order_count,
                                      return_good_count,
                                      return_good_count_rate,
                                      refund_price,
                                      refund_count,
                                      refund_rate
                                  FROM dws_goodsmonitor_order_bundle_statistics
                                  WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t4
                                 ON t1.referencecode = t4.referencecode)

INSERT
OVERWRITE
TABLE
ads_goodsmonitor_goods_goods_monitor_statistics
SELECT *,
       DATE_SUB(`current_date`(), 1) AS dt
FROM t_goodsmonitor_ads;


-- ads_goodsmonitor_goods_goods_monitor_statistics插入到临时表的操作
-- 已移动至：ads_remake.sql 进行重构
-- ds中：ads_goodsmonitor_goods_goods_monitor_statistics_2_ck已移动至ads_remake子任务
-- INSERT OVERWRITE TABLE ads_goodsmonitor_goods_goods_monitor_statistics_tmp
-- SELECT
--     referencecode,
--     source,
--     brand,
--     category,
--     suppliername,
--     price,
--     freight,
--     stock,
--     isvalid,
--     trialstaus,
--     billsstatus,
--     trialreason,
--     billserrorreason,
--     createdatetime,
--     trdatetime,
--     fitment_count,
--     publish_platform_count,
--     publish_shop_count_ebay,
--     listing_count_ebay,
--     publish_shop_count_amazon,
--     listing_count_amazon,
--     total_sale_price,
--     total_sale_price_ebay,
--     total_sale_price_amazon,
--     total_sale_price_walmart,
--     sale_order_count,
--     gross_profit,
--     gross_profit_rate,
--     return_good_count,
--     return_good_count_rate,
--     refund_price,
--     refund_count,
--     refund_rate
-- FROM ads_goodsmonitor_goods_goods_monitor_statistics
-- WHERE hive_dt = DATE_SUB(`current_date`(), 1);






