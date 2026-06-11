USE %hive_db_name%;

create temporary table t_all_shop_with_bundle as
with t_ads_referencecode_calculate as
         (-- 商品表
             select
                 bundle,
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
                 before_1970,
                 categorythirdname
             from bigdata_prod.ads_everyday_referencecode_calculate
             WHERE
                 stock_real > 0
               and dt = DATE_SUB(`current_date`(), 0)
               and price_real > 0
               and exist_amazon_image = 'Y'
               and prohibited_categories = '否'
               and isvalid = '启用'
               and bundle is not null
               and bundle != ''
               and spilt_file != '不在系统'
             group by bundle,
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
                      before_1970,
                      categorythirdname
         ),
     t_admin_shop as
         (-- 店铺表
             select
                 distinct shop_name
             from ods_admin_t_platform_shop
             where platform_name = 'amazon'
               and delete_flag = 0
               and auto_publish = 1
               and hive_dt = DATE_SUB(`current_date`(), 1)
         )
-- 所有店铺与参考编码的组合
select *
from t_ads_referencecode_calculate
         cross join t_admin_shop
where bundle is not null and bundle != ''
  and shop_name is not null and shop_name != ''
;
with
    t_pn_category as (
        SELECT
            bd.BundleSKU reference_code,
            concat_ws(',',SORT_ARRAY(collect_set(c.CategoryThirdName))) CategoryThirdName
        FROM  (select BundleCategoryId,BundleSKU
               from ods_datasync_systemproduct_bundle
               where hive_dt = DATE_SUB(`current_date`(), 1)) bd
                  LEFT JOIN  (select BundleCategoryId,CategoryThirdId
                              from ods_dbqp_bundlecategoryparttype
                              where dt = DATE_SUB(`current_date`(), 1)) pa ON pa.BundleCategoryId = bd.BundleCategoryId
                  left join (select CategoryThirdId,CategoryThirdName
                             from ods_onlineinventoryupdate_systemproduct_categorythird
                             where hive_dt = DATE_SUB(`current_date`(), 1)) c on c.CategoryThirdId =pa.CategoryThirdId
        group by bd.BundleSKU
    ),
    t_all_shop_with_bundle_category_pn as (
        select bundle,shop_name,t2.CategoryThirdName,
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
        from (         select *
                       from t_all_shop_with_bundle
                       where source = '多PartNo'
             ) t1
                 join t_pn_category t2
                      on t1.bundle = t2.reference_code
    ),
    t_multibrandbundle_category as (
        SELECT bd.BundleSKU reference_code,
               concat_ws(',',SORT_ARRAY(collect_set(c.CategoryThirdName))) CategoryThirdName
        FROM  (select BundleSKU,multibrandBundleId
               from ods_goodsmonitor_systemproduct_multibrandbundle
               where hive_dt = DATE_SUB(`current_date`(), 1))  bd
                  LEFT JOIN  (select multibrandBundleId,CategoryThirdId
                              from ods_goodsmonitor_systemproduct_multibrandbundleproduct
                              where hive_dt = DATE_SUB(`current_date`(), 1)) bp ON bd.multibrandBundleId = bp.multibrandBundleId
                  left join (select CategoryThirdId,CategoryThirdName
                             from ods_onlineinventoryupdate_systemproduct_categorythird
                             where hive_dt = DATE_SUB(`current_date`(), 1)) c on c.CategoryThirdId =bp.CategoryThirdId
        group by bd.BundleSKU
    ),
    t_all_shop_with_bundle_category_multibrandbundle as (
        select bundle,shop_name,t2.CategoryThirdName,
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
        from (select *
              from t_all_shop_with_bundle
              where source = '跨品牌') t1
                 join t_multibrandbundle_category t2
                      on t1.bundle = t2.reference_code
    ),
    t_all_union_result as (
        select *
        from t_all_shop_with_bundle_category_multibrandbundle
        union ALL
        select *
        from t_all_shop_with_bundle_category_pn
        union ALL
        (select bundle,
                shop_name,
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
         from t_all_shop_with_bundle
         where source != '多PartNo'
           and source != '跨品牌')
    )
        ,
    t_auto_publish as
        (-- 自动刊登的参考编码,以及三级分类
            select  shop_name,reference_code,category_third_name
            from ods_inventoryupdate_smart_listing_listing_choose_tmp
            where author is not null
              and delete_flag = 0
              and platform_name = 'amazon'
        ),
    t_result as
        (
            select
                t1.shop_name,
                t1.bundle,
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
            from t_all_union_result t1
                     left join t_auto_publish t2
                               on t1.bundle = t2.reference_code
                                   and t1.shop_name = t2.shop_name
            --                    and t1.categorythirdname = t2.category_third_name
            where t2.reference_code is null
        )
INSERT
OVERWRITE
TABLE
ads_amazon_autopublish_choose_statistics
select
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
    before_1970,
    DATE_SUB(`current_date`(), 1) as hive_dt
from t_result t1
;