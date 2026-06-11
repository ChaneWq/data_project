USE %hive_db_name%;

with
    t_cnt as (
        select
            weekofyear(create_time) week_of_year ,
            count(distinct shop_sku) listing_cnt,
            shop_name,
            trunc(create_time, 'YEAR') year_of_first
        from ads_onlineinventoryupdate_listing_listing_inventory_result_all
        WHERE
            platform = 'Amazon'
          AND published_status = '已刊登'
          AND shop_sku != ''
          AND shop_sku is not null
        group by weekofyear(create_time),shop_name,trunc(create_time, 'YEAR')
    ),
    weekly_data as (select t1.shop_name,
                           listing_cnt,
                           t1.week_of_year                                     week_of_month,
                           date_add(year_of_first, (week_of_year - 1) * 7 - 2) week_start,
                           date_add(year_of_first, (week_of_year - 1) * 7 + 4) week_end
                    from t_cnt t1
    )
insert overwrite table ads_amazon_shop_listing_cnt_weekly
SELECT
    t1.shop_name,
    t1.listing_cnt AS `listing总量`,
    t1.week_of_month AS `第几周`,
    t1.week_start AS `本周开始时间`,
    t1.week_end AS `本周结束时间`,
    t1.listing_cnt - COALESCE(t2.listing_cnt, 0) AS `较上周listing增量`,
    `current_date`() AS `dt`
FROM weekly_data t1
         LEFT JOIN weekly_data t2
                   ON t1.shop_name = t2.shop_name
                       AND t1.week_of_month = t2.week_of_month + 1
ORDER BY t1.shop_name, t1.week_of_month;

INSERT OVERWRITE TABLE ads_amazon_shop_listing_cnt_weekly_tmp
select
    shop_name,
    listing_cnt,
    week_of_month,
    week_start,
    week_end,
    listing_cnt_inc
from ads_amazon_shop_listing_cnt_weekly
where dt = current_date();



