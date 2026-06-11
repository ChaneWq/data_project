USE %hive_db_name%;


WITH t_onlinecode_contrast AS (SELECT t1.onlinecodecontrastid,
                                      t1.productsku                                   AS sku,
                                      CONCAT_WS(',', SORT_ARRAY(COLLECT_LIST(parts))) AS bundle
                               FROM (SELECT onlinecodecontrastid,
                                            productsku
                                     FROM ods_onlineinventoryupdate_order_onlinecodecontrast
                                     WHERE hive_dt = `current_date`()) t1
                                        LEFT JOIN
                                    (SELECT onlinecodecontrastid,
                                            CONCAT(relationno, '=', CAST(qty AS STRING)) AS parts
                                     FROM ods_onlineinventoryupdate_order_onlinecodecontrastdetail
                                     WHERE hive_dt = `current_date`()) t2
                                    ON t1.onlinecodecontrastid = t2.onlinecodecontrastid
                               GROUP BY t1.onlinecodecontrastid, t1.productsku),
     t_bundle_systemproduct AS (SELECT t1.bundle                  AS bundle,
                                       t1.bundle_systemproduct    AS bundle_original,
                                       `if`(t1.systemcategorythirdid = 0, t1.parttype,
                                            t2.categorythirdname) AS categorythirdname,
                                       t3.brandname               AS brand

                                FROM (SELECT referencecode         AS bundle_systemproduct,
                                             CONCAT_WS(',',
                                                       SORT_ARRAY(
                                                               SPLIT(
                                                                       IF(referencecode NOT LIKE '%=%' AND
                                                                          referencecode != '',
                                                                          CONCAT(referencecode, '=1'),
                                                                          referencecode), ','
                                                               ))) AS bundle,
                                             systemcategorythirdid,
                                             parttype,
                                             brandid
                                      FROM ods_onlineinventoryupdate_systemproduct_systemproduct
                                      WHERE hive_dt = `current_date`()) t1
                                         LEFT JOIN
                                     (SELECT categorythirdname,
                                             categorythirdid
                                      FROM ods_onlineinventoryupdate_systemproduct_categorythird
                                      WHERE hive_dt = `current_date`()) t2
                                     ON t1.systemcategorythirdid = t2.categorythirdid
                                         LEFT JOIN
                                     (SELECT brandid,
                                             brandname
                                      FROM ods_onlineinventoryupdate_systemproduct_brand
                                      WHERE hive_dt = `current_date`()) t3
                                     ON t1.brandid = t3.brandid),
     t_bundle_multibrandsystemproduct AS (SELECT t1.bundle               AS bundle,
                                                 t1.bundle_systemproduct AS bundle_original,
                                                 t3.categorythirdname    AS categorythirdname,
                                                 t5.brandname            AS brand
                                          FROM (SELECT referencecode         AS bundle_systemproduct,
                                                       CONCAT_WS(',',
                                                                 SORT_ARRAY(
                                                                         SPLIT(
                                                                                 IF(referencecode NOT LIKE '%=%' AND
                                                                                    referencecode != '',
                                                                                    CONCAT(referencecode, '=1'),
                                                                                    referencecode), ','
                                                                         ))) AS bundle,
                                                       MultiBrandBundleId,
                                                       multibrandsystemproductid
                                                FROM ods_onlineinventoryupdate_systemproduct_multibrandsystemproduct
                                                WHERE hive_dt = `current_date`()) t1
                                                   LEFT JOIN
                                               (SELECT MultiBrandBundleId,
                                                       CategoryThirdId
                                                FROM ods_onlineinventoryupdate_systemproduct_multibrandbundleproduct
                                                WHERE hive_dt = `current_date`()) t2
                                               ON t1.MultiBrandBundleId = t2.multibrandbundleid
                                                   LEFT JOIN
                                               (SELECT categorythirdname,
                                                       categorythirdid
                                                FROM ods_onlineinventoryupdate_systemproduct_categorythird
                                                WHERE hive_dt = `current_date`()) t3
                                               ON t2.categorythirdid = t3.categorythirdid
                                                   LEFT JOIN
                                               (SELECT multibrandsystemproductid,
                                                       brandid
                                                FROM ods_onlineinventoryupdate_systemproduct_multibrandsystemproductdetail
                                                WHERE hive_dt = `current_date`()) t4
                                               ON t1.multibrandsystemproductid = t4.multibrandsystemproductid
                                                   LEFT JOIN
                                               (SELECT brandid,
                                                       brandname
                                                FROM ods_onlineinventoryupdate_systemproduct_brand
                                                WHERE hive_dt = `current_date`()) t5
                                               ON t4.brandid = t5.brandid),
     t_bundle_systemproduct_resutlt AS (SELECT bundle,
                                               bundle_original,
                                               CONCAT_WS('|', SORT_ARRAY(COLLECT_SET(brand))) AS brand,
                                               SORT_ARRAY(COLLECT_SET(categorythirdname))[0]  AS part_type
                                        FROM t_bundle_systemproduct
                                        GROUP BY bundle, bundle_original),
     t_bundle_t_bundle_multibrandsystemproduct_resutlt AS (SELECT bundle,
                                                                  bundle_original,
                                                                  CONCAT_WS('|', SORT_ARRAY(COLLECT_SET(brand))) AS brand,
                                                                  SORT_ARRAY(COLLECT_SET(categorythirdname))[0]  AS part_type
                                                           FROM t_bundle_multibrandsystemproduct
                                                           GROUP BY bundle, bundle_original),
