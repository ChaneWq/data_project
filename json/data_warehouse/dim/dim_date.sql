





with dates as (
select date_add("2023-01-01", a.pos) as d
from (select posexplode(split(repeat("o", datediff(`current_date`(), "2023-01-01")), "o"))) a
)

select
    row_number() over(order by 1)    as id
  , d                                as day_yyyy_mm_dd
  , date_format(d, 'yyyyMMdd')       as date_yyyymmdd
  , date_format(d, 'yyyyMM')         as month_yyyymm
  , date_format(d, 'yyyy-MM')        as month_yyyy_mm
  , month(d)                         as month_desc
  , trunc(d,'MM')                    as month_first_day
  , last_day(d)                      as month_last_day
  , dayofmonth(d)                    as day_of_month
  , date_format(d, 'u')              as week_days
  , date_format(d, 'E')              as week_short
  , date_format(d, 'EEEE')           as week_long
  , case when date_format(d, 'u') =1 then '星期一'
         when date_format(d, 'u') =2 then '星期二'
         when date_format(d, 'u') =3 then '星期三'
         when date_format(d, 'u') =4 then '星期四'
         when date_format(d, 'u') =5 then '星期五'
         when date_format(d, 'u') =6 then '星期六'
         when date_format(d, 'u') =7 then '星期日'
    end                              as week_cn
  , weekofyear(d)                    as week_of_year
  , concat(year(date_sub(next_day(d,'monday'),4)), '-', weekofyear(d)) as year_week
  , lpad(ceil(month(d)/3),2,0)       as season
  , year(d)                          as year_desc
from dates
;

