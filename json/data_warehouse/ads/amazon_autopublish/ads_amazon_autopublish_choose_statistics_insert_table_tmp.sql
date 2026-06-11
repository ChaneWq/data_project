USE %hive_db_name%;

INSERT OVERWRITE TABLE ads_amazon_autopublish_choose_statistics_tmp
SELECT
    shop_name,
    bundle,
    categorythirdname,
    brand,
    source,
    isvalid,
    price_real,
    ebay_shop_cnt,
    ebay_listing_cnt,
    ebay_smart_shop_cnt,
    ebay_smart_listing_cnt,
    stock_real,
    amazon_shop_cnt,
    amazon_listing_cnt,
    sale_order_cnt,
    return_order_cnt,
    exist_amazon_image,
    max_sale_date,
    max_return_date,
    fitment_code_cnt,
    prohibited_categories,
    min_sale_quantity,
    before_1970
FROM ads_amazon_autopublish_choose_statistics
WHERE hive_dt = DATE_SUB(`current_date`(), 1);