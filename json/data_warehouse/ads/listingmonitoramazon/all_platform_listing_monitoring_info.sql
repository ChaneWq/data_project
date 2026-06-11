USE %hive_db_name%;
with result_all_listing as (select distinct shop_sku,
                                            bundle_components,
                                            platform,
                                            shop_name,
                                            shelf_time,
                                            published_status,
                                            online_inventory,
                                            real_stock
                            from bigdata_prod.ads_onlineinventoryupdate_listing_listing_inventory_result_all_tmp t1-- 周一周四才会跑
                                     left join (SELECT sku,
                                                       shelf_time
                                                FROM bigdata_prod.ods_listingmonitoramazon_listing_listing_info_amazon
                                                WHERE hive_dt = DATE_SUB(`current_date`(), 1)
                                                  and delete_flag = 0
                                                union all
                                                select distinct skus, starttime
                                                from bigdata_prod.ods_skustatistics_listing_item
                                                where hive_dt = DATE_SUB(`current_date`(), 1)
                                                  and itemstatus = 2
                                                  and isdelete = 0) t2
                                               on t1.shop_sku = t2.sku
                            where published_status = '已刊登'),
     ebay_smart_listing as (select distinct sku                              as shop_sku,
                                            reference_code,
                                            'ebay_zdkd'                      as platform,
                                            t2.ebay_shop_name                as shop_name,
                                            published_time                   as shelf_time,
                                            cast(published_status as string) as published_status,
                                            quantity                         as online_inventory,
                                            inventory                        as stock
                            from bigdata_prod.ods_inventoryupdate_smart_listing_ebay t1
                                     left join bigdata_prod.ods_onlineinventoryupdate_shop_shop_contrast_tmp t2
                                               on t1.shop_id = t2.platform_shop_id
                            where t1.hive_dt = date_sub(`current_date`(), 1)
                              and published_status = 1),
     sales_info as (select t2.sellersku,
                           count(distinct t2.salesorderid)       as sale_sku_cnt,
                           count(distinct t3.clientordercode)    as return_order_cnt,
                           max(t1.orderdate)                     as latest_sale_date,
                           count(`if`(t1.isrefund = 1, 1, null)) as refund_cnt
                    from (select clientordercode, salesorderid, orderdate, isrefund
                          from bigdata_prod.ods_pricefix_order_salesorder
                          where hive_dt = date_sub(`current_date`(), 1)
                            and ordertype = 0) t1
                             left join
                         (select sellersku, salesorderid, salesqty
                          from bigdata_prod.ods_pricefix_order_salesorderdetail
                          where hive_dt = date_sub(`current_date`(), 1)) t2
                         on t1.salesorderid = t2.salesorderid
                             left join
                         (select clientordercode
                          from bigdata_prod.ods_goodsmonitor_order_returnorder
                          where hive_dt = date_sub(`current_date`(), 1)) t3
                         on t1.clientordercode = t3.clientordercode
                    group by t2.sellersku),
     sales_info_exp as (select *,
                               datediff(`current_date`(), cast(latest_sale_date as timestamp)) as no_sale_days
                        from sales_info),
     t_ods_zt_listing_info_amazon_exp as (SELECT listing_id,
                                                 regexp_replace(REGEXP_REPLACE(
                                                                        REGEXP_REPLACE(small_sales_rankings, '^\\[', ''),
                                                                        '\\]$', ''),
                                                                '\\}\\,\\{',
                                                                '\\}\\|\\{')    AS trimmed_small_sales_rankings,
                                                 sales_rank1,
                                                 sales_rank_cate1,
                                                 buy_box_winner,
                                                 review_num,
                                                 review_score,
                                                 ROW_NUMBER() OVER (PARTITION BY listing_id
                                                     ORDER BY create_time DESC) AS rn
                                          FROM bigdata_prod.ods_zt_listing_info_amazon_exp
                                          where hive_dt = DATE_SUB(`current_date`(), 1)
                                            and deleted_flag = 0),
     explode_json as (select listing_id,
                             trimmed_small_sales_rankings,
                             s.i,
                             sales_rank1,
                             sales_rank_cate1,
                             buy_box_winner,
                             review_num,
                             review_score
                      from t_ods_zt_listing_info_amazon_exp lateral view explode(split(trimmed_small_sales_rankings, '\\|')) s as i
                      where rn = 1),
     get_rank as (select listing_id,
                         get_json_object(i, '$.rank')               as small_sales_rankings,
                         get_json_object(i, '$.productCategoryId')  as productCategoryId,
                         get_json_object(i, '$.nodePath')           as nodePath,
                         sales_rank1,
                         sales_rank_cate1,
                         buy_box_winner,
                         review_num,
                         review_score,
                         ROW_NUMBER() OVER (PARTITION BY listing_id
                             ORDER BY get_json_object(i, '$.rank')) AS rn
                  from explode_json),
     get_ranked as (select listing_id,
                           small_sales_rankings,
                           productCategoryId,
                           nodePath,
                           sales_rank1,
                           sales_rank_cate1,
                           buy_box_winner,
                           review_num,
                           review_score,
                           ROW_NUMBER() OVER (PARTITION BY listing_id
                               ORDER BY cast(small_sales_rankings as int)) AS rn
                    from get_rank),
     get_rank_result as (select listing_id,
                                concat_ws(',',
                                          COLLECT_LIST(concat_ws(':', small_sales_rankings, nodePath))) as small_sales_rankings,
--        productCategoryId as `小类ID`,
--                                 nodePath as `小类名称`,
                                sales_rank1,
                                sales_rank_cate1,
                                buy_box_winner                                                          as buy_box,
                                review_num,
                                review_score
                         from get_ranked
                         group by listing_id, sales_rank1, sales_rank_cate1, buy_box_winner, review_num, review_score),
     amazon_platform_info as (select t2.sku,
                                     buy_box,
                                     sales_rank_cate1,
                                     sales_rank1,
                                     small_sales_rankings,
                                     review_num,
                                     review_score
                              from get_rank_result t1
                                       left join
                                   (SELECT id,
                                           sku
                                    FROM bigdata_prod.ods_listingmonitoramazon_listing_listing_info_amazon
                                    WHERE hive_dt = DATE_SUB(`current_date`(), 1)
                                      and delete_flag = 0) t2 on t1.listing_id = t2.id),
     ebay_platform_info as (select sku, recharging_time
                            from bigdata_prod.ods_inventoryupdate_smart_listing_ebay
                            where hive_dt = date_sub(`current_date`(), 1)),
     categorythird as (select referencecode,
                              concat_ws('|', collect_set(categorythirdname)) as categorythirdname,
                              concat_ws('|', collect_set(parttype))          as parttype
                       from (select referencecode,
                                    systemcategorythirdid,
                                    parttype
                             from bigdata_prod.ods_pricefix_systemproduct_systemproduct
                             where hive_dt = date_sub(`current_date`(), 1)) t1
                                left join
                            (select *
                             from bigdata_prod.ods_pricefix_systemproduct_categorythird
                             where hive_dt = date_sub(`current_date`(), 1)
                               and isvalid = 1) t2
                            on t1.systemcategorythirdid = t2.categorythirdid
                       group by referencecode),
     amazon_smart_listing as (select sku
                              from bigdata_prod.ods_listingmonitoramazon_listing_listing_info_amazon_tmp t1
                                       left join bigdata_prod.ods_inventoryupdate_smart_listing_listing_choose_tmp t2
                                                 on t1.listing_choose_id = t2.id
                              where t1.delete_flag = 0
                                and t2.delete_flag = 0
                                and t2.author is not null
                                and t2.author != ''
                                and t1.status in (5, 6)),
     t_result as (select shop_sku                                                              as sku,
                         bundle_components                                                     as `Bundle`,
                         `if`(categorythirdname is null or categorythirdname = '', parttype,
                              categorythirdname)                                               as `三级分类`,
                         platform                                                              as platform,
                         shop_name                                                             as `店铺`,
                         shelf_time                                                            as `刊登时间`,
                         `if`(published_status = '1', '已刊登', published_status)              as `刊登状态`,
                         sale_sku_cnt                                                          as `已售数量`,
                         latest_sale_date                                                      as `最近销售时间`,
                         `if`(no_sale_days is null, datediff(`current_date`(), cast(shelf_time as timestamp)),
                              no_sale_days)                                                    as `无销售天数`,
                         return_order_cnt                                                      as `退货订单数`,
                         refund_cnt                                                            as `退款订单数`,
                         online_inventory                                                      as `在线库存`,
                         real_stock                                                            as `真实库存`,
                         `if`(buy_box = 1, '有', '无')                                         as `BuyBox`,
                         sales_rank_cate1                                                      as `大类排名`,
                         `if`(sales_rank1 is null, 0, sales_rank1)                             as `大类排名值`,
                         small_sales_rankings                                                  as `小类排名`,
                         review_num                                                            as `评论数`,
                         review_score                                                          as `评论分`,
                         t4.recharging_time                                                    as `下次收费时间`,
                         `if`(platform = 'Amazon', `if`(t6.sku is not null, '是', '否'), null) as is_amazon_smart_listing
                  from (select *
                        from result_all_listing
                        union all
                        select *
                        from ebay_smart_listing) t1
                           left join sales_info_exp t2
                                     on t1.shop_sku = t2.sellersku
                           left join amazon_platform_info t3 on t1.shop_sku = t3.sku
                           left join ebay_platform_info t4 on t1.shop_sku = t4.sku
                           left join categorythird t5 on t1.bundle_components = t5.referencecode
                           left join amazon_smart_listing t6 on t1.shop_sku = t6.sku
                  group by shop_sku, bundle_components,
                           `if`(categorythirdname is null or categorythirdname = '', parttype,
                                categorythirdname), platform, shop_name, shelf_time,
                           `if`(published_status = '1', '已刊登', published_status), sale_sku_cnt, latest_sale_date,
                           `if`(no_sale_days is null, datediff(`current_date`(), cast(shelf_time as timestamp)),
                                no_sale_days), return_order_cnt, refund_cnt, online_inventory, real_stock,
                           `if`(buy_box = 1, '有', '无'), sales_rank_cate1, `if`(sales_rank1 is null, 0, sales_rank1),
                           small_sales_rankings, review_num, review_score, t4.recharging_time,
                           `if`(platform = 'Amazon', `if`(t6.sku is not null, '是', '否'), null))
-- select *
-- from t_result
-- where `店铺` = 'Amazon-天鳃GZTianSai';
-- where `店铺` = '7-autoparts';
-- where `店铺` = 'steersure';
insert
overwrite
table
-- %hive_db_name%.ads_all_platform_listing_monitoring_info
ads_all_platform_listing_monitoring_info
select *, date_sub(`current_date`(), 1) as dt
from t_result;

-- insert overwrite table %hive_db_name%.ads_all_platform_listing_monitoring_info_tmp 测试前指定库，测试完删除指定
insert overwrite table ads_all_platform_listing_monitoring_info_tmp
select shop_sku,
       bundle_components,
       categorythirdname,
       platform,
       shop_name,
       shelf_time,
       published_status,
       sale_sku_cnt,
       latest_sale_date,
       no_sale_days,
       return_order_cnt,
       refund_cnt,
       online_inventory,
       stock,
       buy_box,
       sales_rank_cate1,
       sales_rank1,
       small_sales_rankings,
       review_num,
       review_score,
       recharging_time,
       is_amazon_smart_listing
-- from %hive_db_name%.ads_all_platform_listing_monitoring_info
from ads_all_platform_listing_monitoring_info
where hive_dt = date_sub(`current_date`(), 1);