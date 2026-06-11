USE %hive_db_name%;


WITH

--     bundle的基本信息
t_bundle_base AS (SELECT bundle
                  FROM dwd_onlineinventoryupdate_sku_bundle
                  WHERE hive_dt = `current_date`()
                  GROUP BY bundle
                  UNION ALL
                  SELECT bundle
                  FROM dwd_onlineinventoryupdate_all_bundle
                  WHERE hive_dt = `current_date`()
                  GROUP BY bundle),

t_bundle_base_bundle AS (SELECT bundle
                         FROM t_bundle_base
                         GROUP BY bundle),
--bundle拆开成part和数量
t_bundle_parts_original AS (SELECT bundle,
                                   SPLIT(part, '=')[0] AS bundle_parts,
                                   SPLIT(part, '=')[1] AS bundle_parts_cnt
                            FROM (SELECT part,
                                         bundle
                                  FROM t_bundle_base_bundle
                                           LATERAL VIEW EXPLODE(SPLIT(bundle, ',')) ex_col AS part) t1),
--bundle拆开后，把相同的parts对应的数量合并
t_bundle_parts AS (SELECT bundle,
                          bundle_parts,
                          SUM(bundle_parts_cnt) AS bundle_parts_cnt
                   FROM t_bundle_parts_original
                   GROUP BY bundle, bundle_parts),
--bundle库存数据预处理
t_bundle_inventory_init AS (SELECT t1.bundle                                AS bundle,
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
                            FROM (SELECT bundle,
                                         bundle_parts_cnt,
                                         bundle_parts
                                  FROM t_bundle_parts
                                  GROUP BY bundle, bundle_parts_cnt, bundle_parts) t1
                                     LEFT JOIN
                                 (SELECT parts,
                                         SUM(inventory)                                              AS inventory,
                                         MAX(`if`(price >= 999999 AND price != 9999, 999999, price)) AS price,
                                         MAX(weight)                                                 AS weight,
                                         wey
                                  FROM dws_onlineinventoryupdate_bundle_parts_result
                                  WHERE hive_dt = `current_date`()
                                  GROUP BY parts, wey) t2
                                 ON UPPER(t1.bundle_parts) = UPPER(t2.parts)),
--bundle重量
t_bundle_weight AS (SELECT bundle,
                           SUM(weight * bundle_parts_cnt) AS weight,
                           wey
                    FROM t_bundle_inventory_init
                    GROUP BY bundle, wey),
--bundle价格
t_bundle_price AS (SELECT bundle,
                          SUM(price * bundle_parts_cnt) AS price
                   FROM t_bundle_inventory_init
                   GROUP BY bundle),

--bundle库存
t_bundle_inventory AS (SELECT bundle,
                              MIN(`floor`(inventory / bundle_parts_cnt)) AS inventory
                       FROM t_bundle_inventory_init
                       GROUP BY bundle),
--库存计算结果
t_bundle_inventory_all AS (SELECT t1.bundle                                                  AS bundle,
                                  t2.inventory                                               AS inventory,
                                  `if`(t3.price >= 999999, 0, t3.price)                      AS price,
                                  `if`(t1.weight >= 9999 OR t1.weight IS NULL, 0, t1.weight) AS weight,
                                  t1.wey                                                     AS wey
                           FROM t_bundle_weight t1
                                    LEFT JOIN t_bundle_inventory t2
                                              ON t1.bundle = t2.bundle
                                    LEFT JOIN t_bundle_price t3
                                              ON t1.bundle = t3.bundle),
--库存计算最终结果
t_all AS (SELECT t1.bundle    AS bundle,
                 t2.inventory AS stock,
                 t2.price     AS price,
                 t2.weight    AS weight,
                 t2.wey       AS wey

          FROM (SELECT bundle
                FROM t_bundle_base
                GROUP BY bundle) t1
                   LEFT JOIN
               t_bundle_inventory_all t2
               ON UPPER(t1.bundle) = UPPER(t2.bundle)),

