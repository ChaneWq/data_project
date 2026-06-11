USE %hive_db_name%;


WITH t_dws_order_bundle_detail AS (SELECT
                                       t1.clientordercode    AS clientordercode,
                                       t1.platform           AS platform,
                                       t1.sellersku          AS sellersku,
                                       t1.shopname           AS shop_name,
                                       t2.bundle             AS bundle,
                                       t2.brand              AS brand,
                                       t2.parttype           AS parttype,
                                       t2.source             AS source,
                                       t2.weight             AS shipweight,
                                       t1.suppliername       AS suppliername,
                                       t1.actualtotalfreight AS actualtotalfreight,
                                       t2.bundle_cost        AS actualcosttotal,
                                       `if`(t1.profit_no_bundle != 999999999.99 AND t1.actualcosttotal != 999999999.99,
                                            t1.profit_no_bundle - t1.actualcosttotal,
                                            999999999.99)    AS profit,
                                       t1.salestotalprice    AS salestotalprice,
                                       t1.orderdate          AS orderdate

                                   FROM (SELECT *
                                         FROM dwm_pricefix_order_sales_order_integration_part
                                         WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t1
                                            RIGHT JOIN
                                        (SELECT *
                                         FROM dwm_pricefix_systemproduct_systemproduct_integration_part
                                         WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t2
                                        ON t1.bundle = t2.bundle),
     t_order_profit AS (SELECT
                            t1.clientordercode    AS clientordercode,
                            t1.platform           AS platform,
                            t1.sellersku          AS sellersku,
                            t1.shop_name          AS shop_name,
                            t1.bundle             AS bundle,
                            t1.brand              AS brand,
                            t1.parttype           AS parttype,
                            t1.source             AS source,
                            t1.shipweight         AS shipweight,
                            t1.suppliername       AS suppliername,
                            t1.actualtotalfreight AS actualtotalfreight,
                            t1.actualcosttotal    AS actualcosttotal,
                            `if`(t2.client_ordercode IS NOT NULL,
                                 t1.salestotalprice + t2.good_cost + t2.freight_cost + t2.platform_cost,
                                 t1.profit)       AS profit,
                            t1.salestotalprice    AS salestotalprice,
                            t1.orderdate          AS orderdate
                        FROM t_dws_order_bundle_detail t1
                                 LEFT JOIN (SELECT
                                                client_ordercode,
                                                good_cost,
                                                freight_cost,
                                                sell_fee + inter_fee + pls_adv_fee + punish_fee AS platform_cost
                                            FROM ods_pricefix_order_order_bill_detail
                                            WHERE hive_dt =
                                                  (SELECT MAX(hive_dt) FROM ods_pricefix_order_order_bill_detail)) t2
                                           ON t1.clientordercode = t2.client_ordercode),
     t_dws_tmp AS (SELECT
                       clientordercode,
                       platform,
                       sellersku,
                       shop_name,
                       t1.bundle                                                 AS bundle,
                       brand,
                       split(parttype,'\\|')[0] as parttype,
                       source,
                       shipweight,
                       `if`(t2.bundle IS NULL, t3.suppliername, t2.suppliername) AS suppliername,
                       actualtotalfreight,
                       `if`(actualcosttotal != 999999999.99, actualcosttotal,
                            `if`(t2.bundle IS NULL, t3.price, t2.price))         AS actualcosttotal,
                       profit,
                       salestotalprice,
                       orderdate
                   FROM (SELECT
                             `if`(clientordercode IS NULL, '**IS_NULL**', clientordercode)        AS clientordercode,
                             `if`(platform IS NULL, '**IS_NULL**', platform)                      AS platform,
                             `if`(sellersku IS NULL, '**IS_NULL**', sellersku)                    AS sellersku,
                             `if`(shop_name IS NULL, '**IS_NULL**', shop_name)                    AS shop_name,
                             `if`(bundle IS NULL, '**IS_NULL**', bundle)                          AS bundle,
                             `if`(brand IS NULL, '**IS_NULL**', brand)                            AS brand,
                             `if`(parttype IS NULL, '**IS_NULL**', parttype)                      AS parttype,
                             `if`(source IS NULL, '**IS_NULL**', source)                          AS source,
                             `if`(shipweight IS NULL, '999999999.99', shipweight)                 AS shipweight,
                             `if`(suppliername IS NULL, '**IS_NULL**', suppliername)              AS suppliername,
                             `if`(actualtotalfreight IS NULL, '999999999.99', actualtotalfreight) AS actualtotalfreight,
                             `if`(actualcosttotal IS NULL, '999999999.99', actualcosttotal)       AS actualcosttotal,
                             `if`(profit IS NULL, '999999999.99', profit)                         AS profit,
                             `if`(salestotalprice IS NULL, '999999999.99', salestotalprice)       AS salestotalprice,
                             `if`(orderdate IS NULL, '3000-01-01', orderdate)                     AS orderdate
                         FROM t_order_profit) t1
                            LEFT JOIN
                        (SELECT
                             CONCAT_WS(',',
                                       SORT_ARRAY(
                                               SPLIT(
                                                       IF(referencecode NOT LIKE '%=%' AND
                                                          referencecode != '',
                                                          CONCAT(referencecode, '=1'),
                                                          referencecode), ','
                                                   )))            AS bundle,
                             suppliername,
                             `if`(stock = 0, 999999999.99, price) AS price
                         FROM ods_pricefix_systemproduct_systemproduct
                         WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t2
                        ON t1.bundle = t2.bundle
                            LEFT JOIN
                        (SELECT
                             suppliername,
                             CONCAT_WS(',',
                                       SORT_ARRAY(
                                               SPLIT(
                                                       IF(referencecode NOT LIKE '%=%' AND
                                                          referencecode != '',
                                                          CONCAT(referencecode, '=1'),
                                                          referencecode), ','
                                                   )))            AS bundle,
                             `if`(stock = 0, 999999999.99, price) AS price
                         FROM ods_pricefix_systemproduct_multibrandsystemproduct
                         WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t3
                        ON t1.bundle = t3.bundle)

INSERT
OVERWRITE
TABLE
dws_pricefix_order_order_bundle_detail
SELECT
    clientordercode,
    platform,
    sellersku,
    shop_name,
    bundle,
    brand,
    parttype,
    source,
    shipweight,
    suppliername,
    actualtotalfreight,
    actualcosttotal,
    profit,
    salestotalprice,
    orderdate,
    DATE_SUB(`current_date`(), 1)
FROM t_dws_tmp
GROUP BY clientordercode, platform, sellersku, shop_name, bundle, brand,
         parttype, source, shipweight, suppliername,
         actualtotalfreight, actualcosttotal, profit, salestotalprice, orderdate
;





