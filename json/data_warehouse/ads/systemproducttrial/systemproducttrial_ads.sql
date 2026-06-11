USE %hive_db_name%;


-- product_stock表需要更新的数据
WITH t_product_stock_update_base AS (SELECT t1.productstockid AS productstockid,
                                            t1.productid      AS productid,
                                            t1.suppliercode   AS suppliercode,
                                            t1.suppliername   AS suppliername,
                                            t1.price          AS price,
                                            t1.stock          AS stock,
                                            t1.weight         AS weight,
                                            t1.weightunit     AS weightunit,
                                            t1.minorderqty    AS minorderqty,
                                            t1.createman      AS createman,
                                            t1.createdatetime AS createdatetime,
                                            t2.referencecode  AS referencecode
                                     FROM (SELECT *
                                           FROM ods_systemproducttrial_goods_productstock
                                           WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t1
                                              LEFT JOIN
                                          (SELECT referencecode,
                                                  productid,
                                                  masterlc,
                                                  partno
                                           FROM ods_datasync_systemproduct_product
                                           WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t2
                                          ON t1.productid = t2.productid),

     t_product_stock_update AS (SELECT t1.productstockid                                  AS productstockid,
                                       t1.productid                                       AS productid,
                                       t1.suppliercode                                    AS suppliercode,
                                       t1.suppliername                                    AS suppliername,
                                       `if`(t2.price IS NULL, t1.price, t2.price)         AS price,
                                       `if`(t2.inventory IS NULL, t1.stock, t2.inventory) AS stock,
                                       `if`(t2.weight IS NULL, t1.weight, t2.weight)      AS weight,
                                       0                                                  AS weightunit,
                                       t1.minorderqty                                     AS minorderqty,
                                       t1.createman                                       AS createman,
                                       t1.createdatetime                                  AS createdatetime,
                                       'IT'                                               AS trman,
                                       `current_timestamp`()                              AS trdatetime,
                                       `current_timestamp`()                              AS trversion
                                FROM (SELECT * FROM t_product_stock_update_base) t1
                                         LEFT JOIN
                                     (SELECT parts,
                                             inventory,
                                             `if`(price >= 999999, 0, price) AS price,
                                             weight,
                                             supplier_name,
                                             wey
                                      FROM dws_inventorycalculation_bundle_parts_result
                                      WHERE hive_dt = DATE_SUB(`current_date`(), 1)
                                        AND parts IS NOT NULL) t2
                                     ON t1.referencecode = t2.parts AND
                                        (t1.suppliername = t2.supplier_name or t1.suppliername = 'Parts Authority')),

     t_product_stock_insert_base AS (SELECT t1.referencecode AS referencecode,
                                            t1.productid     AS productid,
                                            t1.masterlc      AS masterlc,
                                            t1.partno        AS partno
                                     FROM (SELECT referencecode,
                                                  productid,
                                                  masterlc,
                                                  partno
                                           FROM ods_datasync_systemproduct_product
                                           WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t1
                                              LEFT JOIN
                                          (SELECT productid
                                           FROM ods_systemproducttrial_goods_productstock
                                           WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t2
                                          ON t1.productid = t2.productid
                                     WHERE t2.productid IS NULL),
     -- 匹配lc+partno
     t_product_stock_insert_lc_partno AS (SELECT t1.parts                     AS parts,
                                                 t1.supplier_name             AS supplier_name,
                                                 t1.price                     AS price,
                                                 t1.inventory                 AS inventory,
                                                 t1.weight                    AS weight,
                                                 1                            AS wey,
                                                 SPLIT(t2.lc_part_no, ' ')[0] AS lc,
                                                 t2.part_no                   AS part_no

                                          FROM (SELECT parts,
                                                       MIN(inventory)                      AS inventory,
                                                       MAX(`if`(price >= 99999, 0, price)) AS price,
                                                       MAX(weight)                         AS weight,
                                                       supplier_name,
                                                       wey
                                                FROM dws_inventorycalculation_bundle_parts_result
                                                WHERE hive_dt = DATE_SUB(`current_date`(), 1)

                                                GROUP BY parts, supplier_name, wey) t1
                                                   LEFT JOIN
                                               (SELECT parts,
                                                       lc_part_no,
                                                       part_no
                                                FROM dwd_inventorycalculation_bundle_parts_detail
                                                WHERE hive_dt = DATE_SUB(`current_date`(), 1)
                                                  AND parts IS NOT NULL) t2
                                               ON t1.parts = t2.parts),

-- 匹配供应商编码
     t_product_stock_insert_supplier AS (SELECT t1.referencecode AS parts,
                                                t1.productid     AS productid,
                                                t2.lc            AS masterlc,
                                                t2.part_no       AS partno,
                                                t2.inventory     AS inventory,
                                                t2.price         AS price,
                                                t2.weight        AS weight,
                                                t2.supplier_name AS suppliername,
                                                t2.wey           AS wey,
                                                t3.suppliercode  AS suppliercode
                                         FROM (SELECT referencecode,
                                                      productid,
                                                      masterlc,
                                                      partno
                                               FROM t_product_stock_insert_base) t1
                                                  LEFT JOIN
                                              (SELECT parts,
                                                      inventory,
                                                      lc,
                                                      part_no,
                                                      price,
                                                      weight,
                                                      supplier_name,
                                                      wey
                                               FROM t_product_stock_insert_lc_partno) t2
                                              ON t1.referencecode = t2.parts
                                                  LEFT JOIN
                                              (SELECT suppliername,
                                                      suppliercode
                                               FROM ods_systemproducttrial_goods_supplier
                                               WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t3
                                              ON t2.supplier_name = t3.suppliername),

-- product_stock表需要插入的数据
     t_product_stock_insert AS (SELECT -1                                    AS productstockid,
                                       t1.productid                          AS productid,
                                       t1.suppliercode                       AS suppliercode,
                                       t1.suppliername                       AS suppliername,
                                       `if`(t1.price >= 999999, 0, t1.price) AS price,
                                       t1.inventory                          AS stock,
                                       t1.weight                             AS weight,
                                       0                                     AS weightunit,
                                       CASE
                                           WHEN t1.suppliername = 'Parts Authority'
                                               AND t4.minimumquantity IS NOT NULL
                                               THEN t4.minimumquantity
                                           WHEN t1.suppliername = 'Parts Authority'
                                               AND t5.minimumquantity IS NOT NULL
                                               THEN t5.minimumquantity
                                           ELSE 1 END                        AS minorderqty,
                                       'IT'                                  AS createman,
                                       `current_timestamp`()                 AS createdatetime,
                                       'IT'                                  AS trman,
                                       `current_timestamp`()                 AS trdatetime,
                                       `current_timestamp`()                 AS trversion
                                FROM (SELECT parts,
                                             productid,
                                             inventory,
                                             price,
                                             masterlc,
                                             partno,
                                             weight,
                                             wey,
                                             suppliername,
                                             suppliercode
                                      FROM t_product_stock_insert_supplier
                                         -- 修改测试
--                                       WHERE price != 0
--                                         AND inventory != 0
                                     ) t1
                                         LEFT JOIN

                                     (SELECT suppliername,
                                             masterlc,
                                             partno,
                                             minimumquantity
                                      FROM ods_inventorycalculation_supply_suppliergoods
                                      WHERE hive_dt = DATE_SUB(`current_date`(), 1)
                                        AND suppliername = 'Parts Authority') t4
                                     ON t1.suppliername = t4.suppliername
                                         AND t1.masterlc = t4.masterlc
                                         AND t1.partno = t4.partno
                                         LEFT JOIN
                                     (SELECT suppliername,
                                             masterlc,
                                             partno,
                                             minimumquantity
                                      FROM ods_inventorycalculation_supply_suppliergoods
                                      WHERE hive_dt = DATE_SUB(`current_date`(), 1)
                                        AND suppliername != 'Parts Authority') t5
                                     ON t1.suppliername = t5.suppliername AND t1.partno = t5.partno),
     t_product_stock_all AS (SELECT *
                             FROM t_product_stock_insert
                             UNION ALL
                             SELECT *
                             FROM t_product_stock_update
                             -- EliteAutoBrake供应商 库存数据两条
                             -- (EliteAutoBrake+Parts Authority)
                             union all
                             select productstockid,
                                    productid,
                                    'SU00001'         as suppliercode,
                                    'Parts Authority' as suppliername,
                                    price,
                                    stock,
                                    weight,
                                    weightunit,
                                    minorderqty,
                                    createman,
                                    createdatetime,
                                    trman,
                                    trdatetime,
                                    trversion
                             from t_product_stock_insert
                             where suppliername = 'EliteAutoBrake')
INSERT
OVERWRITE
TABLE
ads_systemproducttrial_goods_productstock_update
SELECT *,
       DATE_SUB(`current_date`(), 1)
FROM t_product_stock_all
where suppliercode is not null;


-- product表需要更新的数据
WITH t_product_stock_all AS (SELECT productid,
                                    stock,
                                    price,
                                    weight
                             FROM ads_systemproducttrial_goods_productstock_update
                             WHERE hive_dt = DATE_SUB(`current_date`(), 1)
                             UNION ALL
                             (SELECT t1.productid AS productid,
                                     t1.stock     AS stock,
                                     t1.price     AS price,
                                     t1.weight    AS weight
                              FROM (SELECT productstockid,
                                           productid,
                                           stock,
                                           price,
                                           weight
                                    FROM ods_systemproducttrial_goods_productstock
                                    WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t1
                                       LEFT JOIN
                                   (SELECT productid,
                                           productstockid,
                                           stock,
                                           price
                                    FROM ads_systemproducttrial_goods_productstock_update
                                    WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t2
                                   ON t1.productstockid = t2.productstockid
                              WHERE t2.productstockid IS NULL)),


     t_product_update AS (SELECT t1.productid,
                                 partcode,
                                 referencecode,
                                 brandid,
                                 subbrandid,
                                 masterlc,
                                 partno,
                                 lc,
                                 title,
                                 `if`(t2.stock IS NOT NULL, t2.stock, t1.stock) AS stock,
                                 `if`(t2.price IS NOT NULL, t2.price, t1.price) AS price,
                                 currency,
                                 descr_cn,
                                 descr_en,
                                 length,
                                 height,
                                 width,
                                 length_package,
                                 height_package,
                                 width_package,
                                 lengthunit,
                                 shipweight,
                                 dimweight,
                                 `if`(t2.weight is not null, t2.weight, t1.weight) AS weight,
                                 weightunit                                     AS weightunit,
                                 mpn,
                                 oem,
                                 upc,
                                 isvalid,
                                 syncstatus,
                                 createman                                      AS createman,
                                 createdatetime,
                                 'IT'                                           AS trman,
                                 `current_timestamp`()                          AS trdatetime,
                                 `current_timestamp`()                          AS trversion
                          FROM (SELECT *
                                FROM ods_datasync_systemproduct_product
                                WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t1
                                   LEFT JOIN
                               (SELECT productid,
                                       SUM(stock) AS stock,
                                       AVG(price) AS price,
                                       AVG(weight) AS weight
                                FROM t_product_stock_all
                                GROUP BY productid) t2
                               ON t1.productid = t2.productid)

INSERT
OVERWRITE
TABLE
ads_systemproducttrial_systemproduct_product_update
SELECT *,
       DATE_SUB(`current_date`(), 1)
FROM t_product_update;



INSERT OVERWRITE TABLE ads_systemproducttrial_systemproduct_product_update_tmp
SELECT productid,
       partcode,
       referencecode,
       brandid,
       subbrandid,
       masterlc,
       partno,
       lc,
       title,
       stock,
       price,
       currency,
       descr_cn,
       descr_en,
       length,
       height,
       width,
       length_package,
       height_package,
       width_package,
       lengthunit,
       shipweight,
       dimweight,
       weight,
       weightunit,
       mpn,
       oem,
       upc,
       isvalid,
       syncstatus,
       createman,
       createdatetime,
       trman,
       trdatetime,
       trversion
FROM ads_systemproducttrial_systemproduct_product_update
WHERE hive_dt = DATE_SUB(`current_date`(), 1);



INSERT OVERWRITE TABLE ads_systemproducttrial_goods_productstock_update_tmp
SELECT productstockid,
       productid,
       suppliercode,
       suppliername,
       price,
       stock,
       weight,
       weightunit,
       minorderqty,
       createman,
       createdatetime,
       trman,
       trdatetime,
       trversion
FROM ads_systemproducttrial_goods_productstock_update
WHERE hive_dt = DATE_SUB(`current_date`(), 1);















