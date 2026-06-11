WITH t_onlinecode_contrast AS (SELECT
                                   t1.productsku                                   AS sku,
                                   CONCAT_WS(',', SORT_ARRAY(COLLECT_LIST(parts))) AS bundle
                               FROM (SELECT
                                         onlinecodecontrastid,
                                         productsku
                                     FROM ods_pricefix_order_onlinecodecontrast
                                     WHERE hive_dt = '2024-05-10') t1
                                        LEFT JOIN
                                    (SELECT
                                         onlinecodecontrastid,
                                         CONCAT(relationno, '=', CAST(qty AS STRING)) AS parts
                                     FROM ods_pricefix_order_onlinecodecontrastdetail
                                     WHERE hive_dt = '2024-05-10') t2
                                    ON t1.onlinecodecontrastid = t2.onlinecodecontrastid
                               GROUP BY t1.productsku),
     t_onlinecode_contrast_parttype AS (SELECT
                                            t1.bundle              AS bundle,
                                            t1.sku                 AS sku,
                                            t2.category_third_name AS part_type
                                        FROM (SELECT sku, bundle FROM t_onlinecode_contrast) t1
                                                 LEFT JOIN (SELECT
                                                                bundle,
                                                                MAX(category_third_name) AS category_third_name
                                                            FROM ads_data_integration_goods_systemproduct_detail
                                                            WHERE hive_dt = '2024-07-14'
                                                            GROUP BY bundle) t2
                                                           ON t1.bundle = t2.bundle)
SELECT *
FROM t_onlinecode_contrast_parttype
;