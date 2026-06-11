USE %hive_db_name%;

WITH t_bundle_array AS (SELECT
                            bundle,
                            SPLIT(bundle, ',') AS bundle_list
                        FROM dwd_pricefix_systemproduct_systemproduct_integration_part
                        WHERE hive_dt = DATE_SUB(`current_date`(), 1)
                        GROUP BY bundle),
     t_bundle_part AS (SELECT
                           bundle,
                           bundle_part
                       FROM t_bundle_array
                                LATERAL VIEW EXPLODE(bundle_list) exploded_table AS bundle_part),
     t_bundle_part_cnt AS (SELECT
                               bundle,
                               SPLIT(bundle_part, '=')[0] AS part,
                               SPLIT(bundle_part, '=')[1] AS cnt
                           FROM t_bundle_part),
     t_bundle_part_cnt_price AS (SELECT
                                     t1.bundle,
                                     t1.part                                                 AS part,
                                     t1.cnt                                                  AS cnt,
                                     `if`(t2.price = 0 OR t2.part IS NULL, 999999, t2.price) AS price
                                 FROM t_bundle_part_cnt t1
                                          LEFT JOIN
                                      (SELECT
                                           code_on_bundle AS part,
                                           MAX(price)     AS price
                                       FROM ods_pricefix_supply_supply_inventory
                                       WHERE hive_dt = DATE_SUB(`current_date`(), 1)
                                       GROUP BY code_on_bundle) t2
                                      ON t1.part = t2.part),
     t_dwm_systemproduct AS (SELECT
                                 t1.bundle                                  AS bundle,
                                 t1.brand                                   AS brand,
                                 t1.parttype                                AS parttype,
                                 t1.source                                  AS source,
                                 `if`(t3.bundle IS NULL, t2.cost, t3.price) AS bundle_cost,
                                 t1.weight                                  AS weight
                             FROM (SELECT
                                       bundle,
                                       brand,
                                       parttype,
                                       source,
                                       weight
                                   FROM dwd_pricefix_systemproduct_systemproduct_integration_part
                                   WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t1
                                      LEFT JOIN
                                  (SELECT
                                       bundle,
                                       SUM(price * cnt) AS cost
                                   FROM t_bundle_part_cnt_price
                                   GROUP BY bundle) t2
                                  ON t1.bundle = t2.bundle
                                      LEFT JOIN
                                  (SELECT
                                       bundle,
                                       price
                                   FROM ads_data_integration_goods_systemproduct_detail
                                   WHERE hive_dt = DATE_SUB(`current_date`(), 1)
                                   GROUP BY bundle, price) t3
                                  ON t1.bundle = t3.bundle)
INSERT
OVERWRITE
TABLE
dwm_pricefix_systemproduct_systemproduct_integration_part
SELECT
    `if`(bundle IS NULL, '**IS_NULL**', bundle)          AS bundle,
    `if`(brand IS NULL, '**IS_NULL**', brand)            AS brand,
    `if`(parttype IS NULL, '**IS_NULL**', parttype)      AS parttype,
    `if`(source IS NULL, '**IS_NULL**', source)          AS source,
    `if`(bundle_cost IS NULL, 999999999.99, bundle_cost) AS bundle_cost,
    weight                                               AS weight,
    DATE_SUB(`current_date`(), 1)                        AS dt
FROM t_dwm_systemproduct
;


INSERT
    OVERWRITE
    TABLE dwm_pricefix_order_sales_order_integration_part
SELECT
    `if`(salesorderid IS NULL, '999999999', salesorderid)                AS salesorderid,
    `if`(platform IS NULL, '**IS_NULL**', platform)                      AS platform,
    `if`(t1.clientordercode IS NULL, '**IS_NULL**', t1.clientordercode)  AS clientordercode,
    `if`(sellersku IS NULL, '**IS_NULL**', sellersku)                    AS sellersku,
    `if`(bundle IS NULL, '**IS_NULL**', bundle)                          AS bundle,
    `if`(shopname IS NULL, '**IS_NULL**', shopname)                      AS shopname,
    `if`(salestotalprice IS NULL, '999999999.99', salestotalprice)       AS salestotalprice,
    `if`(shipweight IS NULL, '999999999.99', shipweight)                 AS shipweight,
    `if`(suppliername IS NULL, '**IS_NULL**', suppliername)              AS suppliername,
    `if`(actualtotalfreight IS NULL, '999999999.99', actualtotalfreight) AS actualtotalfreight,
    `if`(actualcosttotal IS NULL, '999999999.99', actualcosttotal)       AS actualcosttotal,
    `if`(salesprice IS NULL, '999999999.99', salesprice)                 AS salesprice,
    `if`(salestotalprice != 999999999.99 AND t2.platform_fee IS NOT NULL AND actualtotalfreight != 999999999.99,
         salestotalprice - salestotalprice * t2.platform_fee - actualtotalfreight,
         999999999.99)                                                   AS profit_no_bundle,

    `if`(orderdate IS NULL, '9999-99-99', orderdate)                     AS orderdate,
    DATE_SUB(`current_date`(), 1)                                        AS dt
FROM (SELECT
          salesorderid,
          platform,
          clientordercode,
          sellersku,
          bundle,
          shopname,
          salestotalprice,
          shipweight,
          suppliername,
          actualtotalfreight,
          actualcosttotal,
          orderdate
      FROM dwd_pricefix_order_sales_order_integration_part
      WHERE hive_dt = DATE_SUB(`current_date`(), 1)
      GROUP BY salesorderid,
               platform,
               clientordercode,
               sellersku,
               bundle,
               shopname,
               salestotalprice,
               shipweight,
               suppliername,
               actualtotalfreight,
               actualcosttotal,
               orderdate) t1
         LEFT JOIN
     (SELECT
          shop,
          `if`(shop = seller, '', seller) AS seller,
          platform_fee
      FROM ods_pricefix_goods_platform_fee
      WHERE hive_dt = (SELECT MAX(hive_dt) FROM ods_pricefix_goods_platform_fee)) t2
     ON t1.shopname = t2.shop OR t1.shopname = t2.seller
         LEFT JOIN
     (SELECT
          initialorderid,
          clientordercode
      FROM ods_pricefix_order_initialorder
      WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t3
     ON t1.clientordercode = t3.clientordercode
         LEFT JOIN
     (SELECT
          initialorderid,
          salesprice
      FROM ods_pricefix_order_initialorderdetail
      WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t4
     ON t3.initialorderid = t4.initialorderid;



WITH t_bills_shop_name_fix_order AS (SELECT
                                         t2.shopname                 AS account_name,
                                         t1.final_value_fee_fixed    AS final_value_fee_fixed,
                                         t1.final_value_fee_variable AS final_value_fee_variable,
                                         t1.international_fee        AS international_fee,
                                         t1.item_subtotal            AS item_subtotal
                                     FROM (SELECT
                                               order_number,
                                               final_value_fee_fixed,
                                               final_value_fee_variable,
                                               international_fee,
                                               item_subtotal
                                           FROM ods_pricefix_order_bills_ebay
                                                -- 成交费 + 国际费
                                           WHERE type = 'Order'
                                             AND INT(DATE_FORMAT(`current_date`(), 'dd')) >= 9
                                             AND hive_dt = (SELECT MAX(hive_dt) FROM ods_pricefix_order_bills_ebay)
                                             AND transaction_creation_date >=
                                                 DATE_FORMAT(ADD_MONTHS(CURRENT_DATE, -1), 'yyyy-MM-01')
                                             AND transaction_creation_date <=
                                                 DATE_SUB(FROM_UNIXTIME(UNIX_TIMESTAMP(), 'yyyy-MM-01'), 1)
                                           UNION ALL
                                           SELECT
                                               order_number,
                                               final_value_fee_fixed,
                                               final_value_fee_variable,
                                               international_fee,
                                               item_subtotal
                                           FROM ods_pricefix_order_bills_ebay
                                                -- 成交费 + 国际费
                                           WHERE type = 'Order'
                                             AND INT(DATE_FORMAT(`current_date`(), 'dd')) < 9
                                             AND hive_dt = (SELECT MAX(hive_dt) FROM ods_pricefix_order_bills_ebay)
                                             AND transaction_creation_date >=
                                                 DATE_FORMAT(ADD_MONTHS(CURRENT_DATE, -2), 'yyyy-MM-01')
                                             AND transaction_creation_date <=
                                                 DATE_SUB(DATE_FORMAT(ADD_MONTHS(CURRENT_DATE, -1), 'yyyy-MM-01'),
                                                          1)) t1
                                              LEFT JOIN
                                          (SELECT
                                               clientordercode,
                                               shopname
                                           FROM ods_pricefix_order_salesorder
                                           WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t2
                                          ON t1.order_number = t2.clientordercode),

     t_bills_shop_name_fix_other AS (SELECT
                                         t2.shopname                 AS account_name,
                                         t1.gross_transaction_amount AS gross_transaction_amount
                                     FROM (SELECT
                                               order_number,
                                               final_value_fee_fixed,
                                               final_value_fee_variable,
                                               international_fee,
                                               item_subtotal,
                                               gross_transaction_amount
                                           FROM ods_pricefix_order_bills_ebay
                                           WHERE type = 'Other fee'
                                             AND INT(DATE_FORMAT(`current_date`(), 'dd')) >= 9
                                             AND hive_dt = (SELECT MAX(hive_dt) FROM ods_pricefix_order_bills_ebay)
                                             AND transaction_creation_date >=
                                                 DATE_FORMAT(ADD_MONTHS(CURRENT_DATE, -1), 'yyyy-MM-01')
                                             AND transaction_creation_date <=
                                                 DATE_SUB(FROM_UNIXTIME(UNIX_TIMESTAMP(), 'yyyy-MM-01'), 1)
--                                              AND description = 'Ad Fee Standard '
                                             -- 2024年7月账单描述已修改：
                                             AND description = 'Promoted Listings - General fee '
                                           UNION ALL
                                           SELECT
                                               order_number,
                                               final_value_fee_fixed,
                                               final_value_fee_variable,
                                               international_fee,
                                               item_subtotal,
                                               gross_transaction_amount
                                           FROM ods_pricefix_order_bills_ebay
                                           WHERE type = 'Other fee'
                                             AND INT(DATE_FORMAT(`current_date`(), 'dd')) < 9
                                             AND hive_dt = (SELECT MAX(hive_dt) FROM ods_pricefix_order_bills_ebay)
                                             AND transaction_creation_date >=
                                                 DATE_FORMAT(ADD_MONTHS(CURRENT_DATE, -2), 'yyyy-MM-01')
                                             AND transaction_creation_date <=
                                                 DATE_SUB(DATE_FORMAT(ADD_MONTHS(CURRENT_DATE, -1), 'yyyy-MM-01'), 1)
--                                              AND description = 'Ad Fee Standard '
                                             -- 2024年7月账单描述已修改：
                                             AND description = 'Promoted Listings - General fee ') t1
                                              LEFT JOIN
                                          (SELECT
                                               clientordercode,
                                               shopname
                                           FROM ods_pricefix_order_salesorder
                                           WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t2
                                          ON t1.order_number = t2.clientordercode),


     t_order AS (SELECT
                     account_name,
                     'eBay',
                     SUM(final_value_fee_fixed)    AS final_value_fee_fixed,
                     SUM(final_value_fee_variable) AS final_value_fee_variable,
                     SUM(international_fee)        AS international_fee,
                     SUM(item_subtotal)            AS item_subtotal
                 FROM t_bills_shop_name_fix_order
                 GROUP BY account_name),
     t_other AS (SELECT
                     account_name,
                     'eBay'                        AS platform,
                     SUM(gross_transaction_amount) AS gross_transaction_amount
                 FROM t_bills_shop_name_fix_other

                 GROUP BY account_name),
     t_amazon_adv AS (SELECT
                          account_name,
                          SUM(total_price_usd) AS total_price_usd
                      FROM ods_pricefix_order_bills_amazon
                      WHERE goods_desc = '广告费用'
                        AND hive_dt = (SELECT MAX(hive_dt) FROM ods_pricefix_order_bills_ebay)
                        AND transaction_creation_date >= DATE_FORMAT(ADD_MONTHS(CURRENT_DATE, -1), 'yyyy-MM-01')
                        AND transaction_creation_date <=
                            DATE_SUB(FROM_UNIXTIME(UNIX_TIMESTAMP(), 'yyyy-MM-01'), 1)
                      GROUP BY account_name),
     t_amazon_sale AS (SELECT
                           account_name,
                           SUM(goods_price_total) AS goods_price_total
                       FROM ods_pricefix_order_bills_amazon
                       WHERE type = '订单付款'
                         AND hive_dt = (SELECT MAX(hive_dt) FROM ods_pricefix_order_bills_ebay)
                         AND transaction_creation_date >= DATE_FORMAT(ADD_MONTHS(CURRENT_DATE, -1), 'yyyy-MM-01')
                         AND transaction_creation_date <=
                             DATE_SUB(FROM_UNIXTIME(UNIX_TIMESTAMP(), 'yyyy-MM-01'), 1)
                       GROUP BY account_name),
     t_amazon AS (SELECT
                      t4.shop_name                                              AS shop_name,
                      t4.account_name                                           AS account_name,
                      `if`(t2.account_name IS NULL OR t3.account_name IS NULL, 0,
                           ((-1 * total_price_usd) / goods_price_total) + 0.15) AS platform_fee
                  FROM (SELECT
                            account_name
                        FROM ods_pricefix_order_bills_amazon
                        WHERE hive_dt = (SELECT MAX(hive_dt) FROM ods_pricefix_order_bills_ebay)
                          AND transaction_creation_date >= DATE_FORMAT(ADD_MONTHS(CURRENT_DATE, -1), 'yyyy-MM-01')
                          AND transaction_creation_date <=
                              DATE_SUB(FROM_UNIXTIME(UNIX_TIMESTAMP(), 'yyyy-MM-01'), 1)
                        GROUP BY account_name) t1
                           LEFT JOIN t_amazon_adv t2
                                     ON t1.account_name = t2.account_name
                           LEFT JOIN t_amazon_sale t3
                                     ON t1.account_name = t3.account_name
                           LEFT JOIN (SELECT
                                          goods_shop_name  AS shop_name,
                                          amazon_shop_name AS account_name
                                      FROM ods_pricefix_shop_shop_contrast
                                      WHERE hive_dt = DATE_SUB(`current_date`(), 1)
                                        AND platform_name = 'amazon'
                                        AND amazon_shop_name != '') t4
                                     ON INSTR(t4.shop_name, t1.account_name) != 0),
     t_all AS ((SELECT
                    t1.account_name                                              AS shop,
                    t1.account_name                                              AS seller,
                    (-1 * final_value_fee_variable + -1 * final_value_fee_fixed + -1 * international_fee) /
                    item_subtotal                                                AS deal_inter_fee_rate,
                    `if`(t2.account_name IS NULL, 0.02,
                         (-1 * gross_transaction_amount / item_subtotal) + 0.02)    adv_fee_rate,
                    `if`(t2.account_name IS NULL,
                         -1 * ((final_value_fee_fixed + final_value_fee_variable + international_fee) / item_subtotal) +
                         0.02,
                         -1 * ((final_value_fee_fixed + final_value_fee_variable + international_fee) / item_subtotal +
                               gross_transaction_amount / item_subtotal) + 0.02) AS platform_fee,
                    'eBay'                                                       AS platform_name

                FROM t_order t1
                         LEFT JOIN
                     t_other t2
                     ON t1.account_name = t2.account_name)
               UNION ALL
               -- Amazon的平台费率全部默认 0.15
               (SELECT
                    shop_name    AS shop,
                    account_name AS seller,
                    0            AS deal_inter_fee_rate,
                    0            AS adv_fee_rate,
--                     `if`(platform_fee = 0, 0.15, platform_fee) AS platform_fee,
                    0.15         AS platform_fee,
                    'Amazon'     AS platform_name
                FROM t_amazon)
               UNION ALL
               (SELECT
                    'Walmart Bargain Zoom' AS shop,
                    'Walmart Bargain Zoom' AS seller,
                    0.15                   AS deal_inter_fee_rate,
                    0                      AS adv_fee_rate,
                    0.15                   AS platform_fee,
                    'Walmart'              AS platform_name))

INSERT
OVERWRITE
TABLE
ods_pricefix_goods_platform_fee
SELECT
    shop,
    seller,
    '0',
    deal_inter_fee_rate,
    adv_fee_rate,
    ROUND(t1.platform_fee + t3.surcharge_rate * 1.5, 5),
    platform_name,
    DATE_SUB(`current_date`(), 1) AS dt
FROM t_all t1
         LEFT JOIN
     (SELECT
          goods_shop_name,
          ops_shop_name
      FROM ods_pricefix_shop_shop_contrast
      WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t2
     ON t1.shop = t2.ops_shop_name
         LEFT JOIN
     (SELECT
          shop_name,
          shop_name_alias,
          `if`(surcharge_rate IS NULL, 0, surcharge_rate) AS surcharge_rate
      FROM ods_skustatistics_shop_t_platform_shop
      WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t3
     ON t2.goods_shop_name = t3.shop_name
;
