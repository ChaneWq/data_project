
-- (已完成)
INSERT OVERWRITE TABLE bigdata_prod.ods_datasync_systemproduct_bundleebayfitment
SELECT * FROM bigdata_dev.ods_datasync_systemproduct_bundleebayfitment;

-- (已完成)
INSERT OVERWRITE TABLE bigdata_prod.ods_datasync_systemproduct_ebayfitment
SELECT * FROM bigdata_dev.ods_datasync_systemproduct_ebayfitment;

-- (已完成)
INSERT OVERWRITE TABLE bigdata_prod.ods_datasync_systemproduct_ebayfitment_change
SELECT * FROM bigdata_dev.ods_datasync_systemproduct_ebayfitment_change;

-- (已完成)
INSERT OVERWRITE TABLE bigdata_prod.ods_datasync_systemproduct_multibrandbundleebayfitment
SELECT * FROM bigdata_dev.ods_datasync_systemproduct_multibrandbundleebayfitment;

-- (已完成)
INSERT OVERWRITE TABLE bigdata_prod.ods_datasync_systemproduct_multibrandbundlevcdbfitment
SELECT * FROM bigdata_dev.ods_datasync_systemproduct_multibrandbundlevcdbfitment;

-- (已完成)
INSERT OVERWRITE TABLE bigdata_prod.ods_datasync_systemproduct_multibrandpublishedgoodsebayfitment
SELECT * FROM bigdata_dev.ods_datasync_systemproduct_multibrandpublishedgoodsebayfitment;

-- (已完成)
INSERT OVERWRITE TABLE bigdata_prod.ods_datasync_systemproduct_multibrandpublishedgoodsvcdbfitment
SELECT * FROM bigdata_dev.ods_datasync_systemproduct_multibrandpublishedgoodsvcdbfitment;

-- (已完成)
INSERT OVERWRITE TABLE bigdata_prod.ods_datasync_systemproduct_systemproductebayfitment
SELECT * FROM bigdata_dev.ods_datasync_systemproduct_systemproductebayfitment;

-- (已完成)
INSERT OVERWRITE TABLE bigdata_prod.ods_datasync_systemproduct_vcdbebayfitmentcontrast
SELECT * FROM bigdata_dev.ods_datasync_systemproduct_vcdbebayfitmentcontrast;

-- (已完成)
INSERT OVERWRITE TABLE bigdata_prod.ods_datasync_systemproduct_vcdbfitment
SELECT * FROM bigdata_dev.ods_datasync_systemproduct_vcdbfitment;

-- (已完成)
INSERT OVERWRITE TABLE bigdata_prod.ods_datasync_systemproduct_publishedgoodsebayfitment
SELECT * FROM bigdata_dev.ods_datasync_systemproduct_publishedgoodsebayfitment;

-- (已完成)
INSERT OVERWRITE TABLE bigdata_prod.ods_datasync_systemproduct_acesmanagementdetail
SELECT * FROM bigdata_dev.ods_datasync_systemproduct_acesmanagementdetail;

-- (已完成)
INSERT OVERWRITE TABLE bigdata_prod.ods_datasync_systemproduct_acesmanage
SELECT * FROM bigdata_dev.ods_datasync_systemproduct_acesmanage;

-- (已完成)
INSERT OVERWRITE TABLE bigdata_prod.ods_datasync_systemproduct_bundlevcdbfitment
SELECT * FROM bigdata_dev.ods_datasync_systemproduct_bundlevcdbfitment;

-- (已完成)
INSERT OVERWRITE TABLE bigdata_prod.ods_datasync_systemproduct_productfitment
SELECT * FROM bigdata_dev.ods_datasync_systemproduct_productfitment;

-- (已完成)
INSERT OVERWRITE TABLE bigdata_prod.ods_datasync_systemproduct_systemproductvcdbfitment
SELECT * FROM bigdata_dev.ods_datasync_systemproduct_systemproductvcdbfitment;

