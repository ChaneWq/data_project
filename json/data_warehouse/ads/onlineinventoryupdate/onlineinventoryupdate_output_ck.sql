
ALTER TABLE listing_inventory_result_all_update_ebay DELETE  WHERE dt=toString(today());
ALTER TABLE listing_inventory_result_all_update_amazon DELETE  WHERE dt=toString(today());
ALTER TABLE listing_inventory_result_all_update_walmart DELETE  WHERE dt=toString(today());


INSERT INTO listing_inventory_result_all_update_ebay
WITH t_listing_inventory_result_all AS (SELECT
                                            shop_sku,
                                            CASE
                                                WHEN shop_name = 'PartsGeek-US' THEN 'ar-autoparts1'
                                                WHEN shop_name = 'carpart-sale' THEN 'carpart-sale001'
                                                ELSE shop_name
                                                END AS shop_name,
                                            bundle_new,
                                            online_inventory,
                                            real_stock
                                        FROM listing_inventory_result_all
                                        WHERE dt = toString(today())
                                          AND platform = 'ebay'
                                          AND published_status = '已刊登'
                                          AND bundle_components != ''
                                          AND instr(bundle_components, 'JWLR-') = 0
                                          AND bundle_new != ''
--                                           AND NOT (online_inventory != 0 AND real_stock > 1)
                                          AND NOT (online_inventory = 0 AND real_stock = 0)
                                          AND (
                                                (online_inventory = 0 AND real_stock > 1)
                                                OR
                                                (online_inventory > 0 AND real_stock < 2)
                                                OR
                                                bundle_components
                                                    IN
                                                (SELECT bundle FROM listing_inventory_result_all_update_black_list)
                                            )
                                          AND shop_sku NOT IN
                                              (SELECT
                                                   sku
                                               FROM listing_inventory_result_all_update_white_list)),
     t_shop_name AS (SELECT
                         `if`(t1.platform_name = 'ebay', t2.ebay_shop_name, t1.shop_name) AS shop_name,
                         t1.shop_name_alias                                               AS shop_name_alias,
                         t1.max_online_stock                                              AS max_online_stock
                     FROM (SELECT
                               shop_name,
                               platform_name,
                               max_online_stock,
                               shop_name_alias
                           FROM t_platform_shop_mysql) t1
                              LEFT JOIN
                          (SELECT
                               ebay_shop_name,
                               goods_shop_name
                           FROM ztxt_platform_shop_contrast) t2
                          ON t1.shop_name = t2.goods_shop_name
                     GROUP BY t1.shop_name_alias, t2.ebay_shop_name, t2.goods_shop_name,
                              t1.platform_name, t2.ebay_shop_name, t1.shop_name, t1.max_online_stock),
     t_result AS (SELECT
                      t1.shop_sku                                    AS sku,
                      t1.shop_name                                   AS shop_name,
                      t1.bundle_new                                  AS bundle_new,
                      t1.online_inventory                            AS online_inventory,
                      t1.real_stock                                  AS real_stock,
                      t2.max_online_stock                            AS max_online_stock,
                      if(t3.bundle = '', -1, t3.stock_update_amount) AS stock_update_amount_black_list,
                      if(t3.bundle = '', 'none', t3.remark)          AS remark
                  FROM (SELECT
                            shop_sku,
                            shop_name,
                            bundle_new,
                            online_inventory,
                            real_stock
                        FROM t_listing_inventory_result_all) t1
                           LEFT JOIN
                       (SELECT
                            shop_name,
                            max_online_stock,
                            shop_name_alias
                        FROM t_shop_name) t2
                       ON t1.shop_name = t2.shop_name
                           LEFT JOIN
                       (SELECT
                            bundle,
                            stock_update_amount,
                            remark
                        FROM listing_inventory_result_all_update_black_list) t3
                       ON t1.bundle_new = t3.bundle),
     t_update AS (SELECT
                      shop_name,
                      sku,
                      CASE
                          WHEN stock_update_amount_black_list != -1 AND remark = '恢复'
                              THEN stock_update_amount_black_list
                          WHEN stock_update_amount_black_list != -1 AND remark = '隐藏'
                              THEN 0
                          WHEN stock_update_amount_black_list = -1 AND
                               online_inventory = 0 AND real_stock > 1 AND real_stock >= max_online_stock
                              THEN max_online_stock
                          WHEN stock_update_amount_black_list = -1 AND
                               online_inventory = 0 AND real_stock > 1 AND real_stock < max_online_stock
                              THEN real_stock
                          WHEN stock_update_amount_black_list = -1 AND
                               online_inventory != 0 AND real_stock = 0
                              THEN 0
                          ELSE 0
                          END AS stock,
                      ''      AS price,
                      today() AS dt
                  FROM t_result
                  WHERE remark = 'none'
                     OR (remark IN ('恢复', '隐藏') AND online_inventory != stock_update_amount_black_list))

