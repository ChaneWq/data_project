# productstock更新库存
UPDATE productstock t1
    INNER JOIN productstock_update t2
    ON t1.ProductId = t2.ProductId AND t1.SupplierName = t2.SupplierName
SET t1.Stock = t2.Stock
WHERE t1.Stock != t2.Stock;

# productstock更新价格
UPDATE productstock t1
    INNER JOIN productstock_update t2
    ON t1.ProductId = t2.ProductId AND t1.SupplierName = t2.SupplierName
SET t1.Price = t2.Price
WHERE t1.Price != t2.Price;

# productstock插入新数据
INSERT INTO productstock
(ProductId,
 SupplierCode,
 SupplierName,
 Price,
 Stock,
 Weight,
 WeightUnit,
 MinOrderQty,
 CreateMan,
 CreateDateTime,
 TrMan,
 TrDateTime,
 TrVersion)
SELECT
    ProductId,
    SupplierCode,
    SupplierName,
    Price,
    Stock,
    Weight,
    WeightUnit,
    MinOrderQty,
    CreateMan,
    CreateDateTime,
    TrMan,
    TrDateTime,
    TrVersion
FROM productstock_update
WHERE ProductStockId = -1;


# product更新库存
UPDATE product t1
    INNER JOIN product_update t2
    ON t1.ProductId = t2.ProductId
SET t1.Stock = t2.Stock
WHERE t1.Stock != t2.Stock;

# product更新价格
UPDATE product t1
    INNER JOIN product_update t2
    ON t1.ProductId = t2.ProductId
SET t1.Price = t2.Price
WHERE t1.Price != t2.Price;