--      -- 前一天的sku_bundle
--      t_bundle_sku_bundle AS (SELECT
--                                  CONCAT_WS(',', SORT_ARRAY(SPLIT(
--                                          IF(
--                                                          bundle_components NOT LIKE '%=%' AND
--                                                          bundle_components != '', CONCAT(
--                                                                  bundle_components, '=1'), bundle_components), ','
--                                      )))           AS bundle,
--                                  bundle_components AS bundle_original,
--                                  brand             AS brand,
--                                  part_type         AS part_type
--                              FROM ads_onlineinventoryupdate_listing_sku_bundle
--                              WHERE hive_dt = DATE_SUB(`current_date`(), 1)),
     -- 初始化数据的bundle
     t_bundle_init AS (SELECT CONCAT_WS(',', SORT_ARRAY(SPLIT(
             IF(
                     bundle_components NOT LIKE '%=%' AND
                     bundle_components != '', CONCAT(
                             bundle_components, '=1'), bundle_components), ','
                                                        ))) AS bundle,
                              bundle_components             AS bundle_original,
                              brand                         AS brand,
                              part_type                     AS part_type
                       FROM ads_onlineinventoryupdate_listing_sku_bundle_init),
     t_bundle_all AS (SELECT bundle,
                             bundle_original,
                             MAX(brand)     AS brand,
                             MAX(part_type) AS part_type
                      FROM (SELECT bundle,
                                   bundle_original,
                                   brand,
                                   part_type
                            FROM t_bundle_systemproduct_resutlt
                            UNION ALL
                            SELECT bundle,
                                   bundle_original,
                                   brand,
                                   part_type
                            FROM t_bundle_t_bundle_multibrandsystemproduct_resutlt
                            UNION ALL
                            -- 前一天的sku_bundle
                            SELECT bundle,
                                   bundle AS bundle_original,
                                   ''     AS brand,
                                   ''     AS part_type
                            FROM t_onlinecode_contrast
                            UNION ALL
                            SELECT bundle,
                                   bundle_original,
                                   brand,
                                   part_type
                            FROM t_bundle_init) t1
                      GROUP BY bundle, bundle_original)
INSERT
OVERWRITE
TABLE
dwd_onlineinventoryupdate_all_bundle
SELECT *,
       `current_date`()
FROM t_bundle_all;



