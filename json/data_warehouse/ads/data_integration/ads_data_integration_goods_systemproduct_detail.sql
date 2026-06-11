USE %hive_db_name%;

-- 线上编码的bundle
WITH t_onlinecode_contrast AS (SELECT
                                   t1.onlinecodecontrastid,
                                   t1.productsku                                   AS sku,
                                   CONCAT_WS(',', SORT_ARRAY(COLLECT_LIST(parts))) AS bundle
                               FROM (SELECT
                                         onlinecodecontrastid,
                                         productsku
                                     FROM ods_pricefix_order_onlinecodecontrast
                                     WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t1
                                        LEFT JOIN
                                    (SELECT
                                         onlinecodecontrastid,
                                         CONCAT(relationno, '=', CAST(qty AS STRING)) AS parts
                                     FROM ods_pricefix_order_onlinecodecontrastdetail
                                     WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t2
                                    ON t1.onlinecodecontrastid = t2.onlinecodecontrastid
                               GROUP BY t1.onlinecodecontrastid, t1.productsku),

--     bundle的基本信息
     t_bundle_base AS (
         -- 商品系统的bundle基本信息
         SELECT
             systemproductid,
             multibrandsystemproductid,
             referencecode AS bundle,
             category,
             categoryfirstname,
             categorysecondname,
             categorythirdname
         FROM dwd_goodsmonitor_systemproduct_bundle_detail
         WHERE hive_dt = DATE_SUB(`current_date`(), 1)
         UNION ALL
         --爬虫等其他方式上架的bundle(不在商品系统里面)基本信息(bundle未排序)
         (SELECT
              -- systemproductid和multibrandsystemproductid,categorythirdname都为空
              ''        AS systemproductid,
              ''        AS multibrandsystemproductid,
              t1.bundle AS bundle,
              ''        AS category,
              ''        AS categoryfirstname,
              ''        AS categorysecondname,
              ''        AS categorythirdname
          FROM (SELECT
                    CONCAT_WS(',',
                              SORT_ARRAY(
                                      SPLIT(
                                              IF(TRIM(bundle_components) NOT LIKE '%=%' AND
                                                 TRIM(bundle_components) != '',
                                                 CONCAT(TRIM(bundle_components), '=1'),
                                                 TRIM(bundle_components)), ','
                                          ))) AS bundle
                FROM ods_goodsmonitor_goods_sku_bundle
                WHERE hive_dt = DATE_SUB(`current_date`(), 1)
                GROUP BY bundle_components) t1
                   LEFT JOIN
               (SELECT
                    referencecode
                FROM dwd_goodsmonitor_systemproduct_bundle_detail
                WHERE hive_dt = DATE_SUB(`current_date`(), 1)
                GROUP BY referencecode) t2
               ON t1.bundle = t2.referencecode
          WHERE t2.referencecode IS NULL)


         UNION ALL
--     线上编码对应的bundle
         (SELECT
              ''        AS systemproductid,
              ''        AS multibrandsystemproductid,
              t1.bundle AS bundle,
              ''        AS category,
              ''        AS categoryfirstname,
              ''        AS categorysecondname,
              ''        AS categorythirdname
          FROM (SELECT
                    bundle
                FROM t_onlinecode_contrast
                GROUP BY bundle) t1
                   LEFT JOIN
               (SELECT
                    referencecode
                FROM dwd_goodsmonitor_systemproduct_bundle_detail
                WHERE hive_dt = DATE_SUB(`current_date`(), 1)
                GROUP BY referencecode) t2
               ON t1.bundle = t2.referencecode
          WHERE t2.referencecode IS NULL)),


     t_bundle_base_bundle AS (SELECT
                                 distinct upper(bundle) as bundle
                              FROM t_bundle_base),
     --bundle拆开成part和数量
     t_bundle_parts_original AS (SELECT
                                     bundle,
                                     SPLIT(part, '=')[0] AS bundle_parts,
                                     SPLIT(part, '=')[1] AS bundle_parts_cnt
                                 FROM (SELECT
                                           part,
                                           bundle
                                       FROM t_bundle_base_bundle
                                                LATERAL VIEW EXPLODE(SPLIT(bundle, ',')) ex_col AS part) t1),
     --bundle拆开后，把相同的parts对应的数量合并
     t_bundle_parts AS (SELECT
                            bundle,
                            bundle_parts,
                            SUM(bundle_parts_cnt) AS bundle_parts_cnt
                        FROM t_bundle_parts_original
                        GROUP BY bundle, bundle_parts),
     --bundle库存数据预处理
     t_bundle_inventory_init AS (SELECT

                                     t1.bundle                                AS bundle,
                                     t1.bundle_parts_cnt                      AS bundle_parts_cnt,
                                     `if`(t2.parts IS NULL, 0, t2.inventory)  AS inventory,
                                     `if`(t2.parts IS NULL, 999999, t2.price) AS price,
                                     CASE
                                         WHEN t2.wey = 'LB' THEN t2.weight
                                         WHEN t2.wey = 'KG' THEN t2.weight * 2.2046
                                         WHEN t2.wey = 'GT' THEN t2.weight * 2.2046
                                         WHEN t2.wey = 'GP' THEN t2.weight
                                         ELSE 999999
                                         END                                  AS weight_lb,
                                     `if`(t2.parts IS NULL, 9999, t2.weight)  AS weight,
                                     'LB'                                     AS wey
                                 FROM (SELECT
                                           bundle,
                                           bundle_parts_cnt,
                                           bundle_parts
                                       FROM t_bundle_parts
                                       GROUP BY bundle, bundle_parts_cnt, bundle_parts) t1
                                          LEFT JOIN
                                      (SELECT
                                           upper(parts) as parts,
                                           SUM(inventory)                                              AS inventory,
                                           ABS(MAX(`if`(price >= 99999 or price = 9999, -999999, price))) AS price,
                                           MAX(weight)                                                 AS weight,
                                           wey
                                       FROM dws_inventorycalculation_bundle_parts_result
                                       WHERE hive_dt = DATE_SUB(`current_date`(), 1)
                                       GROUP BY upper(parts), wey) t2
                                      ON UPPER(t1.bundle_parts) = UPPER(t2.parts)),
     --bundle重量
     t_bundle_weight AS (SELECT
                             bundle,
                             SUM(weight * bundle_parts_cnt) AS weight,
                             wey
                         FROM t_bundle_inventory_init
                         GROUP BY bundle, wey),
     --bundle价格
     t_bundle_price AS (SELECT
                            bundle,
                            SUM(price * bundle_parts_cnt) AS price
                        FROM t_bundle_inventory_init
                        GROUP BY bundle),

     --bundle库存
     t_bundle_inventory AS (SELECT
                                bundle,
                                MIN(`floor`(inventory / bundle_parts_cnt)) AS inventory
                            FROM t_bundle_inventory_init
                            GROUP BY bundle),
     --库存计算结果
     t_bundle_inventory_all AS (SELECT
                                    t1.bundle                                                  AS bundle,
                                    t2.inventory                                               AS inventory,
                                    `if`(t3.price >= 999999, 0, t3.price)                      AS price,
                                    `if`(t1.weight >= 9999 OR t1.weight IS NULL, 0, t1.weight) AS weight,
                                    t1.wey                                                     AS wey
                                FROM t_bundle_weight t1
                                         LEFT JOIN
                                     t_bundle_inventory t2
                                     ON UPPER(t1.bundle) = UPPER(t2.bundle)
                                         LEFT JOIN
                                     t_bundle_price t3
                                     ON UPPER(t1.bundle) = UPPER(t3.bundle)),
     --库存计算最终结果
     t_all AS (SELECT
                   `if`(systemproductid = '', 0, CAST(systemproductid AS INT)) AS systemproductid,
                   `if`(multibrandsystemproductid = '', 0,
                        CAST(multibrandsystemproductid AS INT))                AS multibrandsystemproductid,
                   t1.bundle                                                   AS bundle,
                   t2.inventory                                                AS stock,
                   t2.price                                                    AS price,
                   t2.weight                                                   AS weight,
                   t2.wey                                                      AS wey,
                   --
                   t1.category                                                 AS category,
                   t1.categoryfirstname                                        AS categoryfirstname,
                   t1.categorysecondname                                       AS categorysecondname,
                   t1.categorythirdname                                        AS categorythirdname

               FROM t_bundle_base t1
                        LEFT JOIN
                    t_bundle_inventory_all t2
                    ON UPPER(t1.bundle) = UPPER(t2.bundle)),
     -- 增加字段：商品系统的原始bundle,品类,一级分类名,二级分类名,三级分类名
     t_original_bundle AS (SELECT

                               t1.systemproductid           AS systemproductid,
                               t1.multibrandsystemproductid AS multibrandsystemproductid,
                               t1.bundle                    AS bundle,
                               CASE
                                   WHEN t1.systemproductid != 0 AND t1.multibrandsystemproductid = 0
                                       THEN t2.referencecode
                                   WHEN t1.multibrandsystemproductid != 0 AND t1.systemproductid = 0
                                       THEN t3.referencecode
                                   ELSE t1.bundle
                                   END                      AS bundle_systemproduct,
                               t1.category                  AS category,
                               t1.categoryfirstname         AS categoryfirstname,
                               t1.categorysecondname        AS categorysecondname,
                               t1.categorythirdname         AS categorythirdname,
                               stock,
                               price,
                               weight,
                               wey
                           FROM t_all t1
                                    LEFT JOIN
                                (SELECT
                                     systemproductid,
                                     referencecode
                                 FROM ods_pricefix_systemproduct_systemproduct
                                 WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t2
                                ON t1.systemproductid = t2.systemproductid
                                    LEFT JOIN
                                (SELECT
                                     multibrandsystemproductid,
                                     referencecode
                                 FROM ods_pricefix_systemproduct_multibrandsystemproduct
                                 WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t3
                                ON t1.multibrandsystemproductid = t3.multibrandsystemproductid),
     -- 去重
     t_original_bundle_distinct AS (SELECT
                                        systemproductid,
                                        multibrandsystemproductid,
                                        bundle,
                                        bundle_systemproduct,
                                        category,
                                        categoryfirstname,
                                        categorysecondname,
                                        categorythirdname,
                                        stock,
                                        price,
                                        weight,
                                        wey
                                    FROM t_original_bundle
                                    GROUP BY systemproductid,
                                             multibrandsystemproductid,
                                             bundle,
                                             bundle_systemproduct,
                                             category,
                                             categoryfirstname,
                                             categorysecondname,
                                             categorythirdname,
                                             stock,
                                             price,
                                             weight,
                                             wey)

INSERT
OVERWRITE
TABLE
ads_data_integration_goods_systemproduct_detail
SELECT *,
       DATE_SUB(`current_date`(), 1) AS dt
FROM t_original_bundle_distinct;

-- 输出的参考编码为商品系统原始的参考编码
INSERT OVERWRITE TABLE ads_data_integration_goods_systemproduct_detail_tmp
SELECT
    system_product_id              AS system_product_id,
    multi_brand_system_product_id  AS multi_brand_system_product_id,
    bundle,
    `if`(bundle_system_product RLIKE '=1^' AND bundle_system_product not LIKE '%,%',
        split(bundle_system_product,'=')[0],
        bundle_system_product) as bundle_system_product,
    category,
    category_first_name,
    category_second_name,
    category_third_name,
    stock,
    price,
    weight,
    `if`(weight_unit = 'LB', 0, 1) AS weight_unit
FROM ads_data_integration_goods_systemproduct_detail
WHERE hive_dt = DATE_SUB(`current_date`(), 1);
