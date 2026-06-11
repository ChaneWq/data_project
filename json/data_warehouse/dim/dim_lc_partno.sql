USE %hive_db_name%;
WITH old AS (SELECT `if`(lc is null,'',lc) as lc,             -- 1.2进行空值判断返回原字段值或null
                    part_no,
                    brandaaiaid,
                    supplier_code,
                    supplier_name,
                    price,
                    weight,
                    create_time,
                    update_time,
                    dt
             FROM dim_lc_partno
             where dt = (select max(dt) from dim_lc_partno)),    -- 1.1取最近一天的数据
     new AS (SELECT DISTINCT `if`(t2.lc is null, '', t2.lc) as lc,  --  如果t2 lc字段的值为null,就返回空字符串，反之返回lc实际值
                             t2.part_no,
                             SPLIT(t1.parts, '-')[0]        AS brandaaiaid, -- 2.1 返回数组内索引0的元素
                             t2.supplier_code,
                             t2.supplier_name,
                             t1.price,
                             t1.weight,
                             t1.parts
             FROM dws_inventorycalculation_bundle_parts_result t1     -- bundle 明细零件库存结果表
                      LEFT JOIN (SELECT IF(INSTR(lc_part_no, ' ') > 1, SPLIT(lc_part_no, ' ')[0], NULL) AS lc,  -- 按空字符串切分成数组，返回数组索引0的元素
                                        parts,
                                        part_no,
                                        supplier_name,
                                        supplier_code
                                 FROM dwd_inventorycalculation_bundle_parts_detail   -- bundle零件明细表
                                 WHERE hive_dt = date_sub(`current_date`(), 1)) t2
                                ON t2.parts = t1.parts AND t2.supplier_code = t1.supplier_code   -- 按照parts
             WHERE t1.hive_dt = date_sub(`current_date`(), 1)),
     result as (SELECT t1.lc,
                       t1.part_no,
                       t1.brandaaiaid,
                       t1.supplier_code,
                       t1.supplier_name,
                       coalesce(`if`(t1.price is null or t1.price >= 9999 or t1.price <= 0, 0, t1.price),
                                `if`(t2.price is null or t2.price >= 9999 or t2.price <= 0, 0, t2.price), 0) as price,
                       coalesce(`if`(t1.weight is null or t1.weight >= 9999 or t1.weight <= 0, 0, t1.weight),
                                `if`(t2.weight is null or t2.weight >= 9999 or t2.weight <= 0, 0, t2.weight),
                                0)                                                                           as weight,
                       `if`(t2.part_no is null and t2.lc is null and t2.brandaaiaid is null,
                            from_unixtime(unix_timestamp(date_sub(current_date(), 1), 'yyyy-MM-dd') + 18 * 3600),
                            t2.create_time)                                                                  as create_time,
                       `if`(t1.price != t2.price or t1.weight != t2.weight,
                            from_unixtime(unix_timestamp(date_sub(current_date(), 1), 'yyyy-MM-dd') + 18 * 3600),
                            t2.update_time)                                                                  as update_time
                FROM new t1
                         left JOIN old t2
                                   on t2.part_no = t1.part_no
                                       and ((t2.lc = t1.lc) or (t2.lc is null and t1.lc is null)) and
                                      t2.brandaaiaid = t1.brandaaiaid)
insert
overwrite
table
dim_lc_partno
select distinct lc,
                part_no,
                brandaaiaid,
                supplier_code,
                supplier_name,
                price,
                weight,
                create_time,
                `if`(update_time is null,
                     create_time, update_time) as update_time,
                date_sub(`current_date`(), 1)  as dt
from result
where part_no is not null;