WITH t_onlinecode_contrast_sku_bundle_tmp AS (SELECT t1.onlinecodecontrastid,
                                                     t1.productsku                                   AS sku,
                                                     CONCAT_WS(',', SORT_ARRAY(COLLECT_LIST(parts))) AS bundle,
                                                     CONCAT_WS(',', COLLECT_LIST(parts))             AS bundle_original
                                              FROM (SELECT onlinecodecontrastid,
                                                           productsku
                                                    FROM ods_onlineinventoryupdate_order_onlinecodecontrast
                                                    WHERE hive_dt = `current_date`()) t1
                                                       LEFT JOIN
                                                   (SELECT onlinecodecontrastid,
                                                           CONCAT(relationno, '=', CAST(qty AS STRING)) AS parts
                                                    FROM ods_onlineinventoryupdate_order_onlinecodecontrastdetail
                                                    WHERE hive_dt = `current_date`()) t2
                                                   ON t1.onlinecodecontrastid = t2.onlinecodecontrastid
                                              GROUP BY t1.onlinecodecontrastid, t1.productsku),
     t_onlinecode_contrast_sku_bundle as (select sku,
                                                 bundle,
                                                 if(bundle NOT LIKE '%,%' AND bundle LIKE '%=1', SPLIT(bundle, '=')[0],
                                                    bundle) AS bundle_original
                                          from t_onlinecode_contrast_sku_bundle_tmp),
     -- 前一天的sku_bundle