SELECT *
FROM t_update
GROUP BY sku, shop_name, stock, price, dt;


INSERT INTO listing_inventory_result_all_update_amazon
WITH t_listing_inventory_result_all AS (SELECT
                                            shop_sku,
                                            CASE
                                                WHEN shop_name = 'PartsGeek-US' THEN 'ar-autoparts1'
                                                WHEN shop_name = 'carpart-sale' THEN 'carpart-sale001'
                                                ELSE shop_name
                                                END AS shop_name,
                                            bundle_new,
                                            online_inventory,
                                            real_stock
                                        FROM listing_inventory_result_all
                                        WHERE dt = toString(today())
                                          AND platform = 'Amazon'
                                          AND published_status = '已刊登'
                                          AND bundle_components != ''
                                          AND instr(bundle_components, 'JWLR-') = 0
                                          AND bundle_new != ''
--                                           AND NOT (online_inventory != 0 AND real_stock > 1)
                                          AND NOT (online_inventory = 0 AND real_stock = 0)
                                          AND (
                                                (online_inventory = 0 AND real_stock > 1)
                                                OR
                                                (online_inventory > 0 AND real_stock < 2)
                                                OR
                                                bundle_components
                                                    IN
                                                (SELECT bundle FROM listing_inventory_result_all_update_black_list)
                                            )
                                          AND shop_sku NOT IN
                                              (SELECT
                                                   sku
                                               FROM listing_inventory_result_all_update_white_list)),
     t_shop_name AS (SELECT
                         `if`(t1.platform_name = 'ebay', t2.ebay_shop_name, t1.shop_name) AS shop_name,
                         t1.shop_name_alias                                               AS shop_name_alias,
                         t1.max_online_stock                                              AS max_online_stock
                     FROM (SELECT
                               shop_name,
                               platform_name,
                               max_online_stock,
                               shop_name_alias
                           FROM t_platform_shop_mysql) t1
                              LEFT JOIN
                          (SELECT
                               ebay_shop_name,
                               goods_shop_name
                           FROM ztxt_platform_shop_contrast) t2
                          ON t1.shop_name = t2.goods_shop_name
                     GROUP BY t1.shop_name_alias, t2.ebay_shop_name, t2.goods_shop_name,
                              t1.platform_name, t2.ebay_shop_name, t1.shop_name, t1.max_online_stock),
     t_result AS (SELECT
                      t1.shop_sku                                    AS sku,
                      t1.shop_name                                   AS shop_name,
                      t1.bundle_new                                  AS bundle_new,
                      t1.online_inventory                            AS online_inventory,
                      t1.real_stock                                  AS real_stock,
                      t2.max_online_stock                            AS max_online_stock,
                      if(t3.bundle = '', -1, t3.stock_update_amount) AS stock_update_amount_black_list,
                      if(t3.bundle = '', 'none', t3.remark)          AS remark
                  FROM (SELECT
                            shop_sku,
                            shop_name,
                            bundle_new,
                            online_inventory,
                            real_stock
                        FROM t_listing_inventory_result_all) t1
                           LEFT JOIN
                       (SELECT
                            shop_name,
                            max_online_stock,
                            shop_name_alias
                        FROM t_shop_name) t2
                       ON t1.shop_name = t2.shop_name
                           LEFT JOIN
                       (SELECT
                            bundle,
                            stock_update_amount,
                            remark
                        FROM listing_inventory_result_all_update_black_list) t3
                       ON t1.bundle_new = t3.bundle),
     t_update AS (SELECT
                      shop_name,
                      sku,
                      CASE
                          WHEN stock_update_amount_black_list != -1 AND remark = '恢复'
                              THEN stock_update_amount_black_list
                          WHEN stock_update_amount_black_list != -1 AND remark = '隐藏'
                              THEN 0
                          WHEN stock_update_amount_black_list = -1 AND
                               online_inventory = 0 AND real_stock > 1 AND real_stock >= max_online_stock
                              THEN max_online_stock
                          WHEN stock_update_amount_black_list = -1 AND
                               online_inventory = 0 AND real_stock > 1 AND real_stock < max_online_stock
                              THEN real_stock
                          WHEN stock_update_amount_black_list = -1 AND
                               online_inventory != 0 AND real_stock = 0
                              THEN 0
                          ELSE 0
                          END AS stock,
                      ''      AS price,
                      today() AS dt
                  FROM t_result
                  WHERE remark = 'none'
                     OR (remark IN ('恢复', '隐藏') AND online_inventory != stock_update_amount_black_list))

SELECT
    shop_name,
    sku,
    price,
    ''    AS minimum,
    ''    AS maximum,
    stock AS quantity,
    2     AS handling_time,
    ''    AS fulfillment_channel,
    dt    AS dt


