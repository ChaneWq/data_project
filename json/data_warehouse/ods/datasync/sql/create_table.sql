create external table ods_dbqp_systemproductimage
(
    systemproductimageid bigint comment '系统商品图片Id',
    systemproductid      bigint comment '系统商品Id',
    imageurl             string comment '图片地址',
    filename             string comment '文件名称',
    ismainpicture        tinyint comment 'MainPicture：0/ 1：No/ Yes ',
    imageheight          int comment '图片高度',
    imagewidth           int comment '图片宽度',
    createman            string comment '创建人',
    createdatetime       timestamp comment '创建时间',
    trman                string comment '异动人',
    trdatetime           timestamp comment '异动时间',
    trversion            timestamp comment '时间戳'
) comment '系统商品图片表'
    partitioned by (dt date)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES ('orc.compress' = 'SNAPPY');

create external table ods_dbqp_systemproductimage_tmp
(
    systemproductimageid bigint comment '系统商品图片Id',
    systemproductid      bigint comment '系统商品Id',
    imageurl             string comment '图片地址',
    filename             string comment '文件名称',
    ismainpicture        tinyint comment 'MainPicture：0/ 1：No/ Yes ',
    imageheight          int comment '图片高度',
    imagewidth           int comment '图片宽度',
    createman            string comment '创建人',
    createdatetime       timestamp comment '创建时间',
    trman                string comment '异动人',
    trdatetime           timestamp comment '异动时间',
    trversion            timestamp comment '时间戳'
) comment '系统商品图片表'
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES ('orc.compress' = 'SNAPPY');

create external table ods_dbqp_multibrandsystemproductimage
(
    multibrandsystemproductimageid bigint comment '多品牌系统商品图片Id',
    multibrandsystemproductid      bigint comment '多品牌系统商品Id',
    imageurl                       string comment '图片地址',
    filename                       string comment '文件名称',
    ismainpicture                  tinyint comment 'MainPicture：0/ 1：No/ Yes ',
    imageheight                    int comment '图片高度',
    imagewidth                     int comment '图片宽度',
    createman                      string comment '创建人',
    createdatetime                 timestamp comment '创建时间',
    trman                          string comment '异动人',
    trdatetime                     timestamp comment '异动时间',
    trversion                      timestamp comment '时间戳'
) comment '系统商品图片表'
    partitioned by (dt date)
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES ('orc.compress' = 'SNAPPY');

create external table ods_dbqp_multibrandsystemproductimage_tmp
(
    multibrandsystemproductimageid bigint comment '多品牌系统商品图片Id',
    multibrandsystemproductid      bigint comment '多品牌系统商品Id',
    imageurl                       string comment '图片地址',
    filename                       string comment '文件名称',
    ismainpicture                  tinyint comment 'MainPicture：0/ 1：No/ Yes ',
    imageheight                    int comment '图片高度',
    imagewidth                     int comment '图片宽度',
    createman                      string comment '创建人',
    createdatetime                 timestamp comment '创建时间',
    trman                          string comment '异动人',
    trdatetime                     timestamp comment '异动时间',
    trversion                      timestamp comment '时间戳'
) comment '系统商品图片表'
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES ('orc.compress' = 'SNAPPY');