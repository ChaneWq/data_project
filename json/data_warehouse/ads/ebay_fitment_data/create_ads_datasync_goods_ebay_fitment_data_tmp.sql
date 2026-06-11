create  table gzqp_bigdata_dev.ads_datasync_goods_ebay_fitment_data_tmp(
                                                                           year Int32,
                                                                           make String,
                                                                           model String,
                                                                           ebay_category_name String,
                                                                           ebay_category_id Int32,
                                                                           systemcategorythirdid Int32,
                                                                           reference_code String
) engine = MergeTree order by year
        SETTINGS index_granularity = 8192
        comment 'ebay数据-三级分类';