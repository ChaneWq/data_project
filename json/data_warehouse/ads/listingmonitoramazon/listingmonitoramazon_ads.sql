USE %hive_db_name%;

WITH t_base AS (SELECT
                    t1.shop                   AS shop_name,
                    t1.sku                    AS sku,
                    t1.bundle                 AS bundle,
                    t2.category               AS category,
                    t5.node_path              AS amazon_category,
                    t3.item_id                AS asin,
                    t6.parent_sku             AS parent_asin,
                    t6.status                 AS listing_status,
                    t6.title                  AS title,
                    LENGTH(t6.title)          AS title_characters_count,
                    t8.state                  AS a_plus_status,
                    t9.sku_status             AS fitment_status,
                    t9.sku_processed          AS fitment_count,
                    t9.sku_successful         AS fitment_success_count,
                    t9.sku_error              AS fitment_fail_count,
                    t1.price                  AS price,
                    t10.price                 AS goods_cost,
                    t10.freight               AS freight,
                    t3.quantity               AS online_stock,
                    t11.stock                 AS real_stock,
                    t10.gross_profit          AS profit,
                    t10.gross_profit_rate     AS profit_rate,
                    `if`(t6.status = 8, 0, 1) AS buy_box,
                    0                         AS adv_group_count,
                    NULL                      AS rating,
                    0                         AS review_count,
                    t6.shelf_time             AS listing_date_time,
                    t6.update_time            AS tr_data_time,
                    NULL                      AS tr_record
                FROM (SELECT
                          shop,
                          sku,
                          CONCAT_WS(',',
                                    SORT_ARRAY(
                                            SPLIT(
                                                    IF(bundle NOT LIKE '%=%' AND
                                                       bundle != '',
                                                       CONCAT(bundle, '=1'),
                                                       bundle), ','
                                                ))) AS bundle,
                          price,
                          part_type
                      FROM dwd_goodsmonitor_listing_listing_info
                      WHERE hive_dt = DATE_SUB(`current_date`(), 1)
                        AND publish_platform = 'Amazon'
                      GROUP BY shop, sku, bundle, price, part_type) t1
                         LEFT JOIN
                     (SELECT
                          referencecode,
                          systemproductid,
                          multibrandsystemproductid,
                          category,
                          categorythirdname
                      FROM dwd_goodsmonitor_systemproduct_bundle_detail
                      WHERE hive_dt = DATE_SUB(`current_date`(), 1)
                      GROUP BY referencecode, systemproductid, multibrandsystemproductid, category,
                               categorythirdname) t2
                     ON t1.bundle = t2.referencecode AND t1.part_type = t2.categorythirdname
                         LEFT JOIN
                     (SELECT
                          sku,
                          item_id,
                          quantity
                      FROM ods_pricefix_listing_listing_online
                      WHERE hive_dt = DATE_SUB(`current_date`(), 1)
                        AND platform = 'Amazon') t3
                     ON t1.sku = t3.sku
                         LEFT JOIN
                     (SELECT
                          category_third_name,
                          item_type
                      FROM ods_listingmonitoramazon_listing_t_platform_category_amazon_contrast
                      WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t4
                     ON t4.category_third_name = t2.categorythirdname
                         LEFT JOIN
                     (SELECT
                          node_path,
                          item_type
                      FROM ods_listingmonitoramazon_listing_t_platform_category_amazon
                      WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t5
                     ON t5.item_type = t4.item_type
                         LEFT JOIN
                     (SELECT
                          sku,
                          parent_sku,
                          status,
                          title,
                          shelf_time,
                          update_time
                      FROM ods_listingmonitoramazon_listing_listing_info_amazon
                      WHERE hive_dt = DATE_SUB(`current_date`(), 1)
                      and delete_flag=0) t6
                     ON t1.sku = t6.sku
                         LEFT JOIN
                     (SELECT
                          a_key,
                          sku
                      FROM ods_listingmonitoramazon_listing_amazon_a_plus_association
                      WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t7
                     ON t7.sku = t1.sku
                         LEFT JOIN
                     (SELECT
                          a_key,
                          state
                      FROM ods_listingmonitoramazon_listing_amazon_a_plus
                      WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t8
                     ON t8.a_key = t7.a_key
                         LEFT JOIN
                     (SELECT
                          sku,
                          sku_status,
                          sku_processed,
                          sku_successful,
                          sku_error
                      FROM ods_listingmonitoramazon_listing_amazon_fitment_record
                      WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t9
                     ON t9.sku = t1.sku
                         LEFT JOIN
                     (SELECT
                          referencecode,
                          price,
                          freight,
                          gross_profit,
                          gross_profit_rate
                      FROM ads_goodsmonitor_goods_goods_monitor_statistics
                      WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t10
                     ON t1.bundle = t10.referencecode
                         LEFT JOIN
                     (SELECT
                          shop_sku,
                          stock
                      FROM ods_listingmonitoramazon_listing_listing_inventory_result_all
                      WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t11
                     ON t11.shop_sku = t1.sku),

     t_count_image AS (SELECT
                           t1.sku                                              AS sku,
                           COUNT(`if`(t2.delete_flag = 1, NULL, t2.image_url)) AS image_count

                       FROM (SELECT
                                 sku
                             FROM dwd_goodsmonitor_listing_listing_info
                             WHERE hive_dt = DATE_SUB(`current_date`(), 1)
                             GROUP BY sku) t1
                                LEFT JOIN
                            (SELECT
                                 listing_choose_id,
                                 sku,
                                 image_url,
                                 delete_flag
                             FROM ods_listingmonitoramazon_listing_listing_image
                             WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t2
                            ON t1.sku = t2.sku
                       GROUP BY t1.sku),
     t_five_point_count AS (SELECT
                                t1.sku          AS sku,
                                COUNT(t2.value) AS five_point_count

                            FROM (SELECT
                                      shop,
                                      sku,
                                      bundle
                                  FROM dwd_goodsmonitor_listing_listing_info
                                  WHERE hive_dt = DATE_SUB(`current_date`(), 1)
                                  GROUP BY shop, sku, bundle) t1
                                     LEFT JOIN
                                 (SELECT
                                      sku,
                                      value
                                  FROM ods_listingmonitoramazon_listing_listing_attribute_amazon
                                  WHERE hive_dt = DATE_SUB(`current_date`(), 1)
                                    AND type = 2) t2
                                 ON t1.sku = t2.sku
                            GROUP BY t1.sku),
     t_st_count AS (SELECT
                        t1.sku                            AS sku,
                        SIZE(SPLIT(t2.search_terms, ' ')) AS st_count

                    FROM (SELECT
                              shop,
                              sku,
                              bundle
                          FROM dwd_goodsmonitor_listing_listing_info
                          WHERE hive_dt = DATE_SUB(`current_date`(), 1)
                          GROUP BY shop, sku, bundle) t1
                             LEFT JOIN
                         (SELECT
                              sku,
                              listing_choose_id,
                              search_terms
                          FROM ods_listingmonitoramazon_listing_listing_info_amazon
                          WHERE hive_dt = DATE_SUB(`current_date`(), 1)
                          and delete_flag=0) t2
                         ON t1.sku = t2.sku),
     --     需要计算数量的指标
     t_count AS (SELECT
                     t1.sku              AS sku,
                     t2.image_count      AS image_count,
                     t3.st_count         AS st_count,
                     t4.five_point_count AS five_point_count
                 FROM (SELECT
                           shop,
                           sku,
                           bundle
                       FROM dwd_goodsmonitor_listing_listing_info
                       WHERE hive_dt = DATE_SUB(`current_date`(), 1)
                       GROUP BY shop, sku, bundle) t1
                          LEFT JOIN
                          (SELECT * FROM t_count_image) t2
                          ON t1.sku = t2.sku
                          LEFT JOIN
                          (SELECT * FROM t_st_count) t3
                          ON t1.sku = t3.sku
                          LEFT JOIN
                          (SELECT * FROM t_five_point_count) t4
                          ON t1.sku = t4.sku)


INSERT
OVERWRITE
TABLE
ads_listingmonitoramazon_listing_amazon_listing_monitor
SELECT
    shop_name,
    t1.sku                                       AS sku,
    bundle,
    category,
    CONCAT_WS('|', COLLECT_SET(amazon_category)) AS amazon_category,
    asin,
    parent_asin,
    listing_status,
    title,
    title_characters_count,
    image_count,
    five_point_count,
    `if`(st_count = -1, 0, st_count)             AS st_count,
    a_plus_status,
    fitment_status,
    fitment_count,
    fitment_success_count,
    fitment_fail_count,
    price,
    goods_cost,
    AVG(freight)                                 AS freight,
    online_stock,
    real_stock,
    profit,
    profit_rate,
    buy_box,
    adv_group_count,
    rating,
    review_count,
    listing_date_time,
    tr_data_time,
    tr_record,
    DATE_SUB(`current_date`(), 1)                AS dt
FROM t_base t1
         LEFT JOIN t_count t2
                   ON t1.sku = t2.sku
GROUP BY shop_name, t1.sku, bundle, category,
         asin, parent_asin, listing_status, title, title_characters_count,
         image_count, five_point_count, st_count, a_plus_status, fitment_status,
         fitment_count, fitment_success_count, fitment_fail_count, price, goods_cost,
         online_stock, real_stock, profit, profit_rate, buy_box, adv_group_count,
         rating, review_count, listing_date_time, tr_data_time, tr_record;



INSERT OVERWRITE TABLE ads_listingmonitoramazon_listing_amazon_listing_monitor_tmp
SELECT
    shop_name,
    sku,
    `if`(bundle NOT LIKE '%,%' AND bundle RLIKE '=1$', SPLIT(bundle, '=')[0], bundle) AS bundle,
    category,
    amazon_category,
    asin,
    parent_asin,
    listing_status,
    title,
    title_characters_count,
    image_count,
    five_point_count,
    st_count,
    a_plus_status,
    fitment_status,
    fitment_count,
    fitment_success_count,
    fitment_fail_count,
    price,
    goods_cost,
    freight,
    online_stock,
    real_stock,
    profit,
    profit_rate,
    buy_box,
    adv_group_count,
    rating,
    review_count,
    listing_date_time,
    tr_data_time,
    tr_record
FROM ads_listingmonitoramazon_listing_amazon_listing_monitor
WHERE hive_dt = DATE_SUB(`current_date`(), 1);


















