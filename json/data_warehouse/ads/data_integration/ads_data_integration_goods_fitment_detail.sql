-- ACES车型
-- insert into 以后,要overwrite到tmp中     插入到tmp时要筛选分区
-- 将tmp数据同步到ck中,执行ds任务:ads_data_integration_goods_vcdb_fitment_detail_2_ck
INSERT into TABLE ads_data_integration_goods_vcdb_fitment_detail
SELECT
    t1.ReferenceCode              AS referenceCode,
    t3.FitmentCode                AS fitmentCode,
    t5.YearID                     AS yearId,
    t5.MakeName                   AS makeName,
    t5.ModelName                  AS modelName,
    t5.trim                       AS trim,
    t5.engine                     AS engine,
    t3.note                       AS note,
    t4.positionname               AS position_name,
    DATE_SUB(`current_date`(), 1) AS dt

FROM (SELECT
          SystemProductId,
          ReferenceCode,
          PartType
      FROM ods_pricefix_systemproduct_systemproduct_tmp
      WHERE source = 1) t1
         LEFT JOIN
     (SELECT
          productid,
          referencecode
      FROM ods_datasync_systemproduct_product_tmp) t2
     ON t1.ReferenceCode = t2.ReferenceCode
         LEFT JOIN
     (SELECT
          PositionId,
          Note,
          VehicleOther,
          ProductId,
          FitmentCode,
          IsValid
      FROM ods_datasync_systemproduct_productfitment
      WHERE isvalid = 1) t3
     ON t2.ProductId = t3.ProductId
         LEFT JOIN
     (SELECT
          PositionInfoId,
          positionname
      FROM ods_datasync_systemproduct_positioninfo_tmp) t4
     ON t4.PositionInfoId = t3.PositionId
         LEFT JOIN
     (SELECT
          FitmentCode,
          YearID,
          Trim,
          Engine,
          ModelName,
          MakeName
      FROM ods_datasync_systemproduct_vcdbfitment
      GROUP BY FitmentCode, YearID, Trim, Engine, ModelName, MakeName) t5
     ON t5.FitmentCode = t3.FitmentCode
GROUP BY t1.ReferenceCode, t3.FitmentCode, t5.YearID, t5.MakeName, t5.ModelName,
         t5.trim, t5.engine, t3.note, t4.positionname;


-- bundle车型
INSERT into TABLE ads_data_integration_goods_vcdb_fitment_detail
SELECT

    t1.ReferenceCode              AS reference_code,
    t6.FitmentCode                AS fitment_code,
    t7.YearID                     AS year,
    t7.MakeName                   AS make,
    t7.ModelName                  AS model,
    t7.Trim                       AS trim,
    t7.`Engine`                   AS engine,
    t6.Note                       AS note,
    t8.positionname               AS position_name,
    DATE_SUB(`current_date`(), 1) AS dt
FROM (SELECT
          SystemProductId,
          ReferenceCode,
          PartType
      FROM ods_pricefix_systemproduct_systemproduct_tmp
      WHERE source = 0) t1
         LEFT JOIN
     (SELECT
          BundleSKU,
          BundleId
      FROM ods_datasync_systemproduct_bundle_tmp) t2
     ON t1.ReferenceCode = t2.BundleSKU
         LEFT JOIN
     (SELECT
          BundleId,
          CategoryProductId
      FROM ods_datasync_systemproduct_bundleproduct_tmp) t3
     ON t3.BundleId = t2.BundleId
         LEFT JOIN
     (SELECT
          CategoryProductId,
          ProductId
      FROM ods_pricefix_systemproduct_categoryproduct_tmp) t4
     ON t3.CategoryProductId = t4.CategoryProductId
         LEFT JOIN
     (SELECT
          SystemProductId,
          FitmentCode
      FROM ods_datasync_systemproduct_systemproductvcdbfitment) t5
     ON t5.SystemProductId = t1.SystemProductId
         LEFT JOIN
     (SELECT
          FitmentCode,
          PositionId,
          IsValid,
          VehicleOther,
          Note,
          ProductId
      FROM ods_datasync_systemproduct_productfitment
      WHERE IsValid = 1) t6
     ON t4.ProductId = t6.ProductId AND t5.FitmentCode = t6.FitmentCode
         LEFT JOIN
     (SELECT
          FitmentCode,
          YearID,
          MakeName,
          ModelName,
          Trim,
          Engine
      FROM ods_datasync_systemproduct_vcdbfitment) t7
     ON t7.FitmentCode = t6.FitmentCode
         LEFT JOIN
     (SELECT
          PositionInfoId,
          positionname
      FROM ods_datasync_systemproduct_positioninfo_tmp) t8
     ON t8.PositionInfoId = t6.PositionId