t_original_bundle AS (SELECT t1.bundle                                    AS bundle,
                             `if`(t2.bundle_original IS NULL,
                                  t3.bundle_original, t2.bundle_original) AS bundle_original,
                             t1.stock                                     AS stock,
                             t1.price                                     AS cost,
                             t1.weight                                    AS weight,
                             t1.wey                                       AS weight_unit
                      FROM (SELECT bundle,
                                   stock,
                                   price,
                                   weight,
                                   wey
                            FROM t_all) t1
                               LEFT JOIN
                           (SELECT bundle,
                                   bundle_original
                            FROM dwd_onlineinventoryupdate_all_bundle
                            WHERE hive_dt = `current_date`()) t2
                           ON t1.bundle = t2.bundle
                               LEFT JOIN
                           (SELECT bundle,
                                   bundle_original
                            FROM dwd_onlineinventoryupdate_sku_bundle
                            WHERE hive_dt = `current_date`()
                            GROUP BY bundle, bundle_original) t3
                           ON t1.bundle = t3.bundle
                      GROUP BY t1.bundle, t2.bundle_original, t1.stock, t1.price, t1.weight, t1.wey,
                               t3.bundle_original),
t_original_bundle_distinct AS (SELECT bundle,
                                      bundle_original,
                                      stock,
                                      cost,
                                      weight,
                                      weight_unit
                               FROM t_original_bundle
                               GROUP BY bundle,
                                        bundle_original,
                                        stock,
                                        cost,
                                        weight,
                                        weight_unit)
INSERT
OVERWRITE
TABLE
ads_onlineinventoryupdate_goods_bundle_stock
SELECT *,
       `current_date`() AS dt
FROM t_original_bundle_distinct;


WITH t_sku_bundle AS (SELECT `current_date`()                                  AS dt,
                             t2.item_id,
                             t2.platform,
                             t2.shop_name,
                             t1.sku                                            AS shop_sku,
                             t2.source_shop,
                             t2.source_sku,
                             t2.parent_sku,
                             t2.supply_attr,
                             `if`(t1.bundle_original IS NULL,
                                  t3.bundle_components,
                                  t1.bundle_original)                          AS bundle_components,
                             `if`(t1.bundle IS NULL, t3.bundle_new, t1.bundle) AS bundle_new,
                             t2.product_line,
                             t1.brand                                          AS brand,
                             t1.part_type                                      AS part_type,
                             t2.published_source,
                             t2.data_source,
                             t2.published_status,
                             t2.removal_reason,
                             t2.collating_batch,
                             t2.registrant,
                             t2.remark,
                             t2.weight,
                             t2.bundle_new_s,
                             t2.brands,
                             t2.part_type_s,
                             `current_timestamp`()                             AS create_time,
                             t2.shop_id,
                             t2.platform_code

                      FROM (SELECT sku,
                                   MIN(bundle_original) AS bundle_original,
                                   bundle               AS bundle,
                                   brand,
                                   part_type
                            FROM dwd_onlineinventoryupdate_sku_bundle
                            WHERE hive_dt = `current_date`()
                            GROUP BY sku, brand, part_type, bundle) t1
                               LEFT JOIN
                           (select *
                            from (SELECT *, row_number() over (partition by shop_sku order by create_time desc ) rn
                                  FROM ods_onlineinventoryupdate_listing_publish_listing
                                  WHERE hive_dt = `current_date`()) a
                            where rn = 1) t2
                           ON t1.sku = t2.shop_sku
                               LEFT JOIN
                           (SELECT shop_sku,
                                   bundle_components,
                                   bundle_new
                            FROM ads_onlineinventoryupdate_listing_sku_bundle_init
                            WHERE shop_sku != '挂单编码') t3
                           ON t1.sku = t3.shop_sku
                      GROUP BY t2.item_id, t2.platform, t2.shop_name, t1.sku, t2.source_shop, t2.source_sku,
                               t2.parent_sku, t2.supply_attr, t1.bundle_original, t1.bundle, t2.product_line,
                               t2.brand, t1.part_type, t2.published_source, t2.data_source, t2.published_status,
                               t2.removal_reason, t2.collating_batch, t2.registrant, t2.remark, t2.weight,
                               t2.bundle_new_s, t1.brand, t2.brands, t2.part_type_s, t2.create_time, t2.shop_id,
                               t2.platform_code, t3.bundle_new, t3.bundle_components),
     -- sku_bundle的初始化数据，不会对这部分数据做任何处理，直接放到sku_bundle中
     t_sku_bundle_init AS (SELECT `current_date`()      AS dt,
                                  item_id,
                                  platform,
                                  shop_name,
                                  shop_sku,
                                  source_shop,
                                  source_sku,
                                  parent_sku,
                                  supply_attr,
                                  bundle_components,
                                  bundle_new,
                                  product_line,
                                  brand,
                                  part_type,
                                  published_source,
                                  data_source,
                                  published_status,
                                  removal_reason,
                                  collating_batch,
                                  registrant,
                                  remark,
                                  weight,
                                  bundle_new_s,
                                  brands,
                                  part_type_s,
                                  `current_timestamp`() AS create_time,
                                  shop_id,
                                  platform_code
                           FROM ads_onlineinventoryupdate_listing_sku_bundle_init
                           WHERE shop_sku != '挂单编码'),
     -- 初始化数据中有，原本数据中没有的sku
     t_init_no AS (SELECT t1.*
                   FROM t_sku_bundle_init t1
                            LEFT JOIN
                        t_sku_bundle t2
                        ON t1.shop_sku = t2.shop_sku
                   WHERE t2.shop_sku IS NULL),
     t_sku_bundle_result AS (SELECT *
                             FROM t_sku_bundle
                             UNION ALL
                             SELECT *
                             FROM t_init_no)
