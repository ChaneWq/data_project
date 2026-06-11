USE %hive_db_name%;

-- ACES-1
WITH t_bundle AS (SELECT distinct referencecode AS bundle,
                                  systemproductid,
                                  suppliername
                  FROM ods_pricefix_systemproduct_systemproduct_tmp
    -- 最后经过case when处理  2025-02-10更新
    --                   来源|0:Bundle;1:ACES;2:多PartNo     aces加条件,限制条数
--                   WHERE source = 0
--                   WHERE source = 2
--                   WHERE source = 1
--                     AND SystemProductId < 400000
    --                     AND SystemProductId >= 400000 AND  SystemProductId < 800000
--                     AND SystemProductId >= 800000 AND  SystemProductId < 1200000
--                     AND SystemProductId >= 1200000
),
     t_bundle_detail AS (SELECT -- t1.bundle                                                     AS bundle,
                                t1.systemproductid                                            as systemproductid,
                                CONCAT_WS(',', SORT_ARRAY(COLLECT_SET(t2.categorythirdname))) AS categorythirdname,
                                t2.brand                                                      AS brand,
                                t2.source                                                     AS source,
                                t2.trialstatus                                                AS trialstatus,
                                t2.stock                                                      AS stock_systemprouct,
                                t2.price                                                      AS price_systemprodct,
                                t2.billserrorreason                                           AS billserrorreason,
                                t3.stock                                                      AS stock_real,
                                t3.price                                                      AS price_real,
                                t2.isvalid                                                    AS isvalid,
                                t2.suppliername                                               AS suppliername,
                                t2.freight                                                    AS freight,
                                t2.billsstatus                                                AS billsstatus,
                                t2.trialreason                                                AS trialreason
                         FROM (SELECT bundle,
                                      CONCAT_WS(',',
                                                SORT_ARRAY(
                                                        SPLIT(
                                                                IF(bundle NOT LIKE '%=%' AND
                                                                   bundle != '',
                                                                   CONCAT(bundle, '=1'),
                                                                   bundle), ','
                                                            ))) AS bundle_sort,
                                      systemproductid
                               FROM t_bundle
                               WHERE bundle IS NOT NULL) t1
                                  LEFT JOIN
                              (SELECT categorythirdname,
                                      brand,
                                      source,
                                      trialstatus,
                                      suppliername,
                                      freight,
                                      stock,
                                      price,
                                      isvalid,
                                      billsstatus,
                                      trialreason,
                                      billserrorreason,
                                      referencecode,
                                      systemproductid,
                                      multibrandsystemproductid
                               FROM dwd_goodsmonitor_systemproduct_bundle_detail
                               WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t2
                              ON t1.systemproductid = t2.systemproductid
                                  LEFT JOIN
                              (SELECT bundle_system_product,
                                      system_product_id,
                                      multi_brand_system_product_id,
                                      price,
                                      stock,
                                      bundle
                               FROM ads_data_integration_goods_systemproduct_detail
                               WHERE hive_dt = DATE_SUB(`current_date`(), 1)
                               GROUP BY bundle_system_product, system_product_id,
                                        multi_brand_system_product_id, price,
                                        stock, bundle) t3
                              ON t1.systemproductid = t3.system_product_id
                         GROUP BY t2.brand, t2.source, t2.trialstatus, t2.stock, t2.price,
                                  t2.billserrorreason, t3.stock, t3.price, t2.isvalid, t2.suppliername, t2.freight,
                                  t2.billsstatus, t2.trialreason, t1.systemproductid),
     t_bundle_supplier AS (SELECT t1.bundle        AS bundle,
                                  t2.supplier_name AS supplier_name
                           FROM (SELECT bundle,
                                        SPLIT(SPLIT(bundle, ',')[0], '=')[0] AS first_part
                                 FROM t_bundle
                                 WHERE bundle IS NOT NULL) t1
                                    LEFT JOIN
                                (SELECT parts,
                                        supplier_name
                                 FROM dws_inventorycalculation_bundle_parts_result
                                 WHERE hive_dt = DATE_SUB(`current_date`(), 1)) t2
                                ON t1.first_part = t2.parts),
     t_bundle_online_detail AS (SELECT
                                    -- sale_price 销售价格
                                    bundle_components                                          AS bundle,
                                    COUNT(DISTINCT `if`(platform = 'ebay', shop_name, NULL))   AS ebay_shop_cnt,
                                    COUNT(DISTINCT `if`(platform = 'ebay', shop_sku, NULL))    AS ebay_listing_cnt,
                                    COUNT(DISTINCT `if`(platform = 'Amazon', shop_name, NULL)) AS amazon_shop_cnt,
                                    COUNT(DISTINCT `if`(platform = 'Amazon', shop_sku, NULL))  AS amazon_listing_cnt,
                                    avg(`if`(platform = 'ebay', sale_price, null))             as ebay_avg_price,
                                    max(`if`(platform = 'ebay', sale_price, null))             as ebay_max_price,
                                    min(`if`(platform = 'ebay', sale_price, null))             as ebay_min_price,
                                    avg(`if`(platform = 'Amazon', sale_price, null))           as amazon_avg_price,
                                    max(`if`(platform = 'Amazon', sale_price, null))           as amazon_max_price,
                                    min(`if`(platform = 'Amazon', sale_price, null))           as amazon_min_price,
                                    COUNT(DISTINCT `if`(platform = 'Amazon' and t2.sku is not null, shop_sku, NULL))  AS smart_amazon_listing_cnt
                                FROM (select * from ads_onlineinventoryupdate_listing_listing_inventory_result_all_tmp WHERE published_status = '已刊登' AND bundle_components IS NOT NULL)t1
                                left join(
                                    select sku
                                    from ods_listingmonitoramazon_listing_listing_info_amazon_tmp t1
                                             left join ods_inventoryupdate_smart_listing_listing_choose_tmp t2 on t1.listing_choose_id = t2.id
                                             join ods_admin_t_platform_shop_tmp t3 on t1.shop_name = t3.shop_name
                                    where t1.delete_flag = 0 and t2.delete_flag = 0 and t2.author is not null and t2.author != '' and t1.status in (6) and t3.auto_publish = 1
                                ) t2 on t1.shop_sku = t2.sku
                                GROUP BY bundle_components),
     t_bundle_order_cnt AS (SELECT t3.bundle_components               AS bundle,
                                   COUNT(DISTINCT t1.clientordercode) AS sale_order_cnt,
                                   COUNT(DISTINCT t4.clientordercode) AS return_order_cnt,
                                   max(t1.orderdate)                  AS max_sale_date,
                                   max(t4.createdatetime)             AS max_return_date
                            FROM (SELECT salesorderid,
                                         clientordercode,
                                         orderdate
                                  FROM ods_pricefix_order_salesorder_tmp) t1
                                     LEFT JOIN
                                 (SELECT salesorderid,
                                         sellersku
                                  FROM ods_pricefix_order_salesorderdetail_tmp
                                  where sellersku != '') t2
                                 ON t1.salesorderid = t2.salesorderid
                                     LEFT JOIN
                                 (SELECT shop_sku,
                                         bundle_components
                                  FROM
                                      -- 日期修改
                                      ads_onlineinventoryupdate_listing_listing_inventory_result_all_tmp
                                  WHERE
--                                       hive_dt = '2024-11-21' and
shop_sku != ''
--                                         (SELECT
--                                              MAX(hive_dt)
--                                          FROM ads_onlineinventoryupdate_listing_listing_inventory_result_all)
                                 ) t3
                                 ON t2.sellersku = t3.shop_sku
                                     LEFT JOIN
                                 (SELECT clientordercode,
                                         createdatetime
                                  FROM ods_goodsmonitor_order_returnorder_tmp) t4
                                 ON t1.clientordercode = t4.clientordercode
                            GROUP BY t3.bundle_components),
     t_bundle_smart_listing_ebay_cnt AS (SELECT reference_code                                        AS bundle,
                                                COUNT(DISTINCT shop_id)                               AS ebay_smart_shop_cnt,
                                                COUNT(DISTINCT sku)                                   AS ebay_smart_listing_cnt,
                                                --
                                                --eBay自动刊登
                                                avg(`if`(start_price is not null, start_price, null)) as ebay_kd_avg_price,
                                                max(`if`(start_price is not null, start_price, null)) as ebay_kd_max_price,
                                                min(`if`(start_price is not null, start_price, null)) as ebay_kd_min_price
                                         FROM ods_inventoryupdate_smart_listing_ebay_tmp
                                         WHERE published_status = 1
                                           AND item_id != ''
                                         GROUP BY reference_code),
     t_amazon_image AS (SELECT bundle, remark
                        FROM bigdata_dev.tmp_amazon_image_warehouse
                        WHERE bundle != '0')
        ,
     t_tmp_amazon_image_product as (select reference_code
                                    from bigdata_dev.tmp_amazon_image_product),
     t_third as (select referencecode, concat_ws('|', sort_array(collect_set(parttype))) as part_type
                 from ods_pricefix_systemproduct_systemproduct_tmp
                 group by referencecode),
     min_sale_systemproduct_tmp as (SELECT distinct systemproductid,
                                                    split(aces, '=')[0] as aces_bundle,
                                                    suppliername
                                    FROM t_bundle t1
                                             lateral view explode(split(bundle, ',')) t as aces),
     min_sale_lc_partno as (select systemproductid,
                                   aces_bundle,
                                   if(t1.suppliername = 'Parts Authority' or t1.suppliername = '', t2.lc, '') as lc,
                                   t2.part_no,
                                   suppliername
                            from min_sale_systemproduct_tmp t1
                                     left join (select sku_on_bundle, lc, part_no, ops_supplier_code
                                                from ods_inventorycalculation_supply_sku_match_code
                                                where hive_dt = date_sub(`current_date`(), 1)) t2
                                               on t1.aces_bundle = t2.sku_on_bundle),
     min_sale_result as (select systemproductid,
                                max(minimumquantity) minsale,
                                suppliername
                         from min_sale_lc_partno t1
                                  left join (select partno,
                                                    suppliercode,
                                                    `if`(suppliercode = 'SU0002', masterlc, '') as lc,
                                                    minimumquantity
                                             from ods_inventorycalculation_supply_suppliergoods
                                             where hive_dt = date_sub(`current_date`(), 1)
                                               and isvalid = 1) t2
                                            on t1.part_no = t2.partno and t1.lc = t2.lc
                         group by systemproductid, suppliername),
     t_result AS (SELECT distinct t1.bundle
                                      AS `参考编码`,
--                       t2.categorythirdname                    AS `三级分类`,
                                  `if`(t2.categorythirdname = '' or t2.categorythirdname is null, t10.part_type,
                                       t2.categorythirdname)
                                      as `三级分类`,
                                  t2.brand
                                      AS `品牌`,
                                  CASE
                                      WHEN t2.source = 0 THEN 'Bundle'
                                      WHEN t2.source = 1 THEN 'ACES'
                                      WHEN t2.source = 2 THEN '多PartNo'
                                      WHEN t2.source = 3 THEN '跨品牌'
                                      END
                                      AS `来源`,
--
                                  t2.stock_systemprouct
                                      AS `系统商品库存`,
                                  t2.price_systemprodct
                                      AS `系统商品成本`,
                                  CASE
                                      WHEN t2.IsValid = 0 THEN '禁用'
                                      WHEN t2.IsValid = 1 THEN '启用'
                                      ELSE '其他'
                                      END
                                      AS `状态`,
                                  t2.suppliername
                                      AS `发货仓库`,
                                  t2.freight
                                      AS `运费`,
-- 2024-11-28修改重量取值规则
                                  t8_weight.weight
                                      AS Weight,
--                           试算状态0:待试算;1:试算成功;2:试算失败
                                  CASE
                                      WHEN t2.trialstatus = 0 THEN '待试算'
                                      WHEN t2.trialstatus = 1 THEN '试算成功'
                                      WHEN t2.trialstatus = 2 THEN '试算失败'
                                      END
                                      AS `试算状态`,
                                  CASE
                                      WHEN t2.TrialReason = 0 THEN '无'
                                      WHEN t2.TrialReason = 1 THEN '无对应供应商'
                                      WHEN t2.TrialReason = 2 THEN '无对应试算规则'
                                      WHEN t2.TrialReason = 3 THEN '无供应商运费标准'
                                      ELSE '其他'
                                      END
                                      AS `试算异常原因`,
                                  CASE
                                      WHEN t2.BillsStatus = 0 THEN '正常'
                                      WHEN t2.BillsStatus = 1 THEN '异常'
                                      ELSE '其他'
                                      END
                                      AS `单据状态`,
--                       原因:0:无;1:无主图;2:主图尺寸不正确;3:图片尺寸不正确;4:无图片
                                  CASE
                                      WHEN t2.billserrorreason = 0 THEN '无'
                                      WHEN t2.billserrorreason = 1 THEN '无主图'
                                      WHEN t2.billserrorreason = 2 THEN '主图尺寸不正确'
                                      WHEN t2.billserrorreason = 3 THEN '图片尺寸不正确'
                                      WHEN t2.billserrorreason = 4 THEN '无图片'
                                      WHEN t2.billserrorreason IS NULL THEN ''
                                      ELSE '其他'
                                      END
                                      AS `异常原因`,
                                  t8.createdatetime
                                      AS `创建时间`,
                                  t8.trdatetime
                                      AS `异动时间`,
                                  t2.stock_real
                                      AS `实际库存`,
                                  t2.price_real
                                      AS `实际成本`,
                                  t4.supplier_name
                                      AS `供应商`,
                                  `if`(t3.ebay_shop_cnt IS NULL, 0, t3.ebay_shop_cnt)
                                      AS `ebay门店数量`,
                                  `if`(t3.ebay_listing_cnt IS NULL, 0, t3.ebay_listing_cnt)
                                      AS `ebaylisting数量`,
                                  `if`(t6.ebay_smart_shop_cnt IS NULL, 0, t6.ebay_smart_shop_cnt)
                                      AS `ebay自动刊登门店数量`,
                                  `if`(t6.ebay_smart_listing_cnt IS NULL, 0,
                                       t6.ebay_smart_listing_cnt)
                                      AS `ebay自动刊登listing数量`,
                                  `if`(t3.amazon_shop_cnt IS NULL, 0, t3.amazon_shop_cnt)
                                      AS `amazon门店数量`,
                                  `if`(t3.amazon_listing_cnt IS NULL, 0, t3.amazon_listing_cnt)
                                      AS `Amazon listing数量`,
                                  `if`(t3.smart_amazon_listing_cnt IS NULL, 0, t3.smart_amazon_listing_cnt)
                                      AS `技术刊登listing数量`,
                                  `if`(t5.sale_order_cnt IS NULL, 0, t5.sale_order_cnt)
                                      AS `参考编码销售订单量`,
                                  `if`(t5.return_order_cnt IS NULL, 0, t5.return_order_cnt)
                                      AS `参考编码退货单量`,
                                  `if`(t7.bundle IS NULL, 'N', t7.remark)
                                      AS `亚马逊图片库`
--                       ,`if`(t3.amazon_avg_price is null ,0,t3.amazon_avg_price) as `Amazon平均价格`,
--                       `if`(t3.amazon_max_price is null ,0,t3.amazon_max_price) as `Amazon最高价格`,
--                       `if`(t3.amazon_min_price is null ,0,t3.amazon_min_price) as `Amazon最低价格`,
--                       `if`(t3.ebay_avg_price is null ,0,t3.ebay_avg_price) as `eBay平均价格`,
--                       `if`(t3.ebay_max_price is null ,0,t3.ebay_max_price) as `eBay最高价格`,
--                       `if`(t3.ebay_min_price is null ,0,t3.ebay_min_price) as `eBay最低价格`,
--                       --
--                       `if`(t6.ebay_avg_price is null ,0,t6.ebay_avg_price) as `eBay自动刊登平均价格`,
--                       `if`(t6.ebay_max_price is null ,0,t6.ebay_max_price) as `eBay自动刊登最高价格`,
--                       `if`(t6.ebay_min_price is null ,0,t6.ebay_min_price) as `eBay自动刊登最低价格`,
                          ,
                                  `if`(t9.reference_code is null, 'N', 'Y')
                                      as `Amazon图片库是否存在`,
                                  t5.max_sale_date
                                      as `最新销售时间`,
                                  t5.max_return_date
                                      as `最新退货时间`
                          ,
                                  `if`(t12.fitment_code_cnt is null, 0, t12.fitment_code_cnt)
                                      as `Fitment数量`,
                                  case
                                      when t1.systemproductid < 400000 and source = 1 then 'ACES-1'
                                      when t1.systemproductid >= 400000 and t1.systemproductid < 800000 and source = 1
                                          then 'ACES-2'
                                      when t1.systemproductid >= 800000 and t1.systemproductid < 1200000 and source = 1
                                          then 'ACES-3'
                                      when t1.systemproductid >= 1200000 and source = 1 then 'ACES-4'
                                      when source = 0 then 'Bundle'
                                      when source = 2 then '多PartNo'
                                      end
                                      as split_file,
                                  `if`(t13.category_third_name is null, '否', '是')
                                      as `是否Amazon禁售类目`,
                                  `if`(t14.systemproductid is not null, 1, 0)
                                      as `是否有主图`,
                                  `if`(t15.suppliername = 'Parts Authority', t15.minsale, 1)
                                      as `最低销售量`,
                                  t16.before_1970


                  FROM (SELECT bundle, systemproductid
                        FROM t_bundle
                        GROUP BY bundle, systemproductid) t1
                           LEFT JOIN
                           (SELECT * FROM t_bundle_detail) t2
                           ON t1.systemproductid = t2.systemproductid
                           LEFT JOIN
                           (SELECT * FROM t_bundle_online_detail) t3
                           ON t1.bundle = t3.bundle
                           LEFT JOIN
                           (SELECT * FROM t_bundle_supplier) t4
                           ON t1.bundle = t4.bundle
                           LEFT JOIN
                           (SELECT * FROM t_bundle_order_cnt) t5
                           ON t1.bundle = t5.bundle
                           LEFT JOIN
                           (SELECT * FROM t_bundle_smart_listing_ebay_cnt) t6
                           ON t1.bundle = t6.bundle
                           LEFT JOIN
                           (SELECT * FROM t_amazon_image) t7
                           ON t1.bundle = t7.bundle
                           LEFT JOIN
                       (SELECT -- referencecode,
                               systemproductid,
                               weight,
                               MIN(createdatetime) AS createdatetime,
                               MAX(trdatetime)     AS trdatetime
                        FROM ods_pricefix_systemproduct_systemproduct_tmp
                        GROUP BY weight, systemproductid) t8
                       ON t1.systemproductid = t8.systemproductid
                           left join
                       -- 2024-11-28修改重量取值规则
                           (select system_product_id, weight
                            from ads_data_integration_goods_systemproduct_detail_tmp) t8_weight
                       on t1.systemproductid = t8_weight.system_product_id
                           left join t_tmp_amazon_image_product t9 on t9.reference_code = t1.bundle
                           left join t_third t10 on t1.bundle = t10.referencecode
                           left join (select systemproductid, count(1) as fitment_code_cnt
                                      from ods_datasync_systemproduct_systemproductvcdbfitment
                                      group by systemproductid) t12 on t1.systemproductid = t12.systemproductid
                           left join (select category_third_name
                                      from ods_zt_common_prohibited_categories_tmp
                                      where delete_flag = 0) t13
                                     on t2.categorythirdname = t13.category_third_name
                           left join (select systemproductid
                                      from ods_dbqp_systemproductimage
                                      where dt = date_sub(`current_date`(), 1)
                                        and ismainpicture = 1) t14
                                     on t1.systemproductid = t14.systemproductid
                           left join (select * from min_sale_result) t15
                                     on t1.systemproductid = t15.systemproductid
                           left join (
                      select t1.systemproductid, `if`(min(yearid) <= 1970, 'Y', 'N') as before_1970
                      from ods_datasync_systemproduct_systemproductvcdbfitment t1
                               left join ods_datasync_systemproduct_vcdbfitment t2
                                         on t1.fitmentcode = t2.fitmentcode
                      group by t1.systemproductid) t16 on t1.systemproductid = t16.systemproductid
--                            LEFT JOIN
--                        (SELECT
--                             reference_code,
--                             COUNT(DISTINCT fitment_code) fitment_cnt
--                         FROM ads_data_integration_goods_vcdb_fitment_detail_tmp
--                         GROUP BY reference_code) t9
--                        ON t1.bundle = t9.reference_code
)
--                             t3.amazon_max_price,t3.amazon_min_price,t3.ebay_avg_price,t3.ebay_max_price,t3.ebay_min_price,t3.ebay_avg_price,
--                             --
--                             t6.ebay_kd_max_price,t6.ebay_kd_min_price,t6.ebay_kd_avg_price,)
insert
    overwrite
    table ads_everyday_referencecode_calculate
SELECT `参考编码`,
       `三级分类`,
       `品牌`,
       `来源`,
       `系统商品库存`,
       `系统商品成本`,
       `状态`,
       `发货仓库`,
       `运费`,
       weight,
       `试算状态`,
       `试算异常原因`,
       `单据状态`,
       `异常原因`,
       `创建时间`,
       `异动时间`,
       `实际库存`,
       `实际成本`,
       `供应商`,
       `ebay门店数量`,
       `ebaylisting数量`,
       `ebay自动刊登门店数量`,
       `ebay自动刊登listing数量`,
       `amazon门店数量`,
       `amazon listing数量`,
       `参考编码销售订单量`,
       `参考编码退货单量`,
       `亚马逊图片库`,
       `amazon图片库是否存在`,
       `最新销售时间`,
       `最新退货时间`,
       `fitment数量`,
       split_file,
       null,
       `是否amazon禁售类目`,
       `最低销售量`,
       `是否有主图`,
       `before_1970`,
       `技术刊登listing数量`,
       `current_date`()
FROM t_result;