--------------------------------------------------------------------------------------------------
-- (已完成)
INSERT OVERWRITE TABLE bigdata_prod.ods_datasync_systemproduct_publishedgoodsvcdbfitment
SELECT * FROM bigdata_dev.ods_datasync_systemproduct_publishedgoodsvcdbfitment
WHERE hive_dt='2024-05-30';

-- (已完成)
INSERT INTO TABLE bigdata_prod.ods_datasync_systemproduct_publishedgoodsvcdbfitment
SELECT * FROM bigdata_dev.ods_datasync_systemproduct_publishedgoodsvcdbfitment
WHERE PublishedGoodsVCDBFitmentId >=300000000  and PublishedGoodsVCDBFitmentId<2300000000;

-- (已完成)
INSERT INTO TABLE bigdata_prod.ods_datasync_systemproduct_publishedgoodsvcdbfitment
SELECT * FROM bigdata_dev.ods_datasync_systemproduct_publishedgoodsvcdbfitment
WHERE PublishedGoodsVCDBFitmentId >=2300000000 and PublishedGoodsVCDBFitmentId<4300000000;

-- (已完成)
INSERT INTO TABLE bigdata_prod.ods_datasync_systemproduct_publishedgoodsvcdbfitment
SELECT * FROM bigdata_dev.ods_datasync_systemproduct_publishedgoodsvcdbfitment
WHERE PublishedGoodsVCDBFitmentId >=4300000000 and PublishedGoodsVCDBFitmentId<5300000000;

-- (已完成)
INSERT INTO TABLE bigdata_prod.ods_datasync_systemproduct_publishedgoodsvcdbfitment
SELECT * FROM bigdata_dev.ods_datasync_systemproduct_publishedgoodsvcdbfitment
WHERE PublishedGoodsVCDBFitmentId >=5300000000 and PublishedGoodsVCDBFitmentId<6300000000;

-- (已完成)
INSERT INTO TABLE bigdata_prod.ods_datasync_systemproduct_publishedgoodsvcdbfitment
SELECT * FROM bigdata_dev.ods_datasync_systemproduct_publishedgoodsvcdbfitment
WHERE PublishedGoodsVCDBFitmentId >=6300000000 and PublishedGoodsVCDBFitmentId<7300000000;

-- (已完成)
INSERT INTO TABLE bigdata_prod.ods_datasync_systemproduct_publishedgoodsvcdbfitment
SELECT * FROM bigdata_dev.ods_datasync_systemproduct_publishedgoodsvcdbfitment
WHERE PublishedGoodsVCDBFitmentId >=7300000000 and PublishedGoodsVCDBFitmentId<8300000000;

-- (已完成)
INSERT INTO TABLE bigdata_prod.ods_datasync_systemproduct_publishedgoodsvcdbfitment
SELECT * FROM bigdata_dev.ods_datasync_systemproduct_publishedgoodsvcdbfitment
WHERE PublishedGoodsVCDBFitmentId >=8300000000 and PublishedGoodsVCDBFitmentId<9300000000;

-- (已完成)
INSERT INTO TABLE bigdata_prod.ods_datasync_systemproduct_publishedgoodsvcdbfitment
SELECT * FROM bigdata_dev.ods_datasync_systemproduct_publishedgoodsvcdbfitment
WHERE PublishedGoodsVCDBFitmentId >=9300000000;



SELECT max(PublishedGoodsVCDBFitmentId) FROM bigdata_prod.ods_datasync_systemproduct_publishedgoodsvcdbfitment;

SELECT max(PublishedGoodsVCDBFitmentId) FROM bigdata_dev.ods_datasync_systemproduct_publishedgoodsvcdbfitment
WHERE
PublishedGoodsVCDBFitmentId >=9300000000
;

SELECT count(1) FROM bigdata_prod.ods_datasync_systemproduct_publishedgoodsvcdbfitment
WHERE
PublishedGoodsVCDBFitmentId >=9300000000
;

SELECT count(1) FROM bigdata_dev.ods_datasync_systemproduct_publishedgoodsvcdbfitment
WHERE
PublishedGoodsVCDBFitmentId >=9300000000
;