--   AND t1.ReferenceCode IN ('BBGL-24-009294=2')
GROUP BY t1.ReferenceCode, t6.FitmentCode, t7.YearID, t7.MakeName,
         t7.ModelName, t7.Trim, t7.`Engine`, t6.Note, t8.positionname;

-- 多pn
INSERT into TABLE ads_data_integration_goods_vcdb_fitment_detail
SELECT
    t1.ReferenceCode              AS reference_code,
    t3.FitmentCode                AS fitment_code,
    t3.YearID                     AS year,
    t3.MakeName                   AS make,
    t3.ModelName                  AS model,
    t3.Trim                       AS trim,
    t3.`Engine`                   AS engine,
    t2.Note                       AS note,
    t4.positionname               AS position_name,
    DATE_SUB(`current_date`(), 1) AS dt

FROM (SELECT
          PartType,
          PositionInfoId,
          ReferenceCode,
          SystemProductId
      FROM ods_pricefix_systemproduct_systemproduct_tmp
      WHERE source = 2) t1
         LEFT JOIN
     (SELECT
          Note,
          SystemProductId,
          FitmentCode
      FROM ods_datasync_systemproduct_systemproductvcdbfitment) t2
     ON t2.SystemProductId = t1.SystemProductId
         LEFT JOIN
     (SELECT
          YearID,
          MakeName,
          ModelName,
          FitmentCode,
          Trim,
          Engine
      FROM ods_datasync_systemproduct_vcdbfitment) t3
     ON t3.FitmentCode = t2.FitmentCode
         LEFT JOIN
     (SELECT
          PositionInfoId,
          positionname
      FROM ods_datasync_systemproduct_positioninfo_tmp) t4
     ON t4.PositionInfoId = t1.positioninfoid
-- WHERE t1.ReferenceCode IN ('FQPX-20-6016-00=1,FQPX-20-6015-00=1')
GROUP BY t1.ReferenceCode, t3.FitmentCode, t3.YearID, t3.MakeName, t3.ModelName,
         t3.Trim, t3.`Engine`, t2.Note, t4.positionname;

-- 多品牌
INSERT into TABLE ads_data_integration_goods_vcdb_fitment_detail
SELECT
    t1.ReferenceCode              AS reference_code,
    t5.FitmentCode                AS fitment_code,
    t6.YearID                     AS year,
    t6.MakeName                   AS make,
    t6.ModelName                  AS model,
    t6.Trim                       AS trim,
    t6.`Engine`                   AS engine,
    t5.Note                       AS note,
    t7.positionname               AS position_name,
    DATE_SUB(`current_date`(), 1) AS dt
FROM (SELECT
          MultiBrandBundleId,
          ReferenceCode
      FROM ods_pricefix_systemproduct_multibrandsystemproduct_tmp) t1
         LEFT JOIN
     (SELECT
          BundleSKU,
          BundleId
      FROM ods_datasync_systemproduct_bundle_tmp) t2
     ON t1.ReferenceCode = t2.BundleSKU
         LEFT JOIN
     (SELECT
          BundleId,
          CategoryProductId
      FROM ods_datasync_systemproduct_bundleproduct_tmp) t3
     ON t3.BundleId = t2.BundleId
         LEFT JOIN
     (SELECT
          CategoryProductId,
          ProductId
      FROM ods_pricefix_systemproduct_categoryproduct_tmp) t4
     ON t3.CategoryProductId = t4.CategoryProductId
         LEFT JOIN
     (SELECT
          ProductId,
          IsValid,
          FitmentCode,
          PositionId,
          VehicleOther,
          Note
      FROM ods_datasync_systemproduct_productfitment) t5
     ON t4.ProductId = t5.ProductId AND t5.IsValid = 1
         LEFT JOIN
     (SELECT
          YearID,
          MakeName,
          Engine,
          Trim,
          ModelName,
          FitmentCode
      FROM ods_datasync_systemproduct_vcdbfitment) t6
     ON t6.FitmentCode = t5.FitmentCode
         LEFT JOIN
     (SELECT
          PositionInfoId,
          positionname
      FROM ods_datasync_systemproduct_positioninfo_tmp) t7
     ON t7.PositionInfoId = t5.PositionId
WHERE t5.FitmentCode IS NOT NULL
GROUP BY t1.ReferenceCode, t5.FitmentCode, t6.YearID, t6.MakeName, t6.ModelName,
         t6.Trim, t6.`Engine`, t5.Note, t7.positionname;