--      t_bundle_sku_bundle AS (SELECT shop_sku              AS sku,
--                                     CONCAT_WS(',',
--                                               SORT_ARRAY(
--                                                       SPLIT(
--                                                               IF(bundle_components NOT LIKE '%=%' AND
--                                                                  bundle_components != '',
--                                                                  CONCAT(bundle_components, '=1'),
--                                                                  bundle_components), ','
--                                                       ))) AS bundle,
--                                     bundle_components     AS bundle_original,
--                                     brand                 AS brand,
--                                     part_type             AS part_type
--                              FROM ads_onlineinventoryupdate_listing_sku_bundle
--                              WHERE hive_dt = DATE_SUB(`current_date`(), 1)),
     t_publishgoods_systemproduct AS (SELECT t1.publishedgoodssku                           AS sku,
                                             coalesce(t4.bundle, CONCAT_WS(
                                                     ',',
                                                     SORT_ARRAY(
                                                             SPLIT(
                                                                     IF(
                                                                             t2.referencecode NOT LIKE
                                                                             '%=%' AND
                                                                             t2.referencecode !=
                                                                             '',
                                                                             CONCAT(t2.referencecode, '=1'),
                                                                             t2.referencecode
                                                                     ),
                                                                     ','
                                                             )
                                                     )
                                                                 ))                         AS bundle,
                                             coalesce(t4.bundle_original, t2.referencecode) AS bundle_original,
                                             t3.brand                                       AS brand,
                                             t3.part_type                                   AS part_type

                                      FROM (SELECT publishedgoodssku,
                                                   systemproductid
                                            FROM ods_onlineinventoryupdate_systemproduct_publishedgoods
                                            WHERE hive_dt = `current_date`()) t1
                                               LEFT JOIN
                                           (SELECT systemproductid,
                                                   referencecode
                                            FROM ods_onlineinventoryupdate_systemproduct_systemproduct
                                            WHERE hive_dt = `current_date`()) t2
                                           ON t1.systemproductid = t2.systemproductid
                                               LEFT JOIN
                                           (SELECT bundle_original,
                                                   bundle,
                                                   part_type,
                                                   brand
                                            FROM dwd_onlineinventoryupdate_all_bundle
                                            WHERE hive_dt = `current_date`()) t3
                                           ON t2.referencecode = t3.bundle_original
                                               left join (select bundle,
                                                                 sku,
                                                                 bundle_original
                                                          from t_onlinecode_contrast_sku_bundle) t4
                                                         on t1.publishedgoodssku = t4.sku),
     t_publishgoods_multibrandsystemproduct AS (SELECT t1.multibrandpublishedgoodssku AS sku,
                                                       CONCAT_WS(',',
                                                                 SORT_ARRAY(
                                                                         SPLIT(
                                                                                 IF(t2.referencecode NOT LIKE '%=%' AND
                                                                                    t2.referencecode != '',
                                                                                    CONCAT(t2.referencecode, '=1'),
                                                                                    t2.referencecode), ','
                                                                         )))          AS bundle,
                                                       t2.referencecode               AS bundle_original,
                                                       t3.brand                       AS brand,
                                                       t3.part_type                   AS part_type

                                                FROM (SELECT multibrandpublishedgoodssku,
                                                             multibrandsystemproductid
                                                      FROM ods_onlineinventoryupdate_systemproduct_multibrandpublishedgoods
                                                      WHERE hive_dt = `current_date`()) t1
                                                         LEFT JOIN
                                                     (SELECT multibrandsystemproductid,
                                                             referencecode
                                                      FROM ods_onlineinventoryupdate_systemproduct_multibrandsystemproduct
                                                      WHERE hive_dt = `current_date`()) t2
                                                     ON t1.multibrandsystemproductid = t2.multibrandsystemproductid
                                                         LEFT JOIN
                                                     (SELECT bundle_original,
                                                             part_type,
                                                             brand,
                                                             bundle
                                                      FROM dwd_onlineinventoryupdate_all_bundle
                                                      WHERE hive_dt = `current_date`()) t3
                                                     ON t2.referencecode = t3.bundle_original),
     t_sku_bundle_all_systemproduct AS (SELECT sku       AS sku,
                                               brand     as brand,
                                               part_type as part_type
                                        FROM t_publishgoods_systemproduct
                                        UNION ALL
                                        SELECT sku       AS sku,
                                               brand     as brand,
                                               part_type as part_type
                                        FROM t_publishgoods_multibrandsystemproduct),
     -- 线上编码的sku中，系统商品没有的sku
     t_onlinecode_contrast_sku_bundle_new AS (SELECT t1.sku,
                                                     t1.bundle,
                                                     t1.bundle_original,
                                                     `if`(t1.part_type is null or t1.part_type = '', t2.part_type,
                                                          t1.part_type) AS part_type,
                                                     t2.brand
                                              FROM (SELECT sku          AS sku,
                                                           bundle       AS bundle,
                                                           `if`(bundle NOT LIKE '%,%' AND bundle RLIKE '=1$',
                                                                SPLIT(bundle, '=')[0],
                                                                bundle) AS bundle_original,
                                                           ''           AS part_type
                                                    FROM t_onlinecode_contrast_sku_bundle) t1
                                                       LEFT JOIN
                                                   (SELECT sku, brand, part_type
                                                    FROM t_sku_bundle_all_systemproduct) t2
                                                   ON t1.sku = t2.sku
                                              WHERE t2.sku IS NULL),
     t_publish_listing_sku_bundle_tmp AS (SELECT shop_sku,
                                                 MAX(create_time) AS create_time_max
                                          FROM ods_onlineinventoryupdate_listing_publish_listing
                                          WHERE hive_dt = `current_date`()
                                          GROUP BY shop_sku),
     t_publish_listing_sku_bundle AS (SELECT t1.shop_sku        AS sku,
                                             coalesce(t3.bundle, t2.bundle)                   AS bundle,
                                             coalesce(t3.bundle_original, t2.bundle_original) AS bundle_original,
                                             t2.brand           AS brand,
                                             part_type          AS part_type
                                      FROM (SELECT shop_sku,
                                                   create_time_max
                                            FROM t_publish_listing_sku_bundle_tmp) t1
                                               LEFT JOIN
                                           (SELECT shop_sku                AS sku,
                                                   `if`(bundle_components NOT LIKE '%,%' AND
                                                        bundle_components RLIKE '=1$',
                                                        SPLIT(bundle_components, '=')[0],
                                                        bundle_components) AS bundle_original,
                                                   CONCAT_WS(',',
                                                             SORT_ARRAY(
                                                                     SPLIT(
                                                                             IF(bundle_components NOT LIKE '%=%' AND
                                                                                bundle_components != '',
                                                                                CONCAT(bundle_components, '=1'),
                                                                                bundle_components), ','
                                                                     )))   AS bundle,
                                                   create_time,
                                                   brand,
                                                   part_type
                                            FROM ods_onlineinventoryupdate_listing_publish_listing
                                            WHERE hive_dt = `current_date`()) t2
                                           ON t1.shop_sku = t2.sku AND t1.create_time_max = t2.create_time
                                               left join t_onlinecode_contrast_sku_bundle t3 on t1.shop_sku = t3.sku),
     t_sku_bundle_all AS (SELECT sku             AS sku,
                                 bundle          AS bundle,
                                 bundle_original AS bundle_original,
                                 brand           AS brand,
                                 part_type       AS part_type
                          FROM t_onlinecode_contrast_sku_bundle_new
                          -- 前一天的sku_bundle
--                           UNION ALL
--                           SELECT
--                               sku             AS sku,
--                               bundle          AS bundle,
--                               bundle_original AS bundle_original,
--                               brand           AS brand,
--                               part_type       AS part_type
--                           FROM t_bundle_sku_bundle
                          UNION ALL
                          SELECT sku             AS sku,
                                 bundle          AS bundle,
                                 bundle_original AS bundle_original,
                                 brand           AS brabd,
                                 part_type       AS part_type
                          FROM t_publishgoods_systemproduct
                          UNION ALL
                          SELECT sku             AS sku,
                                 bundle          AS bundle,
                                 bundle_original AS bundle_original,
                                 brand           AS brand,
                                 part_type       AS part_type
                          FROM t_publishgoods_multibrandsystemproduct
                          UNION ALL
                          SELECT sku             AS sku,
                                 bundle          AS bundle,
                                 bundle_original AS bundle_original,
                                 brand           AS brand,
                                 part_type       AS part_type
                          FROM t_publish_listing_sku_bundle),
     t_sku_bundle_result AS (SELECT sku,
                                    bundle,
                                    bundle_original,
                                    MAX(brand)     AS brand,
                                    MAX(part_type) AS part_type
                             FROM t_sku_bundle_all
                             GROUP BY sku, bundle, bundle_original),
     -- 用初始化数据补充参考编码
     t_init_add_bundle AS (SELECT t1.sku                                         AS sku,
                                  `if`(t1.bundle IS NULL,
                                       t2.bundle_new, t1.bundle)                 AS bundle,
                                  `if`(t1.bundle_original IS NULL,
                                       t2.bundle_components, t1.bundle_original) AS bundle_original,
                                  t1.brand                                       AS brand,
                                  t1.part_type                                   AS part_type
                           FROM t_sku_bundle_result t1
                                    LEFT JOIN
                                (SELECT bundle_components,
                                        bundle_new,
                                        shop_sku
                                 FROM ads_onlineinventoryupdate_listing_sku_bundle_init) t2
                                ON t1.sku = t2.shop_sku),
     -- 初始化数据有，原本逻辑里没有的sku
     t_init_no AS (SELECT t1.shop_sku          AS sku,
                          t1.bundle_new        AS bundle,
                          t1.bundle_components AS bundle_original,
                          t1.brand             AS brand,
                          t1.part_type         AS part_type
                   FROM ads_onlineinventoryupdate_listing_sku_bundle_init t1
                            LEFT JOIN
                        t_init_add_bundle t2
                        ON t1.shop_sku = t2.sku
                   WHERE t2.sku IS NULL),
     t_result AS (SELECT *
                  FROM t_init_no
                  UNION ALL
                  SELECT *
                  FROM t_init_add_bundle),
     -- 如果sku对应多条Bundle,留下bundle长度最长的(多PartNo形式的参考编码)
     ranked_bundles AS (SELECT SKU,
                               BUNDLE,
                               bundle_original,
                               brand,
                               part_type,
                               ROW_NUMBER() OVER (PARTITION BY SKU ORDER BY LENGTH(BUNDLE) DESC, BUNDLE DESC) as rn
                        FROM t_result)
