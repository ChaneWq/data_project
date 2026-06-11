USE %hive_db_name%;
-- 昨天的数据插入到在线库存更新的表中
INSERT OVERWRITE TABLE ods_onlineinventoryupdate_supply_supply_config_price
SELECT
    part_number,
    weight,
    price,
    type,
    `current_date`()

FROM ods_inventorycalculation_supply_supply_config_price
WHERE hive_dt = DATE_SUB(`current_date`(), 1);


INSERT OVERWRITE TABLE ods_onlineinventoryupdate_supply_sku_match_code
SELECT
    sku_on_bundle,
    sku_on_bundle_tem,
    sku_on_supply,
    replace_check,
    sku_on_supply_new,
    weight,
    weight_str,
    is_new,
    type,
    lc,
    part_no,
    uid,
    ops_supplier_code,
    `current_date`()
FROM ods_inventorycalculation_supply_sku_match_code
WHERE hive_dt = DATE_SUB(`current_date`(), 1);



INSERT OVERWRITE TABLE ods_onlineinventoryupdate_order_onlinecodecontrast
SELECT
    onlinecodecontrastid,
    shopid,
    shopcode,
    shopname,
    productsku,
    isvalid,
    createman,
    createdatetime,
    trman,
    trdatetime,
    trversion,
    `current_date`()
FROM ods_pricefix_order_onlinecodecontrast
WHERE hive_dt = DATE_SUB(`current_date`(), 1);



INSERT OVERWRITE TABLE ods_onlineinventoryupdate_order_onlinecodecontrastdetail
SELECT
    onlinecodecontrastdetailid,
    onlinecodecontrastid,
    goodsid,
    goodscode,
    goodsname,
    relationno,
    qty,
    createman,
    createdatetime,
    trman,
    trdatetime,
    trversion,
    `current_date`()
FROM ods_pricefix_order_onlinecodecontrastdetail
WHERE hive_dt = DATE_SUB(`current_date`(), 1);


INSERT OVERWRITE TABLE ods_onlineinventoryupdate_supply_suppliergoods
SELECT
    suppliergoodsid,
    suppliercode,
    suppliername,
    referencecode,
    masterlc,
    partno,
    originalpartno,
    weight,
    dimweight,
    shipweight,
    length,
    height,
    width,
    dimensionalunit,
    wey,
    upc,
    brand1,
    brand2,
    inventory,
    otherinventory,
    inventoryoccupy,
    remnantinventory,
    costprice,
    core,
    isvalid,
    activetype,
    inventoryupdatetime,
    currency,
    onsalestatus,
    minimumquantity,
    note,
    createman,
    iscontrastrelation,
    createdatetime,
    trman,
    trdatetime,
    trversion,
    `current_date`()
FROM ods_inventorycalculation_supply_suppliergoods
WHERE hive_dt = DATE_SUB(`current_date`(), 1);



INSERT OVERWRITE TABLE ods_onlineinventoryupdate_supply_supplier
SELECT
    supplierid,
    suppliercode,
    suppliername,
    isvalid,
    profitmonitoringtype,
    ismonthlystatement,
    trackingnopush,
    returnreceiptwarningaging,
    telephone,
    payablemonthlystatement,
    automaticdelivery,
    supplypriceratio,
    particulars,
    note,
    createman,
    createdatetime,
    trman,
    trdatetime,
    trversion,
    `current_date`()
FROM ods_inventorycalculation_supply_supplier
WHERE hive_dt = DATE_SUB(`current_date`(), 1);



INSERT OVERWRITE TABLE ods_onlineinventoryupdate_supply_piesmanagement
SELECT
    piesmanagementid,
    parentaaiaid,
    parentcompany,
    brandowneraaiaid,
    currencycode,
    technicalcontact,
    contactemail,
    submissiontype,
    hazardousmaterialcode,
    brandaaiaid,
    brandname,
    subbrandaaiaid,
    subbrandlabel,
    partnumber,
    acesapplications,
    containertype,
    aaiaproductcategorycode,
    minimumorderquantity,
    minimumorderquantityuom,
    partterminologyid,
    partterminology,
    packageuom,
    quantityofeaches,
    gtin,
    upc,
    dimensionsuom,
    height,
    width,
    length,
    weightsuom,
    weight,
    maintenancetype,
    baseitemid,
    gtinqualifier,
    itemquantitysize,
    itemuom,
    qualifier,
    quantityperapplication,
    qty_uom,
    itemeffectivedate,
    availabledate,
    groupcode,
    subgroup,
    unspsc,
    vmrscode,
    filename,
    checkstatus,
    reason,
    syncstatus,
    createman,
    createdatetime,
    trman,
    trdatetime,
    trversion,
    `current_date`()
