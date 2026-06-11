USE %hive_db_name%;

WITH t_bundle_parts_tmp AS (SELECT
                                bundle
                            FROM (SELECT
                                      referencecode AS bundle
                                  FROM dwd_goodsmonitor_systemproduct_bundle_detail
                                  WHERE hive_dt = DATE_SUB(`current_date`(), 1)
                                  UNION
                                  SELECT
                                      bundle_components AS bundle
                                  FROM ods_listingmonitoramazon_listing_listing_inventory_result_all
                                  WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t1
                            GROUP BY bundle),
     t_bundle_parts AS (SELECT
                            SPLIT(part, '=')[0] AS bundle_parts
                        FROM (SELECT
                                  part
                              FROM t_bundle_parts_tmp
                                       LATERAL VIEW EXPLODE(SPLIT(bundle, ',')) ex_col AS part
                              GROUP BY part) t1),

     t_part_lc_part_no AS (SELECT
                               t1.bundle_parts      AS bundle_parts,
                               t2.sku_on_supply     AS lc_part_no,
                               t2.part_no           AS part_no,
                               t2.ops_supplier_code AS ops_supplier_code,
                               t3.suppliername      AS suppliername,
                               t2.type              AS type
                           FROM (SELECT bundle_parts FROM t_bundle_parts) t1
                                    LEFT JOIN
                                (SELECT
                                     sku_on_supply,
                                     sku_on_bundle,
                                     ops_supplier_code,
                                     lc,
                                     part_no,
                                     type
                                 FROM ods_inventorycalculation_supply_sku_match_code
                                 WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t2
                                ON UPPER(t1.bundle_parts) = UPPER(t2.sku_on_bundle)
                                    LEFT JOIN
                                (SELECT
                                     suppliercode,
                                     suppliername
                                 FROM ods_inventorycalculation_supply_supplier
                                 WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t3
                                ON t2.ops_supplier_code = t3.suppliercode),
     t_supplier_goods_pa AS (SELECT
                                 t1.bundle_parts                          AS bundle_parts,
                                 t1.lc_part_no                            AS lc_part_no,
                                 t1.part_no                               AS part_no,
                                 'SU0002'                                 AS ops_supplier_code,
                                 'Parts Authority'                        AS supplier_name,
                                 `if`(t2.price IS NULL, 999999, t2.price) AS price,
                                 `if`(t2.stock IS NULL, 0, t2.stock)      AS stock
                             FROM (SELECT
                                       bundle_parts,
                                       lc_part_no,
                                       part_no
                                   FROM t_part_lc_part_no
                                   WHERE type = 2) t1
                                      LEFT JOIN
                                  (SELECT
                                       CONCAT(line, ' ', part)    AS lc_part_no,
                                       cost + core_price          AS price,
                                       super_stock - vendor_stock AS stock

                                   FROM ods_inventorycalculation_supply_supply_stock_pa
                                   WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t2
                                  ON UPPER(t1.lc_part_no) = UPPER(t2.lc_part_no)),
     t_supplier_goods_jinbo AS (SELECT
                                    t1.sku_on_bundle                          AS bundle_parts,
                                    t2.product_code                           AS lc_part_no,
                                    t2.product_code                           AS part_no,
                                    'SU0061'                                  AS ops_supplier_code,
                                    'BROSCONE SHOCKS'                         AS supplier_name,
                                    `if`(t3.price IS NULL, t4.cost, t3.price) AS price,
                                    t2.usa_west_stock                         AS stock

                                FROM (SELECT
                                          product_code,
                                          usa_west_stock,
                                          guantong_stock
                                      FROM ods_inventorycalculation_supply_supply_stock_jinbo
                                      WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t2
                                         LEFT JOIN
                                     (SELECT
                                          sku_on_supply,
                                          sku_on_bundle
                                      FROM ods_inventorycalculation_supply_sku_match_code
                                      WHERE hive_dt = DATE_SUB(`current_date`(), 1)
                                        AND type = 3) t1
                                     ON UPPER(t1.sku_on_supply) = UPPER(t2.product_code)
                                         LEFT JOIN
                                     (SELECT
                                          part_number,
                                          price
                                      FROM ods_inventorycalculation_supply_supply_config_price
                                      WHERE hive_dt = DATE_SUB(`current_date`(), 1)
                                        AND type = 3) t3
                                     ON UPPER(t2.product_code) = UPPER(t3.part_number)
                                         LEFT JOIN
                                     (SELECT
                                          partno,
                                          remnantinventory,
                                          CASE
                                              WHEN wey = 0 THEN 'KG'
                                              WHEN wey = 1 THEN 'LB'
                                              END            AS wey,
                                          (costprice + core) AS COST
                                      FROM ods_inventorycalculation_supply_suppliergoods
                                      WHERE hive_dt = DATE_SUB(`current_date`(), 1)
                                        AND suppliercode = 'SU0061') t4
                                     ON UPPER(t2.product_code) = UPPER(t4.partno)),
     t_supplier_goods_batu AS (SELECT
                                   t1.sku_on_bundle                           AS bundle_parts,
                                   t2.lc_part_no                              AS lc_part_no,
                                   t2.lc_part_no                              AS part_no,
                                   'SU0005'                                   AS ops_supplier_code,
                                   '上海佰途'                                 AS supplier_name,
                                   `if`(t3.price IS NULL, t4.price, t3.price) AS price,
                                   `if`(t2.stock IS NULL, t4.stock, t2.stock) AS stock
                               FROM (SELECT
                                         lc_part_no,
                                         SUM(stock) AS stock
                                     FROM (SELECT
                                               product_code                      AS lc_part_no,
                                               (usa_west_stock + guantong_stock) AS stock
                                           FROM ods_inventorycalculation_supply_supply_stock_batu_usa
                                           WHERE hive_dt = DATE_SUB(`current_date`(), 1)
                                           UNION ALL
                                           SELECT
                                               part_number AS lc_part_no,
                                               qyt         AS stock
                                           FROM ods_inventorycalculation_supply_supply_stock_batu_gsp
                                           WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t_batu
                                     GROUP BY lc_part_no) t2
                                        LEFT JOIN
                                    (SELECT
                                         sku_on_supply,
                                         sku_on_bundle
                                     FROM ods_inventorycalculation_supply_sku_match_code
                                     WHERE hive_dt = DATE_SUB(`current_date`(), 1)
                                       AND type = 1) t1
                                    ON UPPER(t1.sku_on_supply) = UPPER(t2.lc_part_no)
                                        LEFT JOIN
                                    (SELECT
                                         part_number,
                                         price
                                     FROM ods_inventorycalculation_supply_supply_config_price
                                     WHERE hive_dt = DATE_SUB(`current_date`(), 1)
                                       AND type = 1) t3
                                    ON UPPER(t2.lc_part_no) = UPPER(t3.part_number)
                                        LEFT JOIN
                                    (SELECT
                                         partno,
                                         CASE
                                             WHEN wey = 0 THEN 'KG'
                                             WHEN wey = 1 THEN 'LB'
                                             END            AS wey,
                                         (costprice + core) AS price,
                                         remnantinventory   AS stock
                                     FROM ods_inventorycalculation_supply_suppliergoods
                                     WHERE hive_dt = DATE_SUB(`current_date`(), 1)
                                       AND suppliercode = 'SU0005') t4
                                    ON UPPER(t2.lc_part_no) = UPPER(t4.partno)),
     -- mrm
     t_supplier_goods_mrm AS (SELECT
                                  UPPER(t1.reference_code) AS bundle_parts,
                                  UPPER(t1.lc_part_no)     AS lc_part_no,
                                  UPPER(t1.part_no)        AS part_no,
                                  'SU0063'                 AS ops_supplier_code,
                                  t1.supply_name           AS supplier_name,
                                  t1.inventory             AS stock,
                                  t1.price                 AS price

                              FROM (SELECT
                                        reference_code,
                                        supply_name,
                                        CONCAT(lc, ' ', part_no) AS lc_part_no,
                                        inventory,
                                        lc,
                                        part_no,
                                        price
                                    FROM ods_inventorycalculation_supply_supply_stock_mrm
                                    WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t1),
     t_supplier_goods_self AS (SELECT
                                   t1.part_no        AS bundle_parts,
                                   ''                AS lc_part_no,
                                   ''                AS part_no,
                                   ops_supplier_code AS ops_supplier_code,
                                   t1.supply_name    AS supplier_name,
                                   0                 AS price,
                                   t1.stock          AS stock
                               FROM (SELECT
                                         supply_name,
                                         '自营' AS ops_supplier_code,
                                         part_no,
                                         stock
                                     FROM ods_inventorycalculation_supply_supply_stock_self
                                     WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t1),
     t_supplier_goods_all AS (SELECT
                                  bundle_parts,
                                  lc_part_no,
                                  part_no,
                                  ops_supplier_code,
                                  supplier_name,
                                  price,
                                  stock
                              FROM t_supplier_goods_pa
                              UNION ALL
                              SELECT
                                  bundle_parts,
                                  lc_part_no,
                                  part_no,
                                  ops_supplier_code,
                                  supplier_name,
                                  `if`(price IS NULL, 999999, price) AS price,
                                  `if`(stock IS NULL, 999999, stock) AS stock
                              FROM t_supplier_goods_jinbo
                              UNION ALL
                              SELECT
                                  bundle_parts,
                                  lc_part_no,
                                  part_no,
                                  ops_supplier_code,
                                  supplier_name,
                                  `if`(price IS NULL, 999999, price) AS price,
                                  `if`(stock IS NULL, 999999, stock) AS stock
                              FROM t_supplier_goods_batu
                              UNION ALL
                              SELECT
                                  bundle_parts,
                                  lc_part_no,
                                  part_no,
                                  ops_supplier_code,
                                  supplier_name,
                                  `if`(price IS NULL, 999999, price) AS price,
                                  `if`(stock IS NULL, 999999, stock) AS stock
                              FROM t_supplier_goods_mrm
                              UNION
                              SELECT
                                  bundle_parts,
                                  lc_part_no,
                                  part_no,
                                  ops_supplier_code,
                                  supplier_name,
                                  `if`(price IS NULL, 999999, price) AS price,
                                  `if`(stock IS NULL, 999999, stock) AS stock
                              FROM t_supplier_goods_self)


INSERT
OVERWRITE
TABLE
dwd_inventorycalculation_bundle_parts_detail
SELECT
    TRIM(bundle_parts)            AS part,
    TRIM(lc_part_no)              AS lc_part_no,
    TRIM(part_no)                 AS part_no,
    ops_supplier_code             AS ops_supplier_code,
    supplier_name                 AS suppliername,
    stock                         AS stock,
    price                         AS price,
    DATE_SUB(`current_date`(), 1) AS dt
FROM t_supplier_goods_all;


