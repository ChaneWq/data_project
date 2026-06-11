create external table dim_lc_partno
(
    lc            string comment 'lc',
    part_no       string comment 'part_no',
    brandaaiaid   string comment 'brandaaiaid',
    supplier_code string comment '供应商编码',
    supplier_name string comment '供应商名称',
    price         decimal(19, 5) comment '成本',
    weight        decimal(19, 5) comment '重量',
    create_time   timestamp comment '创建时间(part_no创建时间)',
    update_time   timestamp comment '更新时间(成本或重量变动)'
) comment 'lc+partno纬度表_补充重量+成本'
    partitioned by (dt date)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS orc
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');