FROM t_update
GROUP BY sku, shop_name, stock, price, dt;

TRUNCATE TABLE listing_inventory_result_all_update_walmart;
INSERT INTO listing_inventory_result_all_update_walmart
WITH t_listing_inventory_result_all AS (SELECT
                                            shop_sku,
                                            CASE
                                                WHEN shop_name = 'PartsGeek-US' THEN 'ar-autoparts1'
                                                WHEN shop_name = 'carpart-sale' THEN 'carpart-sale001'
                                                ELSE shop_name
                                                END AS shop_name,
                                            bundle_new,
                                            online_inventory,
                                            real_stock
                                        FROM listing_inventory_result_all
                                        WHERE dt = toString(today())
                                          AND platform = 'walmart'
                                          AND published_status = '已刊登'
                                          AND bundle_components != ''
                                          AND instr(bundle_components, 'JWLR-') = 0
                                          AND bundle_new != ''
--                                           AND NOT (online_inventory != 0 AND real_stock > 1)
                                          AND NOT (online_inventory = 0 AND real_stock = 0)
                                          AND (
                                                (online_inventory = 0 AND real_stock > 1)
                                                OR
                                                (online_inventory > 0 AND real_stock < 2)
                                                OR
                                                bundle_components
                                                    IN
                                                (SELECT bundle FROM listing_inventory_result_all_update_black_list)
                                            )
                                          AND shop_sku NOT IN
                                              (SELECT
                                                   sku
                                               FROM listing_inventory_result_all_update_white_list)),
     t_shop_name AS (SELECT
                         `if`(t1.platform_name = 'ebay', t2.ebay_shop_name, t1.shop_name) AS shop_name,
                         t1.shop_name_alias                                               AS shop_name_alias,
                         t1.max_online_stock                                              AS max_online_stock
                     FROM (SELECT
                               shop_name,
                               platform_name,
                               max_online_stock,
                               shop_name_alias
                           FROM t_platform_shop_mysql) t1
                              LEFT JOIN
                          (SELECT
                               ebay_shop_name,
                               goods_shop_name
                           FROM ztxt_platform_shop_contrast) t2
                          ON t1.shop_name = t2.goods_shop_name
                     GROUP BY t1.shop_name_alias, t2.ebay_shop_name, t2.goods_shop_name,
                              t1.platform_name, t2.ebay_shop_name, t1.shop_name, t1.max_online_stock),
     t_result AS (SELECT
                      t1.shop_sku                                    AS sku,
                      t1.shop_name                                   AS shop_name,
                      t1.bundle_new                                  AS bundle_new,
                      t1.online_inventory                            AS online_inventory,
                      t1.real_stock                                  AS real_stock,
                      t2.max_online_stock                            AS max_online_stock,
                      if(t3.bundle = '', -1, t3.stock_update_amount) AS stock_update_amount_black_list,
                      if(t3.bundle = '', 'none', t3.remark)          AS remark
                  FROM (SELECT
                            shop_sku,
                            shop_name,
                            bundle_new,
                            online_inventory,
                            real_stock
                        FROM t_listing_inventory_result_all) t1
                           LEFT JOIN
                       (SELECT
                            shop_name,
                            max_online_stock,
                            shop_name_alias
                        FROM t_shop_name) t2
                       ON t1.shop_name = t2.shop_name
                           LEFT JOIN
                       (SELECT
                            bundle,
                            stock_update_amount,
                            remark
                        FROM listing_inventory_result_all_update_black_list) t3
                       ON t1.bundle_new = t3.bundle),
     t_update AS (SELECT
                      shop_name,
                      sku,
                      CASE
                          WHEN stock_update_amount_black_list != -1 AND remark = '恢复'
                              THEN stock_update_amount_black_list
                          WHEN stock_update_amount_black_list != -1 AND remark = '隐藏'
                              THEN 0
                          WHEN stock_update_amount_black_list = -1 AND
                               online_inventory = 0 AND real_stock > 1 AND real_stock >= max_online_stock
                              THEN max_online_stock
                          WHEN stock_update_amount_black_list = -1 AND
                               online_inventory = 0 AND real_stock > 1 AND real_stock < max_online_stock
                              THEN real_stock
                          WHEN stock_update_amount_black_list = -1 AND
                               online_inventory != 0 AND real_stock = 0
                              THEN 0
                          ELSE 0
                          END AS stock,
                      ''      AS price,
                      today() AS dt
                  FROM t_result
                  WHERE remark = 'none'
                     OR (remark IN ('恢复', '隐藏') AND online_inventory != stock_update_amount_black_list))

SELECT

    sku,
    stock            AS new_quantity,
    'FC-10001095113' AS fulfillment,
    dt
FROM t_update
GROUP BY sku, shop_name, stock, price, dt;
