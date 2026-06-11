USE %hive_db_name%;

-- dwd_goodsmonitor_systemproduct_bundle_detail

-- 单品牌系统商品三级分类id不为0
WITH t_systemproduct AS (SELECT CAST(t1.systemproductid AS STRING)           AS systemproductid,
                                ''                                           AS multibrandsystemproductid,
                                CONCAT_WS(',',
                                          SORT_ARRAY(
                                                  SPLIT(
                                                          IF(t1.referencecode NOT LIKE '%=%' AND
                                                             t1.referencecode != '',
                                                             CONCAT(t1.referencecode, '=1'),
                                                             t1.referencecode), ','
                                                  )))                        AS bundle,
                                t1.source                                    AS source,
                                `if`(t2.brandname IS NULL, '', t2.brandname) AS brand,
                                CONCAT(t4.categoryfirstname,
                                       ' > ',
                                       t5.categorysecondname,
                                       ' > ',
                                       t3.categorythirdname)                 AS category,
                                t4.categoryfirstname                         AS categoryfirstname,
                                t5.categorysecondname                        AS categorysecondname,
                                t3.categorythirdname                         AS categorythirdname,
                                suppliername,
                                price,
                                freight,
                                stock,
                                isvalid,
                                trialstaus,
                                billsstatus,
                                trialreason,
                                billserrorreason,
                                createdatetime,
                                trdatetime
                         FROM (SELECT systemproductid,
                                      referencecode,
                                      brandid,
                                      source,
                                      systemcategoryfirstid,
                                      systemcategorysecondid,
                                      systemcategorythirdid,
                                      suppliername,
                                      price,
                                      freight,
                                      stock,
                                      isvalid,
                                      trialstaus,
                                      billsstatus,
                                      trialreason,
                                      billserrorreason,
                                      createdatetime,
                                      trdatetime
                               FROM ods_pricefix_systemproduct_systemproduct
                               WHERE hive_dt = DATE_SUB(`current_date`(), 1)
                                 AND systemcategorythirdid != 0) t1
                                  LEFT JOIN
                              (SELECT brandid,
                                      brandname
                               FROM ods_pricefix_systemproduct_brand
                               WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t2
                              ON t1.brandid = t2.brandid
                                  LEFT JOIN
                              (SELECT categorythirdid,
                                      categorythirdname
                               FROM ods_pricefix_systemproduct_categorythird
                               WHERE hive_dt =
                                     DATE_SUB(`current_date`(), 1)) t3
                              ON t1.systemcategorythirdid = t3.categorythirdid
                                  LEFT JOIN
                              (SELECT categoryfirstid,
                                      categoryfirstname
                               FROM ods_goodsmonitor_systemproduct_categoryfirst
                               WHERE hive_dt =
                                     DATE_SUB(`current_date`(), 1)) t4
                              ON t1.systemcategoryfirstid = t4.categoryfirstid
                                  LEFT JOIN
                              (SELECT categorysecondid,
                                      categorysecondname
                               FROM ods_goodsmonitor_systemproduct_categorysecond
                               WHERE hive_dt =
                                     DATE_SUB(`current_date`(), 1)) t5
                              ON t1.systemcategorysecondid = t5.categorysecondid),
     -- 单品牌商品系统三级分类id为0
     t_systemproduct_category_third_0 AS (SELECT CAST(t1.systemproductid AS STRING)           AS systemproductid,
                                                 ''                                           AS multibrandsystemproductid,
                                                 CONCAT_WS(',',
                                                           SORT_ARRAY(
                                                                   SPLIT(
                                                                           IF(t1.referencecode NOT LIKE '%=%' AND
                                                                              t1.referencecode != '',
                                                                              CONCAT(t1.referencecode, '=1'),
                                                                              t1.referencecode), ','
                                                                   )))                        AS bundle,
                                                 t1.source                                    AS source,
                                                 `if`(t2.brandname IS NULL, '', t2.brandname) AS brand,
                                                 CONCAT(t4.categoryfirstname,
                                                        ' > ',
                                                        t5.categorysecondname,
                                                        ' > ',
                                                        t3.categorythirdname)                 AS category,
                                                 t4.categoryfirstname                         AS categoryfirstname,
                                                 t5.categorysecondname                        AS categorysecondname,
                                                 t3.categorythirdname                         AS categorythirdname,
                                                 suppliername,
                                                 price,
                                                 freight,
                                                 stock,
                                                 isvalid,
                                                 trialstaus,
                                                 billsstatus,
                                                 trialreason,
                                                 billserrorreason,
                                                 createdatetime,
                                                 trdatetime
                                          FROM (SELECT systemproductid,
                                                       referencecode,
                                                       brandid,
                                                       source,
                                                       parttype,
                                                       suppliername,
                                                       price,
                                                       freight,
                                                       stock,
                                                       isvalid,
                                                       trialstaus,
                                                       billsstatus,
                                                       trialreason,
                                                       billserrorreason,
                                                       createdatetime,
                                                       trdatetime
                                                FROM ods_pricefix_systemproduct_systemproduct
                                                WHERE hive_dt = DATE_SUB(`current_date`(), 1)
                                                  AND systemcategorythirdid = 0) t1
                                                   LEFT JOIN
                                               (SELECT brandid,
                                                       brandname
                                                FROM ods_pricefix_systemproduct_brand
                                                WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t2
                                               ON t1.brandid = t2.brandid
                                                   LEFT JOIN
                                               (SELECT categorythirdid,
                                                       categorysecondid,
                                                       categoryfirstid,
                                                       categorythirdname
                                                FROM ods_pricefix_systemproduct_categorythird
                                                WHERE hive_dt =
                                                      DATE_SUB(`current_date`(), 1)) t3
                                               ON t1.parttype = t3.categorythirdname
                                                   LEFT JOIN
                                               (SELECT categoryfirstid,
                                                       categoryfirstname
                                                FROM ods_goodsmonitor_systemproduct_categoryfirst
                                                WHERE hive_dt =
                                                      DATE_SUB(`current_date`(), 1)) t4
                                               ON t3.categoryfirstid = t4.categoryfirstid
                                                   LEFT JOIN
                                               (SELECT categorysecondid,
                                                       categorysecondname
                                                FROM ods_goodsmonitor_systemproduct_categorysecond
                                                WHERE hive_dt =
                                                      DATE_SUB(`current_date`(), 1)) t5
                                               ON t3.categorysecondid = t5.categorysecondid),
     t_multibrandsystemproduct AS (SELECT ''                                           AS systemproductid,
                                          CAST(t1.multibrandsystemproductid AS STRING) AS multibrandsystemproductid,
                                          CONCAT_WS(
                                                  ',', SORT_ARRAY(
                                                  SPLIT(
                                                          IF(
                                                                  t1.referencecode NOT LIKE '%=%' AND
                                                                  t1.referencecode != '',
                                                                  CONCAT(t1.referencecode, '=1'),
                                                                  t1.referencecode), ','
                                                  )))                                  AS bundle,
                                          3                                            AS source,
                                          t4.brandname                                 AS brand,

                                          t7.categoryfirstname                         AS categoryfirstname,
                                          t6.categorysecondname                        AS categorysecondname,
                                          t5.categorythirdname                         AS categorythirdname,
                                          t1.suppliername                              AS suppliername,
                                          t1.price                                     AS price,
                                          t1.freight                                   AS freight,
                                          t1.stock                                     AS stock,
                                          t1.isvalid                                   AS isvalid,
                                          t1.trialstaus                                AS trialstaus,
                                          t1.billsstatus                               AS billsstatus,
                                          t1.trialreason                               AS trialreason,
                                          t1.billserrorreason                          AS billserrorreason,
                                          t1.createdatetime                            AS createdatetime,
                                          t1.trdatetime                                AS trdatetime
                                   FROM (SELECT referencecode,
                                                multibrandsystemproductid,
                                                multibrandbundleid,
                                                suppliername,
                                                price,
                                                freight,
                                                stock,
                                                isvalid,
                                                trialstaus,
                                                billsstatus,
                                                trialreason,
                                                billserrorreason,
                                                createdatetime,
                                                trdatetime
                                         FROM ods_pricefix_systemproduct_multibrandsystemproduct
                                         WHERE hive_dt =
                                               DATE_SUB(`current_date`(), 1)) t1
                                            LEFT JOIN
                                        (SELECT multibrandsystemproductid,
                                                brandid,
                                                categoryproductid
                                         FROM ods_pricefix_systemproduct_multibrandsystemproductdetail
                                         WHERE hive_dt =
                                               DATE_SUB(`current_date`(), 1)) t2
                                        ON t1.multibrandsystemproductid = t2.multibrandsystemproductid
                                            LEFT JOIN

                                        (SELECT brandid,
                                                brandname
                                         FROM ods_pricefix_systemproduct_brand
                                         WHERE hive_dt =
                                               DATE_SUB(`current_date`(), 1)) t4
                                        ON t4.brandid = t2.brandid
                                            LEFT JOIN
                                        (SELECT MultiBrandBundleId,
                                                CategoryThirdId
                                         FROM ods_goodsmonitor_systemproduct_multibrandbundleproduct
                                         WHERE hive_dt =
                                               DATE_SUB(`current_date`(), 1)) t8
                                        ON t1.multibrandbundleid = t8.MultiBrandBundleId
                                            LEFT JOIN
                                        (SELECT categorythirdid,
                                                categorysecondid,
                                                categoryfirstid,
                                                categorythirdname
                                         FROM ods_pricefix_systemproduct_categorythird
                                         WHERE hive_dt =
                                               DATE_SUB(`current_date`(), 1)) t5
                                        ON t5.categorythirdid = t8.categorythirdid
                                            LEFT JOIN
                                        (SELECT categorysecondname,
                                                categorysecondid
                                         FROM ods_goodsmonitor_systemproduct_categorysecond
                                         WHERE hive_dt =
                                               DATE_SUB(`current_date`(), 1)) t6
                                        ON t6.categorysecondid = t5.categorysecondid
                                            LEFT JOIN
                                        (SELECT categoryfirstid
                                              , categoryfirstname
                                         FROM ods_goodsmonitor_systemproduct_categoryfirst
                                         WHERE hive_dt =
                                               DATE_SUB(`current_date`(), 1)) t7
                                        ON t5.categoryfirstid = t7.categoryfirstid),
     t_multi_brand AS (SELECT bundle,

                              CONCAT_WS(
                                      '|', SORT_ARRAY(
                                      COLLECT_SET(
                                              brand))) AS brand
                       FROM t_multibrandsystemproduct
                       GROUP BY bundle),
     t_multi_parttype AS (SELECT bundle,
                                 CONCAT_WS(
                                         '|', SORT_ARRAY(
                                         COLLECT_SET(
                                                 categoryfirstname)))  AS categoryfirstname,
                                 CONCAT_WS(
                                         '|', SORT_ARRAY(
                                         COLLECT_SET(
                                                 categorysecondname))) AS categorysecondname,
                                 CONCAT_WS(
                                         '|', SORT_ARRAY(
                                         COLLECT_SET(
                                                 categorythirdname)))  AS categorythirdname
                          FROM t_multibrandsystemproduct
                          GROUP BY bundle),

     t_multi_all AS (SELECT systemproductid,
                            multibrandsystemproductid,
                            t1.bundle                    AS bundle,
                            source,
                            t2.brand                     AS brand,
                            CONCAT(t3.categoryfirstname,
                                   ' > ',
                                   t3.categorysecondname,
                                   ' > ',
                                   t3.categorythirdname) AS category,
                            t3.categoryfirstname         AS categoryfirstname,
                            t3.categorysecondname        AS categorysecondname,
                            t3.categorythirdname         AS categorythirdname,
                            suppliername,
                            price,
                            freight,
                            stock,
                            isvalid,
                            trialstaus,
                            billsstatus,
                            trialreason,
                            billserrorreason,
                            createdatetime,
                            trdatetime

                     FROM t_multibrandsystemproduct t1
                              LEFT JOIN
                          t_multi_brand t2
                          ON t1.bundle = t2.bundle
                              LEFT JOIN
                          t_multi_parttype t3
                          ON t1.bundle = t3.bundle),
     t_dwd_systemproduct AS (SELECT systemproductid,
                                    multibrandsystemproductid,
                                    bundle,
                                    source,
                                    brand,
                                    category,
                                    categoryfirstname,
                                    categorysecondname,
                                    categorythirdname,
                                    suppliername,
                                    CAST(price AS DOUBLE),
                                    CAST(freight AS DOUBLE),
                                    stock,
                                    isvalid,
                                    trialstaus,
                                    billsstatus,
                                    trialreason,
                                    billserrorreason,
                                    createdatetime,
                                    trdatetime
                             FROM t_systemproduct
                             GROUP BY systemproductid,
                                      multibrandsystemproductid,
                                      bundle,
                                      source,
                                      brand,
                                      category,
                                      categoryfirstname,
                                      categorysecondname,
                                      categorythirdname,
                                      suppliername,
                                      price,
                                      freight,
                                      stock,
                                      isvalid,
                                      trialstaus,
                                      billsstatus,
                                      trialreason,
                                      billserrorreason,
                                      createdatetime,
                                      trdatetime
                             UNION
                             SELECT systemproductid,
                                    multibrandsystemproductid,
                                    bundle,
                                    source,
                                    brand,
                                    category,
                                    categoryfirstname,
                                    categorysecondname,
                                    categorythirdname,
                                    suppliername,
                                    CAST(price AS DOUBLE),
                                    CAST(freight AS DOUBLE),
                                    stock,
                                    isvalid,
                                    trialstaus,
                                    billsstatus,
                                    trialreason,
                                    billserrorreason,
                                    createdatetime,
                                    trdatetime
                             FROM t_systemproduct_category_third_0
                             GROUP BY systemproductid,
                                      multibrandsystemproductid,
                                      bundle,
                                      source,
                                      brand,
                                      category,
                                      categoryfirstname,
                                      categorysecondname,
                                      categorythirdname,
                                      suppliername,
                                      price,
                                      freight,
                                      stock,
                                      isvalid,
                                      trialstaus,
                                      billsstatus,
                                      trialreason,
                                      billserrorreason,
                                      createdatetime,
                                      trdatetime
                             UNION
                             SELECT systemproductid,
                                    multibrandsystemproductid,
                                    bundle,
                                    source,
                                    brand,
                                    category,
                                    categoryfirstname,
                                    categorysecondname,
                                    categorythirdname,
                                    suppliername,
                                    price,
                                    freight,
                                    stock,
                                    isvalid,
                                    trialstaus,
                                    billsstatus,
                                    trialreason,
                                    billserrorreason,
                                    createdatetime,
                                    trdatetime
                             FROM t_multi_all
                             GROUP BY systemproductid,
                                      multibrandsystemproductid,
                                      bundle,
                                      source,
                                      brand,
                                      category,
                                      categoryfirstname,
                                      categorysecondname,
                                      categorythirdname,
                                      suppliername,
                                      price,
                                      freight,
                                      stock,
                                      isvalid,
                                      trialstaus,
                                      billsstatus,
                                      trialreason,
                                      billserrorreason,
                                      createdatetime,
                                      trdatetime)
INSERT
OVERWRITE
TABLE
dwd_goodsmonitor_systemproduct_bundle_detail
SELECT *,
       DATE_SUB(`current_date`(), 1) AS dt
FROM t_dwd_systemproduct;


-- dwd_goodsmonitor_order_sale_order_detail
WITH t_order_bundle AS (SELECT clientordercode,
                               bundle,
                               platform,
--                             已经改名的店铺
                               `if`(shopname = 'ebay香港PartsGeek-US', 'ebay香港ar-autoparts1', shopname) AS shopname
                        FROM dwd_pricefix_order_sales_order_integration_part
                        WHERE hive_dt = DATE_SUB(`current_date`(), 1)
                        GROUP BY clientordercode, bundle, platform, shopname),

--     平台费率表中的店铺名换成店铺对照表中的ops店铺名
     t_platform_fee AS (SELECT t2.ops_shop_name AS shop_name,
                               t2.platform_name AS platform_name,
                               t1.platform_fee  AS platform_fee
                        FROM (SELECT shop,
                                     platform_fee,
                                     platform_name
                              FROM ods_pricefix_goods_platform_fee
                              WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t1
                                 LEFT JOIN
                             (SELECT *
                              FROM ods_pricefix_shop_shop_contrast
                              WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t2
                             ON t1.shop = t2.goods_shop_name),
     t_sale_order AS (SELECT t1.clientordercode                         AS clientordercode,
                             bundle,
                             salestotalprice,
                             platform,
                             `if`(platform_fee IS NULL, 999, platform_fee),
                             `if`(t5.clientordercode IS NOT NULL, 1, 0) AS isrefund,
                             `if`(t4.clientordercode IS NOT NULL, 1, 0) AS isreturngoods,
                             t1.shopname                                AS shopname
                      FROM (SELECT clientordercode,
                                   salestotalprice,
                                   `if`(shopname = 'ebay香港PartsGeek-US', 'ebay香港ar-autoparts1', shopname) AS shopname
                            FROM ods_pricefix_order_salesorder
                            WHERE hive_dt = DATE_SUB(`current_date`(), 1)
                              AND orderstatus NOT IN (5, 2)) t1
                               LEFT JOIN
                           t_order_bundle t2
                           ON t1.clientordercode = t2.clientordercode
                               LEFT JOIN
                           t_platform_fee t3
                           ON TRIM(LOWER(t3.platform_name)) = TRIM(LOWER(t2.platform)) AND
                              TRIM(t3.shop_name) = TRIM(t2.shopname)
                               LEFT JOIN
                           (SELECT clientordercode
                            FROM ods_goodsmonitor_order_returnorder
                            WHERE returnorderstatus = 1
                              AND returnauditingstatus = 1
                              AND signforstatus = 0
                              AND hive_dt = DATE_SUB(`current_date`(), 1)
                            GROUP BY clientordercode) t4
                           ON t1.clientordercode = t4.clientordercode
                               LEFT JOIN
                           (SELECT clientordercode
                            FROM ods_goodsmonitor_order_refundorder
                            WHERE refundstatus = 1
                              AND checkstatus = 1
                              AND hive_dt = DATE_SUB(`current_date`(), 1)
                            GROUP BY clientordercode) t5
                           ON t1.clientordercode = t5.clientordercode)

INSERT
OVERWRITE
TABLE
dwd_goodsmonitor_order_sale_order_detail
SELECT *,
       DATE_SUB(`current_date`(), 1) AS dt
FROM t_sale_order
WHERE bundle != '';


-- dwd_goodsmonitor_listing_listing_info

with goodsmonitor_listing_listing_info AS (SELECT t1.sku                                                 AS sku,
                                                  CONCAT_WS(',',
                                                            SORT_ARRAY(
                                                                    SPLIT(
                                                                            IF(t2.bundle_components NOT LIKE '%=%' AND
                                                                               t2.bundle_components != '',
                                                                               CONCAT(t2.bundle_components, '=1'),
                                                                               t2.bundle_components), ','
                                                                    )))                                  AS bundle,
                                                  CONCAT_WS('|', SORT_ARRAY(SPLIT(t2.part_type, '`|`'))) AS part_type,
                                                  t1.platform                                            AS publish_platform,
                                                  t1.shop_name                                           AS shop,
                                                  t1.price                                               AS price
                                           FROM (SELECT platform,
                                                        shop_name,
                                                        sku,
                                                        price
                                                 FROM ods_pricefix_listing_listing_online
                                                 WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t1
                                                    LEFT JOIN
                                                (SELECT shop_sku,
                                                        `if`(part_type LIKE '"%"',
                                                             REPLACE(REGEXP_REPLACE(part_type, '^"|"$', ''), ',', '|'),
                                                             REPLACE(part_type, ',', '|')) AS part_type,
                                                        bundle_components
                                                 FROM ods_goodsmonitor_goods_sku_bundle
                                                 WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t2
                                                ON t1.sku = t2.shop_sku),
     ranked_bundles AS (SELECT *,
                               ROW_NUMBER() OVER (PARTITION BY sku ORDER BY LENGTH(bundle) DESC, bundle DESC) as rn
                        FROM goodsmonitor_listing_listing_info)
INSERT
OVERWRITE
TABLE
dwd_goodsmonitor_listing_listing_info
select sku, bundle, part_type, publish_platform, shop, price, DATE_SUB(`current_date`(), 1) AS dt
from ranked_bundles
where rn = 1;