FROM ods_inventorycalculation_supply_piesmanagement
WHERE hive_dt = DATE_SUB(`current_date`(), 1);



INSERT OVERWRITE TABLE ods_onlineinventoryupdate_systemproduct_categorythird
SELECT
    categorythirdid,
    categorysecondid,
    categoryfirstid,
    categorythirdreid,
    categorythirdcode,
    categorythirdname,
    sources,
    isvalid,
    note,
    createman,
    createdatetime,
    trman,
    trdatetime,
    trversion,
    `current_date`()
FROM ods_pricefix_systemproduct_categorythird
WHERE hive_dt = DATE_SUB(`current_date`(), 1);


INSERT OVERWRITE TABLE ods_onlineinventoryupdate_systemproduct_multibrandbundleproduct
SELECT
    multibrandbundleproductid,
    multibrandbundleid,
    categoryproductid,
    categorythirdid,
    brandid,
    subbrandid,
    productid,
    qty,
    positioninfoid,
    createman,
    createdatetime,
    trman,
    trdatetime,
    trversion,
    `current_date`()
FROM ods_goodsmonitor_systemproduct_multibrandbundleproduct
WHERE hive_dt = DATE_SUB(`current_date`(), 1);


INSERT OVERWRITE TABLE ods_onlineinventoryupdate_systemproduct_systemproduct
SELECT
    systemproductid,
    systemcategoryfirstid,
    systemcategorysecondid,
    systemcategorythirdid,
    source,
    brandid,
    parttype,
    positioninfoid,
    referencecode,
    produccode,
    title,
    subtitle,
    mpn,
    upc,
    stock,
    price,
    currency,
    length,
    height,
    width,
    sizeunit,
    weight,
    weightunit,
    shortdescription,
    description,
    suppliercode,
    suppliername,
    freight,
    billsstatus,
    billserrorreason,
    trialstaus,
    trialreason,
    isvalid,
    createman,
    createdatetime,
    trman,
    trdatetime,
    trversion,
    `current_date`()
FROM ods_pricefix_systemproduct_systemproduct
WHERE hive_dt = DATE_SUB(`current_date`(), 1);


INSERT OVERWRITE TABLE ods_onlineinventoryupdate_systemproduct_multibrandsystemproductdetail
SELECT
    multibrandsystemproductdetailid,
    multibrandsystemproductid,
    categoryproductid,
    systemcategoryfirstid,
    systemcategorysecondid,
    systemcategorythirdid,
    brandid,
    subbrandid,
    productid,
    qty,
    positioninfoid,
    createman,
    createdatetime,
    trman,
    trdatetime,
    trversion,
    `current_date`()
FROM ods_pricefix_systemproduct_multibrandsystemproductdetail
WHERE hive_dt = DATE_SUB(`current_date`(), 1);

INSERT OVERWRITE TABLE ods_onlineinventoryupdate_systemproduct_multibrandpublishedgoods
SELECT
    multibrandpublishedgoodsid,
    platformid,
    shopid,
    multibrandsystemproductid,
    multibrandpublishedgoodssku,
    itemid,
    olditemid,
    publishedtitle,
    publishedsubtitle,
    fitmentcount,
    totalcost,
    profittype,
    profitmargin,
    platformrate,
    publishedcurrency,
    publishedprice,
    publishedfreight,
    stock,
    publishedinventory,
    billsstatus,
    errorreason,
    imgstatus,
    updateimgtype,
    titlestatus,
    publishedtype,
    publishedstatus,
    pushstatus,
    positioncontent,
    qty,
    packageincluded,
    publisheddescribe,
    publisheddatetime,
    lowershelfdatetime,
    pushman,
    pushdatetime,
    publishednote,
    createman,
    createdatetime,
    trman,
    trdatetime,
    trversion,
    `current_date`()
FROM ods_datasync_systemproduct_multibrandpublishedgoods
WHERE hive_dt = DATE_SUB(`current_date`(), 1);



