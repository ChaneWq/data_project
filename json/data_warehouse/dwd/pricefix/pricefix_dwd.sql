USE %hive_db_name%;

-- dwd_pricefix_order_sales_order_integration_part(已验证)
WITH t_onlinecodecontrast AS (SELECT
                                  productsku,
                                  CONCAT(relationno, '=', qty) AS part
                              FROM (SELECT
                                        productsku,
                                        onlinecodecontrastid
                                    FROM ods_pricefix_order_onlinecodecontrast
                                    WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t1
                                       LEFT JOIN
                                   (SELECT
                                        onlinecodecontrastid,
                                        relationno,
                                        qty
                                    FROM ods_pricefix_order_onlinecodecontrastdetail
                                    WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t2
                                   ON t1.onlinecodecontrastid = t2.onlinecodecontrastid),
     t_online_code_sku_bundle AS (SELECT
                                      productsku,
                                      CONCAT_WS(',', COLLECT_SET(part)) AS bundle
                                  FROM t_onlinecodecontrast
                                  GROUP BY productsku),
     t_sales_order AS (SELECT
                           t1.salesorderid                                                        AS salesorderid,
                           t1.clientordercode                                                     AS clientordercode,
                           t1.shopname                                                            AS shopname,
                           t1.salestotalprice                                                     AS salestotalprice,
                           -- 账单的订单时间： PDT（Pacific Daylight Time，太平洋夏令时）
--                         ops的订单日期：北京时间
--                         t1.orderdate       AS orderdate,
                           t2.sellersku                                                           AS sellersku,
                           `if`(t4.sale_date IS NULL, t5.transaction_creation_date, t4.sale_date) AS orderdate
                       FROM (SELECT
                                 salesorderid,
                                 clientordercode,
                                 shopname,
                                 salestotalprice,
                                 orderdate
                             FROM ods_pricefix_order_salesorder
                             WHERE ordertype = 0
                               AND ShopName != 'ebay佰途-Strugglemax'
                               AND salestotalprice != 0
                               AND hive_dt = DATE_SUB(`current_date`(), 1)) t1
                                LEFT JOIN
                            (SELECT
                                 salesorderid,
                                 sellersku
                             FROM ods_pricefix_order_salesorderdetail
                             WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t2
                            ON t1.salesorderid = t2.salesorderid
                                LEFT JOIN
                            (SELECT
                                 TO_DATE(transaction_creation_date) AS transaction_creation_date,
                                 order_number                       AS clientordercode
                             FROM ods_pricefix_order_bills_ebay
                             WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t3
                            ON t1.clientordercode = t3.clientordercode
                                LEFT JOIN
                            (SELECT
                                 client_ordercode,
                                 TO_DATE(sale_date) AS sale_date
                             FROM ods_pricefix_order_order_bill_detail
                             WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t4
                            ON t1.clientordercode = t4.client_ordercode
                                LEFT JOIN
                            (SELECT
                                 order_number,
                                 TO_DATE(transaction_creation_date) AS transaction_creation_date
                             FROM ods_pricefix_order_bills_amazon
                             WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t5
                            ON t1.clientordercode = t5.order_number),
     t_invoice AS (SELECT
                       t1.clientordercode    AS clientordercode,
                       t1.suppliername       AS suppliername,
                       t1.actualtotalfreight AS actualtotalfreight,
                       t1.actualcosttotal    AS actualcosttotal,
                       t1.shiptotalweight    AS shiptotalweight,
                       t2.clientsku          AS sku
                   FROM (SELECT
                             salesinvoiceid,
                             suppliername,
                             actualtotalfreight,
                             clientordercode,
                             shiptotalweight,
                             actualcosttotal
                         FROM ods_pricefix_order_salesinvoice
                         WHERE ordertype = 0
                           AND shippingstatus = 1
                           AND actualcosttotal != 0
                           AND hive_dt = DATE_SUB(`current_date`(), 1)) t1
                            LEFT JOIN
                        (SELECT
                             salesinvoiceid,
                             shipweight,
                             clientsku
                         FROM ods_pricefix_order_salesinvoicedetail
                         WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t2
                        ON t1.salesinvoiceid = t2.salesinvoiceid),
     t_invoice_result AS (SELECT
                              t1.clientordercode    AS clientordercode,
                              t2.actualcosttotal    AS actualcosttotal,
                              t2.actualtotalfreight AS actualtotalfreight,
                              t2.suppliername       AS suppliername,
                              t2.shiptotalweight    AS shiptotalweight

                          FROM (SELECT
                                    clientordercode
                                FROM t_invoice
                                GROUP BY clientordercode
                                HAVING COUNT(DISTINCT sku) = 1) t1
                                   LEFT JOIN (SELECT * FROM t_invoice) t2
                                             ON t1.clientordercode = t2.clientordercode),
     t_dwd_order_sales AS (SELECT
                               t1.salesorderid           AS salesorderid,
                               t1.clientordercode        AS clientordercode,
                               t1.sellersku              AS sellersku,
                               CONCAT_WS(',',
                                         SORT_ARRAY(
                                                 SPLIT(
                                                         IF(t2.bundle NOT LIKE '%=%' AND
                                                            t2.bundle != '',
                                                            CONCAT(t2.bundle, '=1'),
                                                            t2.bundle), ','
                                                     ))) AS bundle,
                               t1.shopname               AS shopname,
                               t1.salestotalprice        AS salestotalprice,
                               t3.shiptotalweight        AS shiptotalweight,
                               t3.suppliername           AS suppliername,
                               t3.actualtotalfreight     AS actualtotalfreight,
                               t3.actualcosttotal        AS actualcosttotal,
                               t1.orderdate              AS orderdate

                           FROM (SELECT * FROM t_sales_order WHERE sellersku != '') t1
                                    LEFT JOIN t_online_code_sku_bundle t2
                                              ON t1.sellersku = t2.productsku
                                    LEFT JOIN t_invoice_result t3
                                              ON t1.clientordercode = t3.clientordercode
                           WHERE t3.clientordercode IS NOT NULL)
INSERT
OVERWRITE
TABLE
dwd_pricefix_order_sales_order_integration_part
SELECT
    `if`(salesorderid IS NULL, 999999999, salesorderid)                AS salesorderid,
    `if`(LOWER(SUBSTR(shopname, 0, 4)) = 'ebay', 'eBay',
         `if`(LOWER(SUBSTR(shopname, 0, 7)) = 'walmart', 'Walmart',
              `if`(LOWER(SUBSTR(shopname, 0, 6)) = 'amazon', 'Amazon', '**IS_NULL**'))
        )                                                              AS platform,
    `if`(clientordercode IS NULL, '**IS_NULL**', clientordercode)      AS clientordercode,
    `if`(sellersku IS NULL, '**IS_NULL**', sellersku)                  AS sellersku,
    `if`(bundle IS NULL, '**IS_NULL**', bundle)                        AS bundle,
    `if`(shopname IS NULL, '**IS_NULL**', shopname)                    AS shopname,
    `if`(salestotalprice IS NULL, 999999999.99, salestotalprice)       AS salestotalprice,
    `if`(actualcosttotal IS NULL, 999999999.99, actualcosttotal)       AS actualcosttotal,
    `if`(shiptotalweight IS NULL, 999999999.99, shiptotalweight)       AS shiptotalweight,
    `if`(suppliername IS NULL, '**IS_NULL**', suppliername)            AS suppliername,
    `if`(actualtotalfreight IS NULL, 999999999.99, actualtotalfreight) AS actualtotalfreight,
    `if`(orderdate IS NULL, TO_DATE('3000-01-01'), TO_DATE(orderdate)) AS orderdate,
    DATE_SUB(`current_date`(), 1)                                      AS dt
FROM t_dwd_order_sales;


-- dwd_pricefix_systemproduct_systemproduct_integration_part(已验证)
WITH t_systemproduct AS (SELECT
                             CONCAT_WS(',',
                                       SORT_ARRAY(
                                               SPLIT(
                                                       IF(t1.referencecode NOT LIKE '%=%' AND
                                                          t1.referencecode != '',
                                                          CONCAT(t1.referencecode, '=1'),
                                                          t1.referencecode), ','
                                                   ))) AS bundle,
                             t2.brandname              AS brand,
                             t3.categorythirdname      AS parttype,
                             t1.source                 AS source,
                             t1.weight                 AS weight
                         FROM (SELECT
                                   referencecode,
                                   brandid,
                                   source,
                                   systemcategorythirdid,
                                   weight
                               FROM ods_pricefix_systemproduct_systemproduct
                               WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t1
                                  LEFT JOIN
                              (SELECT
                                   brandid,
                                   brandname
                               FROM ods_pricefix_systemproduct_brand
                               WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t2
                              ON t1.brandid = t2.brandid
                                  LEFT JOIN (SELECT
                                                 categorythirdid,
                                                 categorythirdname
                                             FROM ods_pricefix_systemproduct_categorythird
                                             WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t3
                                            ON t1.systemcategorythirdid = t3.categorythirdid),
     t_multibrandsystemproduct AS (SELECT
                                       CONCAT_WS(',',
                                                 SORT_ARRAY(
                                                         SPLIT(
                                                                 IF(t1.referencecode NOT LIKE '%=%' AND
                                                                    t1.referencecode != '',
                                                                    CONCAT(t1.referencecode, '=1'),
                                                                    t1.referencecode), ','
                                                             ))) AS bundle,
                                       t4.brandname              AS brand,
                                       t5.categorythirdname      AS parttype,
                                       3                         AS source,
                                       t1.weight                 AS weight

                                   FROM (SELECT
                                             referencecode,
                                             multibrandsystemproductid,
                                             weight
                                         FROM ods_pricefix_systemproduct_multibrandsystemproduct
                                         WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t1
                                            LEFT JOIN
                                        (SELECT
                                             multibrandsystemproductid,
                                             brandid,
                                             categoryproductid
                                         FROM ods_pricefix_systemproduct_multibrandsystemproductdetail
                                         WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t2
                                        ON t1.multibrandsystemproductid = t2.multibrandsystemproductid
                                            LEFT JOIN
                                        (SELECT
                                             categoryproductid,
                                             categorythirdid
                                         FROM ods_pricefix_systemproduct_categoryproduct
                                         WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t3
                                        ON t2.categoryproductid = t3.categoryproductid
                                            LEFT JOIN
                                        (SELECT
                                             brandid,
                                             brandname
                                         FROM ods_pricefix_systemproduct_brand
                                         WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t4
                                        ON t4.brandid = t2.brandid
                                            LEFT JOIN
                                        (SELECT
                                             categorythirdid,
                                             categorythirdname
                                         FROM ods_pricefix_systemproduct_categorythird
                                         WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t5
                                        ON t5.categorythirdid = t3.categorythirdid),
     t_multi_brand AS (SELECT
                           bundle,
                           weight,
                           CONCAT_WS('|', SORT_ARRAY(COLLECT_SET(brand))) AS brand
                       FROM t_multibrandsystemproduct
                       GROUP BY bundle, weight),
     t_multi_parttype AS (SELECT
                              bundle,
                              CONCAT_WS('|', SORT_ARRAY(COLLECT_SET(parttype))) AS parttype
                          FROM t_multibrandsystemproduct
                          GROUP BY bundle),
     t_multi_source AS (SELECT
                            bundle,
                            source
                        FROM t_multibrandsystemproduct),
     t_multi_all AS (SELECT
                         t1.bundle   AS bundle,
                         t1.brand    AS brand,
                         t2.parttype AS parttype,
                         t3.source   AS source,
                         t1.weight   AS weight
                     FROM t_multi_brand t1
                              LEFT JOIN t_multi_parttype t2
                                        ON t1.bundle = t2.bundle
                              LEFT JOIN t_multi_source t3
                                        ON t1.bundle = t3.bundle),

     -- -----------------------------------临时增加的补充bundle代码1-start -----------------------------------

     t_bundle_add AS (SELECT
                          t1.bundle    AS bundle,
                          t1.brand     AS brand,
                          t1.part_type AS part_type,
                          t1.source    AS source,
                          t2.weight    AS weight
--                       来源|0:Bundle;1:ACES;2:多PartNo|3:多Brand多PartNo
                      FROM (SELECT
                                bundle,
                                brand,
                                part_type,

                                CASE
                                    WHEN source = 'Bundle' THEN 0
                                    WHEN source = 'ACES' THEN 1
                                    WHEN source = '多PN' THEN 2
                                    WHEN source = '跨品牌多PN' THEN 3
                                    END AS source
                            FROM tmp_pricefix_bundle_add
                            WHERE sku != 'SKU'
                            GROUP BY bundle, brand, part_type, source) t1
                               LEFT JOIN
                           (SELECT
                                bundle,
                                weight
                            FROM ads_data_integration_goods_systemproduct_detail
                            WHERE hive_dt = DATE_SUB(`current_date`(), 2)) t2
                           ON t1.bundle = t2.bundle),


     -- -----------------------------------临时增加的补充bundle代码1-end -----------------------------------
     t_dwd_systemproduct AS (SELECT
                                 bundle,
                                 brand,
                                 parttype,
                                 source,
                                 CAST(weight AS DECIMAL(19, 5)) AS weight
                             FROM t_systemproduct
                             UNION
                             SELECT
                                 bundle,
                                 brand,
                                 parttype,
                                 source,
                                 weight
                             FROM t_multi_all
                             UNION
                             -- -----------------------------------临时增加的补充bundle代码2-start -----------------------------------
                             SELECT
                                 bundle,
                                 brand,
                                 part_type,
                                 source,
                                 weight
                             FROM t_bundle_add
         -- -----------------------------------临时增加的补充bundle代码2-end -----------------------------------
     ),

     t_dwd_result AS (SELECT
                          bundle,
                          CONCAT_WS('|', SORT_ARRAY(COLLECT_SET(brand)))                     AS brand,
                          SPLIT(CONCAT_WS('|', SORT_ARRAY(COLLECT_SET(parttype))), '\\|')[0] AS parttype,
                          source,
                          weight
                      FROM t_dwd_systemproduct
                      GROUP BY bundle, source, weight)


INSERT
OVERWRITE
TABLE
dwd_pricefix_systemproduct_systemproduct_integration_part
SELECT
    `if`(bundle IS NULL, '**IS_NULL**', bundle)                                AS bundle,
    `if`(brand IS NULL, '**IS_NULL**', brand)                                  AS brand,
    `if`(parttype IS NULL, '**IS_NULL**', parttype)                            AS parttype,
    `if`(source IS NULL, '**IS_NULL**', source)                                AS source,
    `if`(weight IS NULL OR weight <= 0 OR weight >= 999, 999999999.99, weight) AS weight,
    DATE_SUB(`current_date`(), 1)                                              AS dt
FROM t_dwd_result
GROUP BY bundle, brand, parttype, source, weight
;



