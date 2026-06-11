USE %hive_db_name%;


-- 2024-06-03   id=107466006
-- SELECT max(ACESManagementId) FROM ods_datasync_systemproduct_acesmanage_tmp;
INSERT OVERWRITE TABLE ods_datasync_systemproduct_acesmanage
SELECT *,
       DATE_SUB(`current_date`(), 1) AS dt
FROM ods_datasync_systemproduct_acesmanage_tmp;


-- 2024-06-03   id=96646537
-- SELECT max(ACESManagementDetailId) FROM ods_datasync_systemproduct_acesmanagementdetail_tmp;
INSERT OVERWRITE TABLE ods_datasync_systemproduct_acesmanagementdetail
SELECT *,
       DATE_SUB(`current_date`(), 1) AS dt
FROM ods_datasync_systemproduct_acesmanagementdetail_tmp;

-- 2024-05-30   id=1326827402
-- SELECT max(BundleEbayFitmentId) FROM ods_datasync_systemproduct_bundleebayfitment_tmp;
INSERT OVERWRITE TABLE ods_datasync_systemproduct_bundleebayfitment
SELECT *,
       DATE_SUB(`current_date`(), 1) AS dt
FROM ods_datasync_systemproduct_bundleebayfitment_tmp;

-- 2024-06-03   id=255057688
-- SELECT max(BundleVCDBFitmentId) FROM ods_datasync_systemproduct_bundlevcdbfitment_tmp;
INSERT OVERWRITE TABLE ods_datasync_systemproduct_bundlevcdbfitment
SELECT *,
       DATE_SUB(`current_date`(), 1) AS dt
FROM ods_datasync_systemproduct_bundlevcdbfitment_tmp;


-- 2024-05-29   id=311574
-- SELECT max(EbayFitmentId) FROM ods_datasync_systemproduct_ebayfitment_tmp;
INSERT OVERWRITE TABLE ods_datasync_systemproduct_ebayfitment
SELECT *,
       DATE_SUB(`current_date`(), 1) AS dt
FROM ods_datasync_systemproduct_ebayfitment_tmp;

-- 2024-05-29   id=235128
-- SELECT max(EbayFitment_ChangeId) FROM ods_datasync_systemproduct_ebayfitment_change_tmp;
INSERT OVERWRITE TABLE ods_datasync_systemproduct_ebayfitment_change
SELECT *,
       DATE_SUB(`current_date`(), 1) AS dt
FROM ods_datasync_systemproduct_ebayfitment_change_tmp;

-- 2024-05-29   id=15619733
-- SELECT max(MultiBrandBundleEbayFitmentId) FROM ods_datasync_systemproduct_multibrandbundleebayfitment_tmp;
INSERT OVERWRITE TABLE ods_datasync_systemproduct_multibrandbundleebayfitment
SELECT *,
       DATE_SUB(`current_date`(), 1) AS dt
FROM ods_datasync_systemproduct_multibrandbundleebayfitment_tmp;

-- 2024-05-29   id=10382166
-- SELECT max(MultiBrandBundleVCDBFitmentId) FROM ods_datasync_systemproduct_multibrandbundlevcdbfitment_tmp;
INSERT OVERWRITE TABLE ods_datasync_systemproduct_multibrandbundlevcdbfitment
SELECT *,
       DATE_SUB(`current_date`(), 1) AS dt
FROM ods_datasync_systemproduct_multibrandbundlevcdbfitment_tmp;


-- 2024-05-29   id=8053949
-- SELECT max(MultiBrandPublishedGoodsEbayFitmentId) FROM ods_datasync_systemproduct_multibrandpublishedgoodsebayfitment_tmp;
INSERT OVERWRITE TABLE ods_datasync_systemproduct_multibrandpublishedgoodsebayfitment
SELECT *,
       DATE_SUB(`current_date`(), 1) AS dt
FROM ods_datasync_systemproduct_multibrandpublishedgoodsebayfitment_tmp;

-- 2024-05-29   id=9786607
-- SELECT max(MultiBrandPublishedGoodsVCDBFitmentId) FROM ods_datasync_systemproduct_multibrandpublishedgoodsvcdbfitment_tmp;
INSERT OVERWRITE TABLE ods_datasync_systemproduct_multibrandpublishedgoodsvcdbfitment
SELECT *,
       DATE_SUB(`current_date`(), 1) AS dt
FROM ods_datasync_systemproduct_multibrandpublishedgoodsvcdbfitment_tmp;

-- 2024-06-03   id=520922150
-- SELECT max(ProductFitmentId) FROM ods_datasync_systemproduct_productfitment_tmp;
INSERT OVERWRITE TABLE ods_datasync_systemproduct_productfitment
SELECT *,
       DATE_SUB(`current_date`(), 1) AS dt
FROM ods_datasync_systemproduct_productfitment_tmp;

