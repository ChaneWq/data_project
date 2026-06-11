insert into ads_datasync_goods_ebay_fitment_data_tmp
select t1.year
     , t1.make
     , t1.model
     , t1.ebay_category_name
     , t1.ebay_category_id
     , t4.systemcategorythirdid
     , t5.reference_code
--      , t5.referencecode
--      , t3.platformcode
from ods_datasync_goods_ebay_hot_fitment_data_tmp t1
         left join ods_datasync_goods_platformclassify_tmp t2
                   on t1.ebay_category_id = t2.platformclassifycode
         left join ods_datasync_goods_platform_tmp t3
                   on t3.PlatformId = t2.PlatformId
         left join ods_datasync_goods_platformclassifycontrast_tmp t4
                   on t4.platformclassifyid = t2.platformclassifyid
         left join (select reference_code, year, make, model
                    from ads_data_integration_goods_vcdb_fitment_detail_tmp
                    group by reference_code, year, make, model) t5
                   on t5.year = t1.year
                       and upper(t5.make) = t1.make and t5.model = t1.model
where t3.platformid = 1
  and t5.reference_code is not null
group by t1.year, t1.make, t1.model, t1.ebay_category_name, t1.ebay_category_id, t4.systemcategorythirdid,
         t5.reference_code;
---------------------------------------------------------------------------
---------------------------------------------------------------------------

select systemcategorythirdid, referencecode
from ods_pricefix_systemproduct_systemproduct_tmp;

select *
from ods_datasync_goods_platformclassifycontrast_tmp;

select *
from ods_datasync_goods_platform_tmp;

select *
from ods_datasync_goods_platformclassifycontrast_tmp
where platformclassifyid = '33728';


select year, make, model
from ods_datasync_goods_ebay_hot_fitment_data_tmp
where year = 2008
  and make = 'HONDA'
  and model = 'CR-V';

select year, make, model
from ads_data_integration_goods_vcdb_fitment_detail_tmp
where year = 2008
  and upper(make) = 'HONDA'
  and model = 'CR-V';

select year, make, model
from ads_data_integration_goods_vcdb_fitment_detail_tmp
where model = 'CR-V';

select *
from ads_data_integration_goods_vcdb_fitment_detail_tmp
where reference_code = 'BBMX-FC01';

select *
from ads_data_integration_goods_vcdb_fitment_detail_tmp t1
         left join ods_datasync_goods_ebay_hot_fitment_data_tmp t2
                   on upper(t1.make) = t2.make and t1.model = t2.model
where upper(t1.make) = 'HONDA';


select ebay_category_id
from ods_datasync_goods_ebay_hot_fitment_data_tmp
group by ebay_category_id;

select *
from ods_datasync_goods_platformclassify_tmp t1
         left join ods_datasync_goods_platformclassifycontrast_tmp t2 on t1.platformclassifyid = t2.platformclassifyid
where t1.platformclassifyid = 1080;

select *
from ods_datasync_goods_platformclassifycontrast_tmp t1
         left join ods_datasync_goods_platformclassify_tmp t2 on t1.platformclassifyid = t2.platformclassifyid
where t1.platformclassifyid = 1080;



select
--     t1.year
--      , t1.make
--      , t1.model,
t1.ebay_category_name,
t4.systemcategorythirdid
--      , t1.ebay_category_id
--      , t4.systemcategorythirdid
--      , t3.platformcode
from ods_datasync_goods_ebay_hot_fitment_data_tmp t1
         left join ods_datasync_goods_platformclassify_tmp t2
                   on t1.ebay_category_id = t2.platformclassifycode
         left join ods_datasync_goods_platform_tmp t3
                   on t3.PlatformId = t2.PlatformId
         left join ods_datasync_goods_platformclassifycontrast_tmp t4
                   on t4.platformclassifyid = t2.platformclassifyid
group by t1.ebay_category_name, t4.systemcategorythirdid




select * from ods_datasync_goods_platformclassify_tmp t1
left join ods_datasync_goods_platformclassifycontrast_tmp t2
on t1.platformclassifyid = t2.platformclassifyid


