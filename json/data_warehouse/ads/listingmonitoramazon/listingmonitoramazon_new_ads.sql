USE %hive_db_name%;

WITH t_ods_zt_listing_info_amazon_exp as (SELECT listing_id,
                                                 regexp_replace(REGEXP_REPLACE(
                                                                        REGEXP_REPLACE(small_sales_rankings, '^\\[', ''),
                                                                        '\\]$', ''),
                                                                '\\}\\,\\{',
                                                                '\\}\\|\\{')    AS trimmed_small_sales_rankings,
                                                 sales_rank1,
                                                 sales_rank_cate1,
                                                 buy_box_winner,
                                                 ROW_NUMBER() OVER (PARTITION BY listing_id
                                                     ORDER BY create_time DESC) AS rn
                                          FROM ods_zt_listing_info_amazon_exp
                                          where hive_dt = DATE_SUB(`current_date`(), 1)),
     explode_json as (select listing_id,
                             trimmed_small_sales_rankings,
                             s.i,
                             sales_rank1,
                             sales_rank_cate1,
                             buy_box_winner
                      from t_ods_zt_listing_info_amazon_exp lateral view explode(split(trimmed_small_sales_rankings, '\\|')) s as i
                      where rn = 1),
     get_rank as (select listing_id,
                         get_json_object(i, '$.rank')               as small_sales_rankings,
                         get_json_object(i, '$.productCategoryId')  as productCategoryId,
                         get_json_object(i, '$.nodePath')           as nodePath,
                         sales_rank1,
                         sales_rank_cate1,
                         buy_box_winner,
                         ROW_NUMBER() OVER (PARTITION BY listing_id
                             ORDER BY get_json_object(i, '$.rank')) AS rn
                  from explode_json),
     get_ranked as (select listing_id,
                           small_sales_rankings,
                           productCategoryId,
                           nodePath,
                           sales_rank1,
                           sales_rank_cate1,
                           buy_box_winner,
                           ROW_NUMBER() OVER (PARTITION BY listing_id
                               ORDER BY cast(small_sales_rankings as int)) AS rn
                    from get_rank),
     get_rank_result as (select listing_id,
                                concat_ws(',',
                                          COLLECT_LIST(concat_ws(':', small_sales_rankings, nodePath))) as small_sales_rankings,
--        productCategoryId as `小类ID`,
--                                 nodePath as `小类名称`,
                                sales_rank1,

                                sales_rank_cate1,
                                buy_box_winner
                         from get_ranked
                         group by listing_id, sales_rank1, sales_rank_cate1,
                                  buy_box_winner),
     t_base AS (SELECT t1.shop                  AS shop_name,
                       t1.sku                   AS sku,
                       t1.bundle                AS bundle,
                       t2.category              AS category,
                       t5.node_path             AS amazon_category,
                       t3.item_id               AS asin,
                       t6.parent_sku            AS parent_asin,
                       t6.status                AS listing_status,
                       t6.title                 AS title,
                       LENGTH(t6.title)         AS title_characters_count,
                       t8.state                 AS a_plus_status,
                       t9.sku_status            AS fitment_status,
                       t9.sku_processed         AS fitment_count,
                       t9.sku_successful        AS fitment_success_count,
                       t9.sku_error             AS fitment_fail_count,
                       t1.price                 AS price,
                       t10.price                AS goods_cost,
                       t10.freight              AS freight,
                       t3.quantity              AS online_stock,
                       t11.stock                AS real_stock,
                       t10.gross_profit         AS profit,
                       t10.gross_profit_rate    AS profit_rate,
--                        `if`(t6.status = 8, 0, 1) AS buy_box,
                       t12.buy_box_winner       AS buy_box,
                       0                        AS adv_group_count,
                       NULL                     AS rating,
                       0                        AS review_count,
                       t6.shelf_time            AS listing_date_time,
                       t6.update_time           AS tr_data_time,
                       NULL                     AS tr_record,
--                        t12.listing_id,
                       t12.small_sales_rankings as small_sales_rankings,
--                        t12.nodePath             as nodePath,
                       t12.sales_rank1          as sales_rank1,
                       t12.sales_rank_cate1     as sales_rank_cate1
                FROM (SELECT shop,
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
                     (SELECT referencecode,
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
                     (SELECT sku,
                             item_id,
                             quantity
                      FROM ods_pricefix_listing_listing_online
                      WHERE hive_dt = DATE_SUB(`current_date`(), 1)
                        AND platform = 'Amazon') t3
                     ON t1.sku = t3.sku
                         LEFT JOIN
                     (SELECT category_third_name,
                             item_type
                      FROM ods_listingmonitoramazon_listing_t_platform_category_amazon_contrast
                      WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t4
                     ON t4.category_third_name = t2.categorythirdname
                         LEFT JOIN
                     (SELECT node_path,
                             item_type
                      FROM ods_listingmonitoramazon_listing_t_platform_category_amazon
                      WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t5
                     ON t5.item_type = t4.item_type
                         LEFT JOIN
                     (SELECT id,
                             sku,
                             parent_sku,
                             status,
                             title,
                             shelf_time,
                             update_time
                      FROM ods_listingmonitoramazon_listing_listing_info_amazon
                      WHERE hive_dt = DATE_SUB(`current_date`(), 1)
                        and delete_flag = 0) t6
                     ON t1.sku = t6.sku
                         LEFT JOIN
                     (select *
                      from (SELECT a_key,
                                   sku,
                                   row_number() over (partition by sku order by update_time desc) rn
                            FROM ods_listingmonitoramazon_listing_amazon_a_plus_association
                            WHERE hive_dt = DATE_SUB(`current_date`(), 1)) a
                      where rn = 1) t7
                     ON t7.sku = t1.sku
                         LEFT JOIN
                     (SELECT a_key,
                             state
                      FROM ods_listingmonitoramazon_listing_amazon_a_plus
                      WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t8
                     ON t8.a_key = t7.a_key
                         LEFT JOIN
                     (select *
                      from (SELECT sku,
                                   sku_status,
                                   sku_processed,
                                   sku_successful,
                                   sku_error,
                                   row_number() over (partition by sku order by update_time desc) rn
                            FROM ods_listingmonitoramazon_listing_amazon_fitment_record
                            WHERE hive_dt = DATE_SUB(`current_date`(), 1)) a
                      where rn = 1) t9
                     ON t9.sku = t1.sku
                         LEFT JOIN
                     (SELECT referencecode,
                             price,
                             freight,
                             gross_profit,
                             gross_profit_rate
                      FROM ads_goodsmonitor_goods_goods_monitor_statistics
                      WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t10
                     ON t1.bundle = t10.referencecode
                         LEFT JOIN
                     (SELECT shop_sku,
                             stock
                      FROM ods_listingmonitoramazon_listing_listing_inventory_result_all
                      WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t11
                     ON t11.shop_sku = t1.sku
                         left join (select listing_id,
                                           `if`(small_sales_rankings = ',', null, small_sales_rankings) as small_sales_rankings,
--                                            nodePath,
                                           sales_rank1,
                                           sales_rank_cate1,
                                           buy_box_winner
                                    from get_rank_result) t12
                                   on t6.id = t12.listing_id
--                 where t12.listing_id is not null
                group by t1.shop, t1.sku, t1.bundle, t2.category, t5.node_path, t3.item_id, t6.parent_sku, t6.status,
                         t6.title, LENGTH(t6.title), t8.state, t9.sku_status, t9.sku_processed, t9.sku_successful,
                         t9.sku_error, t1.price, t10.price, t10.freight, t3.quantity, t11.stock, t10.gross_profit,
                         t10.gross_profit_rate, t12.buy_box_winner, 0, NULL, 0, t6.shelf_time, t6.update_time, NULL,
                         t12.small_sales_rankings, t12.sales_rank1, t12.sales_rank_cate1),
     t_count_image AS (SELECT t1.sku                                              AS sku,
                              COUNT(`if`(t2.delete_flag = 1, NULL, t2.image_url)) AS image_count

                       FROM (SELECT sku
                             FROM dwd_goodsmonitor_listing_listing_info
                             WHERE hive_dt = DATE_SUB(`current_date`(), 1)
                             GROUP BY sku) t1
                                LEFT JOIN
                            (SELECT listing_choose_id,
                                    sku,
                                    image_url,
                                    delete_flag
                             FROM ods_listingmonitoramazon_listing_listing_image
                             WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t2
                            ON t1.sku = t2.sku
                       GROUP BY t1.sku),
     t_five_point_count AS (SELECT t1.sku          AS sku,
                                   COUNT(t2.value) AS five_point_count

                            FROM (SELECT shop,
                                         sku,
                                         bundle
                                  FROM dwd_goodsmonitor_listing_listing_info
                                  WHERE hive_dt = DATE_SUB(`current_date`(), 1)
                                  GROUP BY shop, sku, bundle) t1
                                     LEFT JOIN
                                 (SELECT sku,
                                         value
                                  FROM ods_listingmonitoramazon_listing_listing_attribute_amazon
                                  WHERE hive_dt = DATE_SUB(`current_date`(), 1)
                                    AND type = 2) t2
                                 ON t1.sku = t2.sku
                            GROUP BY t1.sku),
     t_st_count AS (SELECT t1.sku                            AS sku,
                           SIZE(SPLIT(t2.search_terms, ' ')) AS st_count

                    FROM (SELECT shop,
                                 sku,
                                 bundle
                          FROM dwd_goodsmonitor_listing_listing_info
                          WHERE hive_dt = DATE_SUB(`current_date`(), 1)
                          GROUP BY shop, sku, bundle) t1
                             LEFT JOIN
                         (SELECT sku,
                                 listing_choose_id,
                                 search_terms
                          FROM ods_listingmonitoramazon_listing_listing_info_amazon
                          WHERE hive_dt = DATE_SUB(`current_date`(), 1)
                            and delete_flag = 0) t2
                         ON t1.sku = t2.sku),
     --     需要计算数量的指标
     t_count AS (SELECT t1.sku              AS sku,
                        t2.image_count      AS image_count,
                        t3.st_count         AS st_count,
                        t4.five_point_count AS five_point_count
                 FROM (SELECT shop,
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
ads_listingmonitoramazon_listing_amazon_listing_monitor_new
SELECT shop_name,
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
       small_sales_rankings,
--        nodePath,
       sales_rank1,
       sales_rank_cate1,
       DATE_SUB(`current_date`(), 1)                AS dt

FROM t_base t1
         LEFT JOIN t_count t2
                   ON t1.sku = t2.sku
GROUP BY shop_name, t1.sku, bundle, category, asin, parent_asin, listing_status, title, title_characters_count,
         image_count, five_point_count, `if`(st_count = -1, 0, st_count), a_plus_status, fitment_status, fitment_count,
         fitment_success_count, fitment_fail_count, price, goods_cost, online_stock, real_stock, profit, profit_rate,
         buy_box, adv_group_count, rating, review_count, listing_date_time, tr_data_time, tr_record,
         small_sales_rankings, sales_rank1, sales_rank_cate1;



INSERT OVERWRITE TABLE ads_listingmonitoramazon_listing_amazon_listing_monitor_new_tmp
SELECT shop_name,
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
       tr_record,
       small_sales_rankings,
--        nodePath,
       sales_rank1,
       sales_rank_cate1
FROM ads_listingmonitoramazon_listing_amazon_listing_monitor_new
WHERE hive_dt = DATE_SUB(`current_date`(), 1);