-- 2024-05-30   id=2520996020
-- SELECT max(PublishedGoodsEbayFitmentId) FROM ods_datasync_systemproduct_publishedgoodsebayfitment_tmp;
INSERT OVERWRITE TABLE ods_datasync_systemproduct_publishedgoodsebayfitment
SELECT *,
       DATE_SUB(`current_date`(), 1) AS dt
FROM ods_datasync_systemproduct_publishedgoodsebayfitment_tmp;

-- 2024-05-30   id=3902981298
-- SELECT max(SystemProductEbayFitmentId) FROM ods_datasync_systemproduct_systemproductebayfitment_tmp;
INSERT OVERWRITE TABLE ods_datasync_systemproduct_systemproductebayfitment
SELECT *,
       DATE_SUB(`current_date`(), 1) AS dt
FROM ods_datasync_systemproduct_systemproductebayfitment_tmp;

-- 2024-06-03   id=2141083720
-- SELECT max(SystemProductVCDBFitmentId) FROM ods_datasync_systemproduct_systemproductvcdbfitment_tmp;
INSERT OVERWRITE TABLE ods_datasync_systemproduct_systemproductvcdbfitment
SELECT *,
       DATE_SUB(`current_date`(), 1) AS dt
FROM ods_datasync_systemproduct_systemproductvcdbfitment_tmp;

-- 2024-05-29   id=452198
-- SELECT max(vcdbebayfitmentcontrastid) FROM ods_datasync_systemproduct_vcdbebayfitmentcontrast_tmp;
INSERT OVERWRITE TABLE ods_datasync_systemproduct_vcdbebayfitmentcontrast
SELECT *,
       DATE_SUB(`current_date`(), 1) AS dt
FROM ods_datasync_systemproduct_vcdbebayfitmentcontrast_tmp;

-- 2024-05-29   id=246389
-- SELECT max(VCDBFitmentId) FROM ods_datasync_systemproduct_vcdbfitment_tmp;
INSERT OVERWRITE TABLE ods_datasync_systemproduct_vcdbfitment
SELECT *,
       DATE_SUB(`current_date`(), 1) AS dt
FROM ods_datasync_systemproduct_vcdbfitment_tmp;

-- hive_dt=2024-05-30(已插入到prod)
-- hive_dt=2024-06-04(已插入到prod)
-- hive_dt=2024-06-16(已插入到prod)
-- PublishedGoodsVCDBFitmentId=10529754620
-- SELECT max(PublishedGoodsVCDBFitmentId) FROM ods_datasync_systemproduct_publishedgoodsvcdbfitment;
INSERT INTO TABLE ods_datasync_systemproduct_publishedgoodsvcdbfitment
SELECT *,
       DATE_SUB(`current_date`(), 1) AS dt
FROM ods_datasync_systemproduct_publishedgoodsvcdbfitment_tmp;


-- hive_dt=2024-05-30
-- 同步完成：
-- _01，PublishedGoodsVCDBFitmentId >0 and PublishedGoodsVCDBFitmentId<300000000
-- 数据条数：78864189，已到分区表 hive_dt=2024-05-30
-- _02 (append)，PublishedGoodsVCDBFitmentId >=300000000  and PublishedGoodsVCDBFitmentId<2300000000
-- 数据条数：847760372，已到分区表 hive_dt=2024-06-04
-- _03 (append)，PublishedGoodsVCDBFitmentId >=2300000000 and PublishedGoodsVCDBFitmentId<4300000000
-- 数据条数：772334971，已到分区表 hive_dt=2024-06-04
-- _04 (append)，PublishedGoodsVCDBFitmentId >=4300000000 and PublishedGoodsVCDBFitmentId<5300000000
-- 数据条数=801509714，已插入到分区表 hive_dt=2024-06-16
-- _05 (append)，PublishedGoodsVCDBFitmentId >=5300000000 and PublishedGoodsVCDBFitmentId<6300000000
-- 数据条数=693556671，已插入到分区表 hive_dt=2024-06-16
-- _06 (append)，PublishedGoodsVCDBFitmentId >=6300000000 and PublishedGoodsVCDBFitmentId<7300000000
-- 数据条数=810061716，已插入到分区表 hive_dt=2024-06-16
-- _07 (append)，PublishedGoodsVCDBFitmentId >=7300000000 and PublishedGoodsVCDBFitmentId<8300000000
-- 数据条数=962804608，已插入到分区表 hive_dt=2024-06-16
-- _08 (append)，PublishedGoodsVCDBFitmentId >=8300000000 and PublishedGoodsVCDBFitmentId<9300000000
-- 数据条数=997270224，已插入到分区表 hive_dt=2024-06-16
-- _09 (append)，PublishedGoodsVCDBFitmentId >=9300000000
-- 数据条数=1229160739，已插入到分区表 hive_dt=2024-06-16





--
-- SELECT count(1) FROM ods_datasync_systemproduct_publishedgoodsvcdbfitment
-- where PublishedGoodsVCDBFitmentId >=9300000000