INSERT
OVERWRITE
TABLE
dwd_onlineinventoryupdate_sku_bundle
SELECT distinct sku,
                upper(bundle),
                upper(bundle_original),
                brand,
                part_type,
                `current_date`() AS dt
FROM ranked_bundles
where rn = 1;



WITH t_bundle_parts_tmp AS (SELECT bundle
                            FROM dwd_onlineinventoryupdate_all_bundle
                            WHERE hive_dt = `current_date`()
                            GROUP BY bundle),
     t_bundle_parts AS (SELECT SPLIT(part, '=')[0] AS bundle_parts
                        FROM (SELECT part
                              FROM t_bundle_parts_tmp
                                       LATERAL VIEW EXPLODE(SPLIT(bundle, ',')) ex_col AS part
                              GROUP BY part) t1),

     t_part_lc_part_no AS (SELECT t1.bundle_parts      AS bundle_parts,
                                  t2.sku_on_supply     AS lc_part_no,
                                  t2.part_no           AS part_no,
                                  t2.ops_supplier_code AS ops_supplier_code,
                                  t3.suppliername      AS suppliername,
                                  t2.type              AS type
                           FROM (SELECT bundle_parts FROM t_bundle_parts) t1
                                    LEFT JOIN
                                (SELECT sku_on_supply,
                                        sku_on_bundle,
                                        ops_supplier_code,
                                        lc,
                                        part_no,
                                        type
                                 FROM ods_onlineinventoryupdate_supply_sku_match_code
                                 WHERE hive_dt = `current_date`()) t2
                                ON UPPER(t1.bundle_parts) = UPPER(t2.sku_on_bundle)
                                    LEFT JOIN
                                (SELECT suppliercode,
                                        suppliername
                                 FROM ods_onlineinventoryupdate_supply_supplier
                                 WHERE hive_dt = `current_date`()) t3
                                ON t2.ops_supplier_code = t3.suppliercode),
     t_supplier_goods_pa AS (SELECT t1.bundle_parts                          AS bundle_parts,
                                    t1.lc_part_no                            AS lc_part_no,
                                    t1.part_no                               AS part_no,
                                    'SU0002'                                 AS ops_supplier_code,
                                    'Parts Authority'                        AS supplier_name,
                                    `if`(t2.price IS NULL, 999999, t2.price) AS price,
                                    `if`(t2.stock IS NULL, 0, t2.stock)      AS stock
                             FROM (SELECT bundle_parts,
                                          lc_part_no,
                                          part_no
                                   FROM t_part_lc_part_no
                                   WHERE type = 2) t1
                                      LEFT JOIN
                                  (SELECT CONCAT(line, ' ', part)    AS lc_part_no,
                                          cost + core_price          AS price,
                                          super_stock - vendor_stock AS stock

                                   FROM ods_onlineinventoryupdate_supply_supply_stock_pa
                                   WHERE hive_dt = `current_date`()) t2
                                  ON UPPER(t1.lc_part_no) = UPPER(t2.lc_part_no)
                                      LEFT JOIN
                                  (SELECT CONCAT(masterlc, ' ', partno) AS lc_part_no
                                   FROM ods_onlineinventoryupdate_supply_suppliergoods
                                   WHERE hive_dt = `current_date`()
                                     AND suppliercode = 'SU0002'
                                     AND isvalid = 1) t3
                                  ON UPPER(t1.lc_part_no) = UPPER(t3.lc_part_no)),
     t_supplier_goods_jinbo AS (SELECT t1.sku_on_bundle                          AS bundle_parts,
                                       t2.product_code                           AS lc_part_no,
                                       t2.product_code                           AS part_no,
                                       'SU0061'                                  AS ops_supplier_code,
                                       'BROSCONE SHOCKS'                         AS supplier_name,
                                       `if`(t3.price IS NULL, t4.cost, t3.price) AS price,
                                       t2.usa_west_stock                         AS stock

                                FROM (SELECT product_code,
                                             usa_west_stock,
                                             guantong_stock
                                      FROM ods_onlineinventoryupdate_supply_supply_stock_jinbo
                                      WHERE hive_dt = `current_date`()) t2
                                         LEFT JOIN
                                     (SELECT sku_on_supply,
                                             sku_on_bundle
                                      FROM ods_onlineinventoryupdate_supply_sku_match_code
                                      WHERE hive_dt = `current_date`()
                                        AND type = 3) t1
                                     ON UPPER(t1.sku_on_supply) = UPPER(t2.product_code)
                                         LEFT JOIN
                                     (SELECT part_number,
                                             price
                                      FROM ods_onlineinventoryupdate_supply_supply_config_price
                                      WHERE hive_dt = `current_date`()
                                        AND type = 3) t3
                                     ON UPPER(t2.product_code) = UPPER(t3.part_number)
                                         LEFT JOIN
                                     (SELECT partno,

                                             remnantinventory,
                                             CASE
                                                 WHEN wey = 0 THEN 'KG'
                                                 WHEN wey = 1 THEN 'LB'
                                                 END            AS wey,
                                             (costprice + core) AS COST
                                      FROM ods_onlineinventoryupdate_supply_suppliergoods
                                      WHERE hive_dt = `current_date`()
                                        AND suppliercode = 'SU0061') t4
                                     ON UPPER(t2.product_code) = UPPER(t4.partno)),
     t_supplier_goods_batu AS (SELECT t1.sku_on_bundle                           AS bundle_parts,
                                      t2.lc_part_no                              AS lc_part_no,
                                      t2.lc_part_no                              AS part_no,
                                      'SU0005'                                   AS ops_supplier_code,
                                      '上海佰途'                                 AS supplier_name,
                                      `if`(t3.price IS NULL, t4.price, t3.price) AS price,
                                      `if`(t2.stock IS NULL, t4.stock, t2.stock) AS stock
                               FROM (SELECT lc_part_no,
                                            SUM(stock) AS stock
                                     FROM (SELECT product_code                      AS lc_part_no,
                                                  (usa_west_stock + guantong_stock) AS stock
                                           FROM ods_onlineinventoryupdate_supply_supply_stock_batu_usa
                                           WHERE hive_dt = `current_date`()
                                           UNION ALL
                                           SELECT part_number AS lc_part_no,
                                                  qyt         AS stock
                                           FROM ods_onlineinventoryupdate_supply_supply_stock_batu_gsp
                                           WHERE hive_dt = `current_date`()) t_batu
                                     GROUP BY lc_part_no) t2
                                        LEFT JOIN
                                    (SELECT sku_on_supply,
                                            sku_on_bundle
                                     FROM ods_onlineinventoryupdate_supply_sku_match_code
                                     WHERE hive_dt = `current_date`()
                                       AND type = 1) t1
                                    ON UPPER(t1.sku_on_supply) = UPPER(t2.lc_part_no)
                                        LEFT JOIN
                                    (SELECT part_number,
                                            price
                                     FROM ods_onlineinventoryupdate_supply_supply_config_price
                                     WHERE hive_dt = `current_date`()
                                       AND type = 1) t3
                                    ON UPPER(t2.lc_part_no) = UPPER(t3.part_number)
                                        LEFT JOIN
                                    (SELECT partno,
                                            CASE
                                                WHEN wey = 0 THEN 'KG'
                                                WHEN wey = 1 THEN 'LB'
                                                END            AS wey,
                                            (costprice + core) AS price,
                                            remnantinventory   AS stock
                                     FROM ods_onlineinventoryupdate_supply_suppliergoods
                                     WHERE hive_dt = `current_date`()
                                       AND suppliercode = 'SU0005') t4
                                    ON UPPER(t2.lc_part_no) = UPPER(t4.partno)),
     -- mrm
     t_supplier_goods_mrm AS (SELECT UPPER(t1.reference_code) AS bundle_parts,
                                     UPPER(t1.lc_part_no)     AS lc_part_no,
                                     UPPER(t1.part_no)        AS part_no,
                                     'SU0063'                 AS ops_supplier_code,
                                     t1.supply_name           AS supplier_name,
                                     t1.inventory             AS stock,
                                     t1.price                 AS price
                              FROM (SELECT reference_code,
                                           supply_name,
                                           CONCAT(lc, ' ', part_no) AS lc_part_no,
                                           inventory,
                                           lc,
                                           part_no,
                                           price
                                    FROM ods_onlineinventoryupdate_supply_supply_stock_mrm
                                    WHERE hive_dt = `current_date`()) t1),
     t_supplier_goods_self AS (SELECT t1.part_no        AS bundle_parts,
                                      ''                AS lc_part_no,
                                      ''                AS part_no,
                                      ops_supplier_code AS ops_supplier_code,
                                      t1.supply_name    AS supplier_name,
                                      0                 AS price,
                                      t1.stock          AS stock
                               FROM (SELECT supply_name,
                                            '自营' AS ops_supplier_code,
                                            part_no,
                                            stock
                                     FROM ods_onlineinventoryupdate_supply_supply_stock_self
                                     WHERE hive_dt = `current_date`()) t1),
     t_supply_stock_import as (SELECT t2.sku_on_bundle                                   AS bundle_parts,
                                      UPPER(t1.lc_part_no)                               AS lc_part_no,
                                      UPPER(t1.part_no)                                  AS part_no,
                                      ops_supply_code                                    AS ops_supplier_code,
                                      t1.supply_name                                     AS supplier_name,
                                      `if`(t1.price IS NULL, `if`(t3.price is null, t4.price, t3.price),
                                           t1.price)                                     AS price,
                                      `if`(t1.inventory IS NULL, t4.stock, t1.inventory) AS stock
                               FROM (SELECT supply_name,
                                            CONCAT(lc, ' ', part_no) AS lc_part_no,
                                            stock                    as inventory,
                                            lc,
                                            part_no,
                                            price,
                                            ops_supply_code
                                     FROM ods_ck_gzqp_supply_stock_import
                                     where hive_dt = `current_date`()) t1
                                        LEFT JOIN
                                    (SELECT sku_on_supply,
                                            sku_on_bundle
                                     FROM ods_onlineinventoryupdate_supply_sku_match_code
                                     WHERE hive_dt = `current_date`()
                                       AND type IN (4,5,6)) t2
                                    ON t2.sku_on_supply = t1.part_no
                                        LEFT JOIN
                                    (SELECT part_number,
                                            price
                                     FROM ods_onlineinventoryupdate_supply_supply_config_price
                                     WHERE hive_dt = `current_date`()
                                       AND type = 4) t3
                                    ON t1.part_no = t3.part_number
                                        LEFT JOIN
                                    (SELECT partno,
                                            CASE
                                                WHEN wey = 0 THEN 'KG'
                                                WHEN wey = 1 THEN 'LB'
                                                END            AS wey,
                                            (costprice + core) AS price,
                                            remnantinventory   AS stock
                                     FROM ods_onlineinventoryupdate_supply_suppliergoods
                                     WHERE hive_dt = `current_date`()
                                       AND suppliercode = 'SU0069') t4
                                    ON t1.part_no = t4.partno),
     t_supplier_goods_all AS (SELECT bundle_parts,
                                     lc_part_no,
                                     part_no,
                                     ops_supplier_code,
                                     supplier_name,
                                     price,
                                     stock
                              FROM t_supplier_goods_pa
                              UNION ALL
                              SELECT bundle_parts,
                                     lc_part_no,
                                     part_no,
                                     ops_supplier_code,
                                     supplier_name,
                                     `if`(price IS NULL, 999999, price) AS price,
                                     `if`(stock IS NULL, 999999, stock) AS stock
                              FROM t_supplier_goods_jinbo
                              UNION ALL
                              SELECT bundle_parts,
                                     lc_part_no,
                                     part_no,
                                     ops_supplier_code,
                                     supplier_name,
                                     `if`(price IS NULL, 999999, price) AS price,
                                     `if`(stock IS NULL, 999999, stock) AS stock
                              FROM t_supplier_goods_batu
                              UNION ALL
                              SELECT bundle_parts,
                                     lc_part_no,
                                     part_no,
                                     ops_supplier_code,
                                     supplier_name,
                                     `if`(price IS NULL, 999999, price) AS price,
                                     `if`(stock IS NULL, 999999, stock) AS stock
                              FROM t_supplier_goods_mrm
                              UNION
                              SELECT bundle_parts,
                                     lc_part_no,
                                     part_no,
                                     ops_supplier_code,
                                     supplier_name,
                                     `if`(price IS NULL, 999999, price) AS price,
                                     `if`(stock IS NULL, 999999, stock) AS stock
                              FROM t_supplier_goods_self
                              union
                              select bundle_parts,
                                     lc_part_no,
                                     part_no,
                                     ops_supplier_code,
                                     supplier_name,
                                     `if`(price IS NULL, 999999, price) AS price,
                                     `if`(stock IS NULL, 999999, stock) AS stock
                              from t_supply_stock_import)


INSERT
OVERWRITE
TABLE
dwd_onlineinventoryupdate_bundle_parts_detail
SELECT TRIM(bundle_parts) AS part,
       TRIM(lc_part_no)   AS lc_part_no,
       TRIM(part_no)      AS part_no,
       ops_supplier_code  AS ops_supplier_code,
       supplier_name      AS suppliername,
       stock              AS stock,
       price              AS price,
       `current_date`()   AS dt
FROM t_supplier_goods_all;