INSERT
OVERWRITE
TABLE
ads_onlineinventoryupdate_listing_sku_bundle
SELECT distinct dt,
                item_id,
                platform,
                shop_name,
                shop_sku,
                source_shop,
                source_sku,
                parent_sku,
                supply_attr,
                bundle_components,
                bundle_new,
                product_line,
                brand,
                part_type,
                published_source,
                data_source,
                published_status,
                removal_reason,
                collating_batch,
                registrant,
                remark,
                weight,
                bundle_new_s,
                brands,
                part_type_s,
                create_time,
                shop_id,
                platform_code,
                `current_date`()
FROM t_sku_bundle_result;


WITH t_result_sku_bundle AS (SELECT t1.sku             AS sku,
                                    t2.bundle          AS bundle,
                                    t2.bundle_original AS bundle_original,
                                    t2.brand           AS brand,
                                    t2.part_type       AS part_type
                             FROM (SELECT sku
                                   FROM (SELECT sku
                                         FROM ods_onlineinventoryupdate_listing_listing_online
                                         WHERE hive_dt = `current_date`()
                                         UNION ALL
                                         SELECT shop_sku AS sku
                                         FROM ods_onlineinventoryupdate_listing_publish_listing
                                         WHERE hive_dt = `current_date`()
                                         UNION ALL
                                         SELECT shop_sku AS sku
                                         FROM ads_onlineinventoryupdate_listing_sku_bundle_init
                                         WHERE shop_sku != '挂单编码'
                                         UNION ALL
                                         SELECT sku
                                         FROM dwd_onlineinventoryupdate_sku_bundle
                                         WHERE hive_dt = `current_date`()) t_sku
                                   GROUP BY sku) t1
                                      LEFT JOIN
                                  (SELECT sku,
                                          MIN(bundle_original) AS bundle_original,
                                          bundle               AS bundle,
                                          brand,
                                          part_type
                                   FROM dwd_onlineinventoryupdate_sku_bundle
                                   WHERE hive_dt = `current_date`()
                                   GROUP BY sku, bundle, brand, part_type) t2
                                  ON t1.sku = t2.sku
                             GROUP BY t1.sku, t2.bundle, t2.bundle_original, t2.brand, t2.part_type),
     t_shop_name AS (SELECT `if`(t1.platform_name = 'ebay', t2.ebay_shop_name, t1.shop_name) AS shop_name,
                            t2.platform_shop_id                                              AS shop_id,
                            t1.max_online_stock                                              AS max_online_stock
                     FROM (SELECT shop_name,
                                  platform_name,
                                  max_online_stock
                           FROM ods_onlineinventoryupdate_shop_t_platform_shop
                           WHERE hive_dt = `current_date`()) t1
                              LEFT JOIN
                          (SELECT ebay_shop_name,
                                  goods_shop_name,
                                  platform_shop_id
                           FROM ods_onlineinventoryupdate_shop_shop_contrast
                           WHERE hive_dt = `current_date`()) t2
                          ON t1.shop_name = t2.goods_shop_name
                     GROUP BY t1.platform_name, t2.ebay_shop_name, t1.shop_name, t2.platform_shop_id,
                              t1.max_online_stock),
     t_result_all AS (SELECT `current_date`()              AS dt,
                             t2.platform                   AS platform,
                             t2.platform_code              AS platform_code,
                             t2.shop_name                  AS shop_name,
                             t1.sku                        AS shop_sku,
                             t2.item_id                    AS item_id,
                             t2.price                      AS sale_price,
                             t2.quantity                   AS online_inventory,
                             `if`(t1.bundle_original IS NULL, t3.bundle_components,
                                  t1.bundle_original)      AS bundle_components,
                             t1.bundle                     AS bundle_new,
                             t3.data_source                AS data_source,
                             t1.brand                      AS brand,
                             t3.product_line               AS product_line,
                             t3.published_source           AS published_source,
                             ''                            AS supply_name,
                             t4.cost                       AS cost_price,
                             t4.stock                      AS stock,
                             t2.price - t5.price_yesterday AS price_change,
                             t4.stock - t2.quantity        AS stock_change,
                             t4.weight                     AS weight,
                             t2.sold_quantity              AS sold_quantity,
--                           `if`(t2.sku IS NOT NULL, '已刊登', '其他') AS published_status,
--                           `if`(t2.sku IS NOT NULL, '已刊登', '未刊登') AS published_status,
                             t3.bundle_new_s               AS bundle_new_s,
                             t3.brands                     AS brands,
                             t3.part_type_s                AS part_type_s,
                             t2.publish_time               AS listing_time,
                             `current_timestamp`()         AS create_time,
                             t4.stock                      AS real_stock,
                             t1.part_type                  AS part_type,
                             t7.platform_shop_id           AS shop_id,
                             ''                            AS supplier,
                             t6.max_online_stock           AS max_online_stock
                      FROM (SELECT sku,
                                   bundle_original,
                                   bundle,
                                   brand,
                                   part_type
                            FROM t_result_sku_bundle
                            GROUP BY sku, bundle_original, bundle, brand, part_type) t1
                               LEFT JOIN
                           (SELECT platform,
                                   platform_code,
                                   shop_name,
                                   item_id,
                                   price,
                                   quantity,
                                   sold_quantity,
                                   publish_time,
                                   shop_id,
                                   sku
                            FROM ods_onlineinventoryupdate_listing_listing_online
                            WHERE hive_dt = `current_date`()) t2
                           ON t1.sku = t2.sku
                               LEFT JOIN
                           (SELECT shop_sku,
                                   part_type_s,
                                   bundle_new_s,
                                   brands,
                                   data_source,
                                   brand,
                                   product_line,
                                   bundle_components,
                                   published_source,
                                   bundle_new
                            FROM ods_onlineinventoryupdate_listing_publish_listing
                            WHERE hive_dt = `current_date`()) t3
                           ON t1.sku = t3.shop_sku
                               LEFT JOIN
                           (SELECT bundle,
                                   cost,
                                   stock,
                                   weight
                            FROM ads_onlineinventoryupdate_goods_bundle_stock
                            WHERE hive_dt = `current_date`()
                              AND bundle != '0'
                            GROUP BY bundle, cost, stock, weight) t4
                           ON t1.bundle = t4.bundle

                               LEFT JOIN
                           (SELECT sku      AS sku_yesterday,
                                   price    AS price_yesterday,
                                   quantity AS quantity_yesterday
                            FROM ods_onlineinventoryupdate_listing_listing_online
                            WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t5
                           ON t1.sku = t5.sku_yesterday
                               LEFT JOIN
                           (SELECT shop_name,
                                   max_online_stock
                            FROM t_shop_name) t6
                           ON t2.shop_name = t6.shop_name
                               LEFT JOIN
                           (SELECT CONCAT(ebay_shop_name, goods_shop_name, ops_shop_name,
                                          amazon_shop_name) AS shop_name_concate,
                                   platform_shop_id
                            FROM ods_onlineinventoryupdate_shop_shop_contrast
                            WHERE hive_dt = `current_date`()
                              AND goods_shop_name NOT IN ('Amazon us 纵腾 02', 'Amazon-广州-PartsHorizon 02')) t7
                           ON INSTR(t7.shop_name_concate, t2.shop_name) > 0
                      GROUP BY t2.platform, t2.platform_code, t2.shop_name, t1.sku, t2.item_id,
                               t2.price, t2.quantity, t1.bundle_original, t3.bundle_components,
                               t3.bundle_new, t3.data_source, t1.brand, t3.product_line,
                               t3.published_source, t4.cost, t4.stock, t2.price - t5.price_yesterday,
                               t4.weight, t2.sold_quantity, t3.bundle_new_s, t3.brands, t3.part_type_s,
                               t2.publish_time, t4.stock, t1.part_type, t7.platform_shop_id,
                               t1.bundle, t2.shop_id, t6.max_online_stock),
     t_ads_result_all AS (SELECT dt,
                                 platform,
                                 platform_code,
                                 shop_name,
                                 shop_sku,
                                 item_id,
                                 sale_price,
                                 online_inventory,
                                 bundle_components,
                                 CONCAT_WS(',',
                                           SORT_ARRAY(
                                                   SPLIT(
                                                           IF(bundle_components NOT LIKE '%=%' AND
                                                              bundle_components != '',
                                                              CONCAT(bundle_components, '=1'),
                                                              bundle_components), ','
                                                   )))                      AS bundle_new,
                                 data_source,
                                 brand,
                                 product_line,
                                 published_source,
                                 supply_name,
                                 cost_price,
                                 CASE
                                     WHEN platform = 'walmart' AND real_stock > 1 AND real_stock < 10
                                         THEN real_stock - 1
                                     WHEN platform = 'walmart' AND real_stock = 0
                                         THEN 0
                                     WHEN platform = 'walmart' AND real_stock >= 10
                                         THEN 10
                                     WHEN
                                         platform != 'walmart' AND real_stock > t1.max_online_stock
                                         THEN max_online_stock
                                     WHEN
                                         platform != 'walmart' AND real_stock < max_online_stock
                                         THEN real_stock
                                     ELSE online_inventory
                                     END                                    AS stock,
                                 price_change,
                                 CASE
                                     WHEN max_online_stock = -1
                                         THEN real_stock - online_inventory
                                     WHEN
                                         real_stock > t1.max_online_stock
                                         THEN max_online_stock - online_inventory
                                     WHEN real_stock < max_online_stock
                                         THEN real_stock - online_inventory
                                     ELSE online_inventory - online_inventory
                                     END                                    AS stock_change,
                                 weight,
                                 sold_quantity,
                                 `if`(t2.sku IS NOT NULL, '已刊登', '其他') AS published_status,
                                 bundle_new_s,
                                 brands,
                                 part_type_s,
                                 listing_time,
                                 create_time,
                                 real_stock,
                                 part_type,
                                 shop_id,
                                 supplier

                          FROM t_result_all t1
                                   LEFT JOIN
                               (SELECT sku
                                FROM ods_onlineinventoryupdate_listing_listing_online
                                WHERE hive_dt = `current_date`()
                                GROUP BY sku) t2
                               ON t1.shop_sku = t2.sku
                          GROUP BY dt, platform, platform_code, shop_name, shop_sku, item_id,
                                   sale_price, online_inventory, bundle_components,
                                   data_source, brand, product_line, published_source, supply_name,
                                   cost_price, platform, real_stock, max_online_stock, weight,
                                   sold_quantity, sku, price_change, bundle_new_s, brands,
                                   part_type_s, listing_time, create_time, real_stock, part_type,
                                   shop_id, supplier),
     -- 如果sku对应多个参考编码,留下bundle长度最长的(多PartNo形式的参考编码)
     ranked_bundles AS (SELECT *,
                               ROW_NUMBER() OVER (PARTITION BY shop_sku ORDER BY LENGTH(bundle_components) DESC, bundle_components DESC) as rn
                        FROM t_ads_result_all)
INSERT
OVERWRITE
TABLE
ads_onlineinventoryupdate_listing_listing_inventory_result_all
SELECT distinct dt,
                platform,
                platform_code,
                shop_name,
                shop_sku,
                item_id,
                sale_price,
                online_inventory,
                bundle_components,
                bundle_new,
                data_source,
                brand,
                product_line,
                published_source,
                supply_name,
                cost_price,
                stock,
                price_change,
                stock_change,
                weight,
                sold_quantity,
                published_status,
                bundle_new_s,
                brands,
                part_type_s,
                listing_time,
                create_time,
                real_stock,
                part_type,
                shop_id,
                supplier,
                `current_date`()
FROM ranked_bundles
where rn = 1;


INSERT OVERWRITE TABLE ads_onlineinventoryupdate_listing_sku_bundle_tmp
SELECT dt,
       item_id,
       platform,
       shop_name,
       shop_sku,
       source_shop,
       source_sku,
       parent_sku,
       supply_attr,
       bundle_components,
       bundle_new,
       product_line,
       brand,
       part_type,
       published_source,
       data_source,
       published_status,
       removal_reason,
       collating_batch,
       registrant,
       remark,
       weight,
       bundle_new_s,
       brands,
       part_type_s,
       create_time,
       shop_id,
       platform_code
FROM ads_onlineinventoryupdate_listing_sku_bundle
WHERE hive_dt = `current_date`();


INSERT OVERWRITE TABLE ads_onlineinventoryupdate_listing_listing_inventory_result_all_tmp
SELECT dt,
       platform,
       platform_code,
       shop_name,
       shop_sku,
       item_id,
       sale_price,
       online_inventory,
       bundle_components,
       bundle_new,
       data_source,
       brand,
       product_line,
       published_source,
       supply_name,
       cost_price,
       stock,
       price_change,
       stock_change,
       weight,
       sold_quantity,
       published_status,
       bundle_new_s,
       brands,
       part_type_s,
       listing_time,
       create_time,
       real_stock,
       part_type,
       shop_id,
       supplier
FROM ads_onlineinventoryupdate_listing_listing_inventory_result_all
WHERE hive_dt = `current_date`();

--
-- INSERT OVERWRITE TABLE ads_data_integration_goods_systemproduct_detail_tmp_sync
-- SELECT
--     0,
--     0,
--     bundle,
--     `if`(bundle_original NOT LIKE '%,%' AND bundle_original RLIKE '=1$',
--          SPLIT(bundle_original, '=')[0],
--          bundle_original),
--     '',
--     '',
--     '',
--     '',
--     stock,
--     cost,
--     weight,
--     weight_unit,
--     `current_date`()
-- FROM ads_onlineinventoryupdate_goods_bundle_stock
-- WHERE hive_dt = `current_date`()
--   AND stock IS NOT NULL
--   AND cost IS NOT NULL
-- GROUP BY bundle, bundle_original, stock, cost, weight, weight_unit;
