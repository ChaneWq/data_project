USE %hive_db_name%;



INSERT OVERWRITE TABLE dwd_ebaysale_order_ebay_sale_detail
SELECT
    t1.orderdate,
    t2.sku,
    t2.qty,
    DATE_SUB(`current_date`(), 1)
FROM (SELECT
          salesorderid,
          clientordercode,
          orderdate
      FROM ods_pricefix_order_salesorder
      WHERE hive_dt = DATE_SUB(`current_date`(), 1)
        AND ordertype = 0) t1
         LEFT JOIN
     (SELECT
          salesorderid,
          sellersku AS sku,
          salesqty  AS qty
      FROM ods_pricefix_order_salesorderdetail
      WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t2
     ON t1.salesorderid = t2.salesorderid;



WITH t_item AS (SELECT
                    t1.sku                     AS sku,
                    `if`(t1.bundle = '' OR t1.bundle IS NULL OR t1.bundle = '*1' OR t1.bundle = '-*1',
                         t2.bundle, t1.bundle) AS bundle,
                    t1.shop_name               AS shop_name,
                    t1.itemid                  AS item_id,
                    t1.starttime               AS publish_time
                FROM (SELECT
                          skus                                                      AS sku,
                          GoodsRelationNos                                          AS bundle,
                          platformaccountname                                       AS shop_name,
                          itemid,
                          TO_DATE(FROM_UNIXTIME(UNIX_TIMESTAMP(starttime) + 28800)) AS starttime
                      FROM ods_skustatistics_listing_item
                      WHERE hive_dt = DATE_SUB(`current_date`(), 1)
                        AND isdelete = 0
                        AND itemstatus = 2) t1
                         LEFT JOIN
                     (SELECT
                          sku,
                          reference_code AS bundle
                      FROM ods_inventoryupdate_smart_listing_ebay
                      WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t2
                     ON t1.sku = t2.sku),
     t_ebay_smart_listing AS (SELECT
                                  sku,
                                  reference_code          AS bundle,
                                  account                 AS shop_name,
                                  item_id                 AS item_id,
                                  TO_DATE(published_time) AS publish_time
                              FROM ods_inventoryupdate_smart_listing_ebay
                              WHERE hive_dt = DATE_SUB(`current_date`(), 1)
                                AND published_status = 1),
     t_result AS (SELECT
                      sku,
                      bundle,
                      shop_name,
                      item_id,
                      publish_time
                  FROM (SELECT
                            sku,
                            bundle,
                            shop_name,
                            item_id,
                            publish_time
                        FROM t_item
                        UNION ALL
                        SELECT
                            sku,
                            bundle,
                            shop_name,
                            item_id,
                            publish_time
                        FROM t_ebay_smart_listing) t1
                  GROUP BY sku, bundle, shop_name, item_id, publish_time),
     t_result_add_bundle AS (SELECT
                                 t1.sku                     AS sku,
                                 `if`(t1.bundle IS NULL OR t1.bundle = '',
                                      t2.bundle, t1.bundle) AS bundle,
                                 t1.shop_name               AS shop_name,
                                 t1.item_id                 AS item_id,
                                 t1.publish_time            AS publish_time
                             FROM (SELECT * FROM t_result) t1
                                      LEFT JOIN
                                  (SELECT
                                       shop_sku,
                                       MAX(bundle_components) AS bundle
                                   FROM ads_onlineinventoryupdate_listing_sku_bundle
                                   WHERE hive_dt =
                                         (SELECT
                                              MAX(hive_dt)
                                          FROM ads_onlineinventoryupdate_listing_sku_bundle)
                                   GROUP BY shop_sku) t2
                                  ON t1.sku = t2.shop_sku
                             GROUP BY t1.sku, t1.bundle, t2.bundle, t1.shop_name,
                                      t1.item_id, t1.publish_time)
INSERT
OVERWRITE
TABLE
dwd_ebaysale_listing_ebay_online_detail
SELECT *,
       DATE_SUB(`current_date`(), 1)
FROM t_result_add_bundle;





