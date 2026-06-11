-- 此脚本用于旧需求需要用到新需求的数据时，对旧需求ads层结果表的重构
USE %hive_db_name%;

INSERT OVERWRITE TABLE ads_goodsmonitor_goods_goods_monitor_statistics
SELECT
    referencecode,
    source,
    brand,
    category,
    suppliername,
    t2.price,
    freight,
    t2.stock,
    isvalid,
    trialstaus,
    billsstatus,
    trialreason,
    billserrorreason,
    createdatetime,
    trdatetime,
    fitment_count,
    publish_platform_count,
    publish_shop_count_ebay,
    listing_count_ebay,
    publish_shop_count_amazon,
    listing_count_amazon,
    total_sale_price,
    total_sale_price_ebay,
    total_sale_price_amazon,
    total_sale_price_walmart,
    sale_order_count,
    gross_profit,
    gross_profit_rate,
    return_good_count,
    return_good_count_rate,
    refund_price,
    refund_count,
    refund_rate,
    DATE_SUB(`current_date`(), 1)
FROM (SELECT *
      FROM ads_goodsmonitor_goods_goods_monitor_statistics
      WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t1
         LEFT JOIN
     (SELECT
          bundle,
          stock,
          price
      FROM ads_data_integration_goods_systemproduct_detail
      WHERE hive_dt = DATE_SUB(`current_date`(), 1)
      GROUP BY bundle, stock, price) t2
     ON t1.referencecode = t2.bundle;

INSERT OVERWRITE TABLE ads_goodsmonitor_goods_goods_monitor_statistics_tmp
SELECT
    t2.bundle_system_product AS referencecode,
    t1.source,
    t1.brand,
    t1.category,
    t2.category_third_name,
    t1.suppliername,
    t1.price,
    t1.freight,
    t1.stock,
    t1.isvalid,
    t1.trialstaus,
    t1.billsstatus,
    t1.trialreason,
    t1.billserrorreason,
    t1.createdatetime,
    t1.trdatetime,
    t1.fitment_count,
    t1.publish_platform_count,
    t1.publish_shop_count_ebay,
    t1.listing_count_ebay,
    t1.publish_shop_count_amazon,
    t1.listing_count_amazon,
    t1.total_sale_price,
    t1.total_sale_price_ebay,
    t1.total_sale_price_amazon,
    t1.total_sale_price_walmart,
    t1.sale_order_count,
    t1.gross_profit,
    t1.gross_profit_rate,
    t1.return_good_count,
    t1.return_good_count_rate,
    t1.refund_price,
    t1.refund_count,
    t1.refund_rate
FROM (SELECT *
      FROM ads_goodsmonitor_goods_goods_monitor_statistics
      WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t1
         LEFT JOIN
     (SELECT
          bundle_system_product,
          bundle,
          category_third_name,
          category_second_name,
          category_first_name
      FROM ads_data_integration_goods_systemproduct_detail
      WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t2
     ON t1.referencecode = t2.bundle;





