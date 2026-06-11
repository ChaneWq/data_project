
create external table ods_dbqp_bundlecategoryparttype
(
    BundleCategoryPartTypeId bigint   comment 'BundleCategoryPartTypeID',
    BundleCategoryId         string comment 'BundleCategoryID',
    CategoryThirdId          bigint      comment '三级分类ID',
    CreateMan                string comment '创建人',
    CreateDateTime           timestamp    comment '创建时间',
    TrMan                    string comment '异动人',
    TrDateTime               timestamp    comment '异动时间',
    TrVersion                timestamp   comment '时间戳'
) comment '系统商品图片表'
    partitioned by (dt date)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES ('orc.compress' = 'SNAPPY');

create external table ods_dbqp_bundlecategoryparttype_tmp
(
    BundleCategoryPartTypeId bigint   comment 'BundleCategoryPartTypeID',
    BundleCategoryId         string comment 'BundleCategoryID',
    CategoryThirdId          bigint      comment '三级分类ID',
    CreateMan                string comment '创建人',
    CreateDateTime           timestamp    comment '创建时间',
    TrMan                    string comment '异动人',
    TrDateTime               timestamp    comment '异动时间',
    TrVersion                timestamp   comment '时间戳'
) comment '系统商品图片表'
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES ('orc.compress' = 'SNAPPY');