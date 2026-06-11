USE %hive_db_name%;

INSERT OVERWRITE TABLE ods_pricefix_listing_listing_online
SELECT *,
       DATE_SUB(`current_date`(), 1) AS dt
FROM ods_pricefix_listing_listing_online_tmp;

INSERT OVERWRITE TABLE ods_pricefix_order_initialorder
SELECT *,
       DATE_SUB(`current_date`(), 1) AS dt
FROM ods_pricefix_order_initialorder_tmp;


INSERT OVERWRITE TABLE ods_pricefix_order_initialorderdetail
SELECT *,
       DATE_SUB(`current_date`(), 1) AS dt
FROM ods_pricefix_order_initialorderdetail_tmp;

INSERT OVERWRITE TABLE ods_pricefix_order_onlinecodecontrast
SELECT *,
       DATE_SUB(`current_date`(), 1) AS dt
FROM ods_pricefix_order_onlinecodecontrast_tmp;


INSERT OVERWRITE TABLE ods_pricefix_order_onlinecodecontrastdetail
SELECT *,
       DATE_SUB(`current_date`(), 1) AS dt
FROM ods_pricefix_order_onlinecodecontrastdetail_tmp;

INSERT OVERWRITE TABLE ods_pricefix_order_salesinvoice
SELECT *,
       DATE_SUB(`current_date`(), 1) AS dt
FROM ods_pricefix_order_salesinvoice_tmp;


INSERT OVERWRITE TABLE ods_pricefix_order_salesinvoicedetail
SELECT *,
       DATE_SUB(`current_date`(), 1) AS dt
FROM ods_pricefix_order_salesinvoicedetail_tmp;

INSERT OVERWRITE TABLE ods_pricefix_order_salesorder
SELECT *,
       DATE_SUB(`current_date`(), 1) AS dt
FROM ods_pricefix_order_salesorder_tmp;


INSERT OVERWRITE TABLE ods_pricefix_order_salesorderdetail
SELECT *,
       DATE_SUB(`current_date`(), 1) AS dt
FROM ods_pricefix_order_salesorderdetail_tmp;


INSERT OVERWRITE TABLE ods_pricefix_supply_supply_inventory
SELECT *,
       DATE_SUB(`current_date`(), 1) AS dt
FROM ods_pricefix_supply_supply_inventory_tmp;

INSERT OVERWRITE TABLE ods_pricefix_systemproduct_brand
SELECT *,
       DATE_SUB(`current_date`(), 1) AS dt
FROM ods_pricefix_systemproduct_brand_tmp;

INSERT OVERWRITE TABLE ods_pricefix_systemproduct_categoryproduct
SELECT *,
       DATE_SUB(`current_date`(), 1) AS dt
FROM ods_pricefix_systemproduct_categoryproduct_tmp;


INSERT OVERWRITE TABLE ods_pricefix_systemproduct_categorythird
SELECT *,
       DATE_SUB(`current_date`(), 1) AS dt
FROM ods_pricefix_systemproduct_categorythird_tmp;

INSERT OVERWRITE TABLE ods_pricefix_systemproduct_multibrandsystemproduct
SELECT *,
       DATE_SUB(`current_date`(), 1) AS dt
FROM ods_pricefix_systemproduct_multibrandsystemproduct_tmp;


INSERT OVERWRITE TABLE ods_pricefix_systemproduct_multibrandsystemproductdetail
SELECT *,
       DATE_SUB(`current_date`(), 1) AS dt
FROM ods_pricefix_systemproduct_multibrandsystemproductdetail_tmp;


INSERT OVERWRITE TABLE ods_pricefix_systemproduct_systemproduct
SELECT *,
       DATE_SUB(`current_date`(), 1) AS dt
FROM ods_pricefix_systemproduct_systemproduct_tmp;



INSERT OVERWRITE TABLE ods_pricefix_systemproduct_systemproductcategoryproduct
SELECT *,
       DATE_SUB(`current_date`(), 1) AS dt
FROM ods_pricefix_systemproduct_systemproductcategoryproduct_tmp;


INSERT OVERWRITE TABLE ods_pricefix_shop_shop_contrast
SELECT *,
       DATE_SUB(`current_date`(), 1) AS dt
FROM ods_pricefix_shop_shop_contrast_tmp;


INSERT OVERWRITE TABLE ods_pricefix_order_order_bill_detail
SELECT *,
       DATE_SUB(`current_date`(), 1) AS dt
FROM ods_pricefix_order_order_bill_detail_tmp
WHERE client_ordercode!='0';


INSERT OVERWRITE TABLE ods_pricefix_goods_hot_bundle
SELECT *,
       DATE_SUB(`current_date`(), 1) AS dt
FROM ods_pricefix_goods_hot_bundle_tmp
WHERE bundle != '0';

INSERT OVERWRITE TABLE ods_pricefix_supply_new_supplier_profit_rate
SELECT *,
       DATE_SUB(`current_date`(), 1) AS dt
FROM ods_pricefix_supply_new_supplier_profit_rate_tmp
WHERE platform != '0';


INSERT OVERWRITE TABLE ods_pricefix_supply_free_freight_supplier
SELECT *,
       DATE_SUB(`current_date`(), 1) AS dt
FROM ods_pricefix_supply_free_freight_supplier_tmp
WHERE supplier_name != '0';



INSERT OVERWRITE TABLE ods_pricefix_order_bills_ebay
SELECT *,
       DATE_SUB(`current_date`(), 1) AS dt
FROM ods_pricefix_order_bills_ebay_tmp
WHERE transaction_creation_date != 'Transaction creation date';


INSERT OVERWRITE TABLE ods_pricefix_order_bills_amazon
SELECT *,
       DATE_SUB(`current_date`(), 1) AS dt
FROM ods_pricefix_order_bills_amazon_tmp
WHERE transaction_creation_date != '日期';

INSERT OVERWRITE TABLE ods_pricefix_order_bills_walmart
SELECT *,
       DATE_SUB(`current_date`(), 1) AS dt
FROM ods_pricefix_order_bills_walmart_tmp
WHERE transaction_date_time != 'Transaction Date Time';

INSERT OVERWRITE TABLE ods_pricefix_supply_new_supplier_profit_rate_sync
SELECT *
FROM ods_pricefix_supply_new_supplier_profit_rate_tmp
WHERE platform != '0';



