USE %hive_db_name%;

WITH t_dws_init AS (SELECT t1.parts                                                                       AS parts,
                           t1.supplier_code                                                               AS supplier_code,
                           t1.supplier_name                                                               AS supplier_name,
                           t1.inventory                                                                   AS inventory,
                           `if`(t1.price IS NULL OR t1.price = 0 OR t1.price >= 9999, t7.price, t1.price) AS price,
                           `if`(t2.weight IS NULL OR t2.weight = 0 OR t2.weight >= 9999,
                                `if`(t3.weight IS NULL OR t3.weight = 0 OR t3.weight >= 9999,
                                     `if`(t4.weight IS NULL OR t4.weight = 0 OR t4.weight >= 9999,
                                          `if`(t5.weight IS NULL OR t5.weight = 0 OR t5.weight >= 9999,
                                               `if`(t6.weight IS NULL OR t6.weight = 0 OR t6.weight >= 9999,
                                                    t7.weight,
                                                    t6.weight),
                                               t5.weight),
                                          t4.weight),
                                     t3.weight),
                                t2.weight)                                                                AS weight,
                           `if`(t2.weight IS NULL OR t2.weight = 0 OR t2.weight >= 9999,
                                `if`(t3.weight IS NULL OR t3.weight = 0 OR t3.weight >= 9999,
                                     `if`(t4.weight IS NULL OR t4.weight = 0 OR t4.weight >= 9999,
                                          `if`(t5.weight IS NULL OR t5.weight = 0 OR t5.weight >= 9999,
                                               t6.wey,
                                               t5.wey),
                                          t4.wey),
                                     t3.wey),
                                t2.weightsuom)                                                            AS wey


                    FROM (SELECT parts,
                                 SPLIT(parts, '-')[0]      AS brandaaiaid,
                                 SPLIT(lc_part_no, ' ')[0] AS lc,
                                 part_no,
                                 supplier_code,
                                 supplier_name,
                                 inventory,
                                 price
                          FROM dwd_inventorycalculation_bundle_parts_detail
                          WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t1
                             LEFT JOIN
                         (SELECT weight,
                                 weightsuom,
                                 partnumber,
                                 brandaaiaid
                          FROM ods_inventorycalculation_supply_piesmanagement
                          WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t2
                         ON UPPER(t1.part_no) = UPPER(t2.partnumber) AND t1.brandaaiaid = t2.brandaaiaid
                             LEFT JOIN
                         (SELECT part_number,
                                 MAX(weight) AS weight,
                                 'LB'        AS wey
                          FROM ods_inventorycalculation_supply_supply_config_price
                          WHERE hive_dt = DATE_SUB(`current_date`(), 1)
                          GROUP BY part_number) t3
                         ON UPPER(t1.part_no) = UPPER(t3.part_number)
                             LEFT JOIN
                         (SELECT partno,
                                 masterlc,
                                 weight,
                                 CASE
                                     WHEN wey = 0 THEN 'KG'
                                     WHEN wey = 1 THEN 'LB'
                                     END AS wey
                          FROM ods_inventorycalculation_supply_suppliergoods
                          WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t4
                         ON UPPER(t1.part_no) = UPPER(t4.partno)
                             AND UPPER(t1.lc) = UPPER(t4.masterlc)
                             LEFT JOIN
                         (SELECT reference_code,
                                 weight,
                                 'LB' AS wey
                          FROM ods_inventorycalculation_supply_supply_stock_mrm
                          WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t5
                         ON UPPER(t1.parts) = UPPER(t5.reference_code)
                             left join (
                        select sku_on_bundle reference_code,t1.weight,'LB' AS wey
                        from (select * from ods_ck_gzqp_supply_stock_import_tmp where ops_supply_code = 'SU0076') t1
                                 left join (select * from ods_inventorycalculation_supply_sku_match_code_tmp
                                            where type in(5,6)) t2 on t1.part_no = t2.sku_on_supply) t6 on t1.parts = t6.reference_code
                             left join (select lc, part_no, supplier_name, price, weight
                                        from dim_lc_partno
                                        where dt = (select max(dt) from dim_lc_partno)) t7
                                       on t1.part_no = t7.part_no and
                                          ((t1.lc = t7.lc) or (t1.lc is null and t7.lc is null)))
INSERT
    OVERWRITE
    TABLE
        dws_inventorycalculation_bundle_parts_result
SELECT parts,
       supplier_code,
       supplier_name,
       `if`(MIN(`if`(inventory = 0, 999999, inventory)) = 999999,
            0,
            MIN(`if`(inventory = 0, 999999, inventory)))      AS inventory,
       `if`(MAX(`if`(price >= 99999 or price=999 or price is null, 0, price)) = 0,
            999999,
            MAX(`if`(price >= 99999 or price=999 or price is null, 0, price)))              AS price,
       MAX(`if`(weight IS NULL OR weight > 99999, 0, weight)) AS weight,
       'LB'                                                   AS wey,
       DATE_SUB(`current_date`(), 1)                          AS dt
FROM t_dws_init
GROUP BY parts,
         supplier_code,
         supplier_name;
