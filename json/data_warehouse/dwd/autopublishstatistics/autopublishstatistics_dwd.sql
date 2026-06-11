USE %hive_db_name%;

WITH t_dwd_base_ebay AS
         (SELECT
              t1.id                                        AS choose_id,
              DATE_FORMAT(t1.create_time, 'yyyy-MM-dd')    AS choose_date,
              `if`(t5.shop_name IS NULL, '', t5.shop_name) AS shop_name,
              t2.sku                                       AS sku,
              t1.reference_code                            AS reference_code,
              `if`(t3.smartchoosegoodsid IS NULL, 0, 1)    AS choose_valid,
              t3.price                                     AS choose_price,
              t4.prohibited_label                          AS prohibited_label,
              t4.high_return_rate_label                    AS high_return_rate_label,
              t3.title                                     AS title,
              t3.status                                    AS choose_status,
              t3.errorcode                                 AS error_code,
              t3.errorreason                               AS error_reason,
              t2.audit_status                              AS audit_status,
              t2.published_status                          AS publishedstatus,
              t2.push_status                               AS push_status
          FROM (SELECT
                    create_time,
                    shop_id,
                    reference_code,
                    id
                FROM ods_autopublishstatistics_goods_smart_choose_goods
                WHERE hive_dt = DATE_SUB(`current_date`(), 1)
                  AND deleted_flag = 0) t1
                   LEFT JOIN
               (SELECT
                    sku,
                    smart_choose_goods_id,
                    audit_status,
                    push_status,
                    published_status
                FROM ods_inventoryupdate_smart_listing_ebay
                WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t2
               ON t1.id = t2.smart_choose_goods_id
                   LEFT JOIN
               (SELECT
                    id,
                    smartchoosegoodsid,
                    errorcode,
                    errorreason,
                    status,
                    price,
                    title,
                    sku
                FROM ods_autopublishstatistics_goods_smart_goods
                WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t3
               ON t1.id = t3.smartchoosegoodsid
                   LEFT JOIN
               (SELECT
                    prohibited_label,
                    high_return_rate_label,
                    deleted_flag,
                    smart_choose_goods_id,
                    sku
                FROM ods_autopublishstatistics_listing_smart_choose_goods_price
                WHERE hive_dt = DATE_SUB(`current_date`(), 1)
                  AND deleted_flag = 0) t4
               ON t1.id = t4.smart_choose_goods_id AND t2.sku = t4.sku
                   LEFT JOIN
               (SELECT
                    id,
                    shop_name
                FROM ods_skustatistics_shop_t_platform_shop
                WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t5
               ON t1.shop_id = t5.id),
     t_after_sale_cnt_ebay AS (SELECT
                                   t1.sku                                    AS sku,
                                   COUNT(t2.clientordercode)                 AS sale_order_cnt,
                                   COUNT(DISTINCT t3.clientordercode_return)
                                       +
                                   COUNT(DISTINCT t4.clientordercode_refund) AS after_sale_cnt
                               FROM (SELECT
                                         sku
                                     FROM t_dwd_base_ebay
                                     GROUP BY sku) t1
                                        LEFT JOIN

                                    (SELECT
                                         sellersku,
                                         clientordercode
                                     FROM dwd_pricefix_order_sales_order_integration_part
                                     WHERE hive_dt = DATE_SUB(`current_date`(), 1)
                                     GROUP BY sellersku, clientordercode) t2
                                    ON t1.sku = t2.sellersku
                                        LEFT JOIN
                                    (SELECT
                                         clientordercode AS clientordercode_return
                                     FROM ods_goodsmonitor_order_returnorder
                                     WHERE hive_dt = DATE_SUB(`current_date`(), 1)
                                     GROUP BY clientordercode) t3
                                    ON t2.clientordercode = t3.clientordercode_return
                                        LEFT JOIN
                                    (SELECT
                                         clientordercode AS clientordercode_refund
                                     FROM ods_goodsmonitor_order_refundorder
                                     WHERE hive_dt = DATE_SUB(`current_date`(), 1)
                                     GROUP BY clientordercode) t4
                                    ON t4.clientordercode_refund = t2.clientordercode
                               GROUP BY t1.sku)
INSERT
OVERWRITE
TABLE
dwd_autopublishstatistics_listing_auto_publish_choose_detail_ebay
SELECT

    t1.choose_id                 AS choose_id,
    CAST(t1.choose_date AS DATE) AS choose_date,
    t1.shop_name                 AS shop_name,
    t1.sku                       AS sku,
    t1.reference_code            AS reference_code,
    t1.choose_valid              AS choose_valid,
    t1.choose_price              AS choose_price,
    t1.prohibited_label          AS prohibited_label,
    t1.high_return_rate_label    AS high_return_rate_label,
    t1.title                     AS title,
    t1.choose_status             AS choose_status,
    t1.error_code                AS error_code,
    t1.error_reason              AS error_reason,
    t1.audit_status              AS audit_status,
    t1.publishedstatus           AS publishedstatus,
    t1.push_status               AS push_status,
    t2.sale_order_cnt            AS sale_order_cnt,
    t2.after_sale_cnt            AS after_sale_cnt,
    DATE_SUB(`current_date`(), 1)
FROM t_dwd_base_ebay t1
         LEFT JOIN t_after_sale_cnt_ebay t2
                   ON t1.sku = t2.sku;



WITH t_dwd_base_amazon AS (SELECT
                               CAST(t1.create_time AS DATE)                 AS choose_date,
                               t1.shop_name                                 AS shop_name,
                               t1.id                                        AS choose_id,
                               t2.sku                                       AS sku,
                               t1.reference_code                            AS reference_code,
                               `if`(t2.listing_choose_id IS NOT NULL, 1, 0) AS is_valid,
                               t2.price                                     AS choose_price,
                               t2.title                                     AS title,
                               t2.remake                                    AS remake,
                               t2.status                                    AS status,
                               t3.feed_error_type                           AS feed_error_type,
                               DATE_SUB(`current_date`(), 1)

                           FROM (SELECT
                                     id,
                                     create_time,
                                     shop_name,
                                     reference_code
                                 FROM ods_inventoryupdate_smart_listing_listing_choose
                                 WHERE hive_dt = DATE_SUB(`current_date`(), 1)
                                   AND delete_flag = 0
                                   AND author IS NOT NULL) t1
                                    LEFT JOIN
                                (SELECT
                                     listing_choose_id,
                                     sku,
                                     price,
                                     title,
                                     remake,
                                     status,
                                     id
                                 FROM ods_listingmonitoramazon_listing_listing_info_amazon
                                 WHERE hive_dt = DATE_SUB(`current_date`(), 1)
                                   AND delete_flag = 0) t2
                                ON t1.id = t2.listing_choose_id
                                    LEFT JOIN
                                (SELECT
                                     listing_id,
                                     feed_error_type
                                 FROM ods_autopublishstatistics_listing_listing_publish_record_amazon
                                 WHERE hive_dt = DATE_SUB(`current_date`(), 1)
                                   AND delete_flag = 0) t3
                                ON t2.id = t3.listing_id),
     t_after_sale_cnt_amazon AS (SELECT
                                     t1.sku                                    AS sku,
                                     COUNT(t2.clientordercode)                 AS sale_order_cnt,
                                     COUNT(DISTINCT t3.clientordercode_return)
                                         +
                                     COUNT(DISTINCT t4.clientordercode_refund) AS after_sale_cnt
                                 FROM (SELECT
                                           sku
                                       FROM t_dwd_base_amazon
                                       GROUP BY sku) t1
                                          LEFT JOIN

                                      (SELECT
                                           sellersku,
                                           clientordercode
                                       FROM dwd_pricefix_order_sales_order_integration_part
                                       WHERE hive_dt = DATE_SUB(`current_date`(), 1)
                                       GROUP BY sellersku, clientordercode) t2
                                      ON t1.sku = t2.sellersku
                                          LEFT JOIN
                                      (SELECT
                                           clientordercode AS clientordercode_return
                                       FROM ods_goodsmonitor_order_returnorder
                                       WHERE hive_dt = DATE_SUB(`current_date`(), 1)
                                       GROUP BY clientordercode) t3
                                      ON t2.clientordercode = t3.clientordercode_return
                                          LEFT JOIN
                                      (SELECT
                                           clientordercode AS clientordercode_refund
                                       FROM ods_goodsmonitor_order_refundorder
                                       WHERE hive_dt = DATE_SUB(`current_date`(), 1)
                                       GROUP BY clientordercode) t4
                                      ON t4.clientordercode_refund = t2.clientordercode
                                 GROUP BY t1.sku)
INSERT
OVERWRITE
TABLE
dwd_autopublishstatistics_listing_auto_publish_choose_detail_amazon
SELECT
    t1.choose_date,
    t1.shop_name,
    t1.choose_id,
    t1.sku,
    t1.reference_code,
    t1.is_valid,
    t1.choose_price,
    t1.title,
    t1.remake,
    t1.status,
    t1.feed_error_type,
    t2.sale_order_cnt,
    t2.after_sale_cnt,
    DATE_SUB(`current_date`(), 1)
FROM t_dwd_base_amazon t1
         LEFT JOIN t_after_sale_cnt_amazon t2
                   ON t1.sku = t2.sku;



INSERT OVERWRITE TABLE dwd_autopublishstatistics_order_auto_publish_sale_return_refund_info
SELECT
    t2.clientordercode,
    t1.platform,
    t1.shop_name,
    t1.sku,
    `if`(t3.clientordercode_return IS NULL, 0, 1) AS is_return,
    `if`(t4.clientordercode_refund IS NULL, 0, 1) AS is_refund,
    DATE_SUB(`current_date`(), 1)
FROM (SELECT
          sku,
          shop_name,
          'eBay' AS platform
      FROM dwd_autopublishstatistics_listing_auto_publish_choose_detail_ebay
      WHERE hive_dt = DATE_SUB(`current_date`(), 1)
      GROUP BY sku, shop_name
      UNION ALL
      SELECT
          sku,
          shop_name,
          'Amazon' AS platform
      FROM dwd_autopublishstatistics_listing_auto_publish_choose_detail_amazon
      WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t1
         LEFT JOIN
     (SELECT
          sellersku,
          clientordercode
      FROM dwd_pricefix_order_sales_order_integration_part
      WHERE hive_dt = DATE_SUB(`current_date`(), 1)
      GROUP BY sellersku, clientordercode) t2
     ON t1.sku = t2.sellersku
         LEFT JOIN
     (SELECT
          clientordercode AS clientordercode_return
      FROM ods_goodsmonitor_order_returnorder
      WHERE hive_dt = DATE_SUB(`current_date`(), 1)
      GROUP BY clientordercode) t3
     ON t2.clientordercode = t3.clientordercode_return
         LEFT JOIN
     (SELECT
          clientordercode AS clientordercode_refund
      FROM ods_goodsmonitor_order_refundorder
      WHERE hive_dt = DATE_SUB(`current_date`(), 1)
      GROUP BY clientordercode) t4
     ON t4.clientordercode_refund = t2.clientordercode;