INSERT OVERWRITE TABLE ods_onlineinventoryupdate_systemproduct_publishedgoods
SELECT
    publishedgoodsid,
    platformid,
    shopid,
    systemproductid,
    publishedgoodssku,
    itemid,
    listingsource,
    publishedtitle,
    publishedsubtitle,
    publishedcurrency,
    publishedprice,
    publishedfreight,
    totalcost,
    profittype,
    profitmargin,
    platformrate,
    publishedinventory,
    publishedstatus,
    billsstatus,
    imgstatus,
    updateimgtype,
    titlestatus,
    errorreason,
    positioncontent,
    qty,
    packageincluded,
    publishedtype,
    publisheddescribe,
    publisheddatetime,
    lowershelfdatetime,
    pushstatus,
    pushman,
    pushdatetime,
    publishednote,
    createman,
    copyitemid,
    createdatetime,
    trman,
    trdatetime,
    trversion,
    `current_date`()
FROM ods_datasync_systemproduct_publishedgoods
WHERE hive_dt = DATE_SUB(`current_date`(), 1);



INSERT OVERWRITE TABLE ods_onlineinventoryupdate_systemproduct_multibrandsystemproduct
SELECT
    multibrandsystemproductid,
    referencecode,
    productcode,
    multibrandbundleid,
    title,
    subtitle,
    mpn,
    upc,
    stock,
    price,
    currency,
    length,
    height,
    width,
    sizeunit,
    weight,
    weightunit,
    shortdescription,
    description,
    suppliercode,
    suppliername,
    freight,
    billsstatus,
    billserrorreason,
    trialstaus,
    trialreason,
    trialtime,
    isvalid,
    createman,
    createdatetime,
    trman,
    trdatetime,
    trversion,
    `current_date`()
FROM ods_pricefix_systemproduct_multibrandsystemproduct
WHERE hive_dt = DATE_SUB(`current_date`(), 1);



INSERT OVERWRITE TABLE ods_onlineinventoryupdate_systemproduct_multibrandsystemproductdetail
SELECT
    multibrandsystemproductdetailid,
    multibrandsystemproductid,
    categoryproductid,
    systemcategoryfirstid,
    systemcategorysecondid,
    systemcategorythirdid,
    brandid,
    subbrandid,
    productid,
    qty,
    positioninfoid,
    createman,
    createdatetime,
    trman,
    trdatetime,
    trversion,
    `current_date`()
FROM ods_pricefix_systemproduct_multibrandsystemproductdetail
WHERE hive_dt = DATE_SUB(`current_date`(), 1);



INSERT OVERWRITE TABLE ods_onlineinventoryupdate_systemproduct_brand
SELECT
    brandid,
    brandreid,
    brandname,
    imageurl,
    parentid,
    parentcompany,
    isvalid,
    note,
    createman,
    createdatetime,
    trman,
    trdatetime,
    trversion,
    `current_date`()
FROM ods_pricefix_systemproduct_brand
WHERE hive_dt = DATE_SUB(`current_date`(), 1);

INSERT OVERWRITE TABLE ods_onlineinventoryupdate_shop_t_platform_shop
SELECT
    id,
    platform_code,
    platform_name,
    shop_code,
    shop_name,
    shop_name_alias,
    max_online_stock,
    inventory_id,
    create_time,
    update_time,
    image_url,
    preposition,
    daily_publication_volume,
    brand_name,
    api_url,
    sku_chain_id,
    sku_code,
    create_user_id,
    update_user_id,
    delete_flag,
    daily_start_time,
    status,
    `current_date`()
FROM ods_skustatistics_shop_t_platform_shop
WHERE hive_dt = DATE_SUB(`current_date`(), 1);


INSERT OVERWRITE TABLE ods_onlineinventoryupdate_shop_shop_contrast
SELECT
    id,
    platform_name,
    platform_code,
    platform_shop_id,
    goods_shop_id,
    goods_shop_code,
    goods_shop_name,
    amazon_shop_id,
    amazon_shop_code,
    amazon_shop_name,
    ebay_shop_id,
    ebay_shop_code,
    ebay_shop_name,
    ops_shop_id,
    ops_shop_code,
    ops_shop_name,
    `current_date`()
FROM ods_pricefix_shop_shop_contrast
WHERE hive_dt = DATE_SUB(`current_date`(), 1);