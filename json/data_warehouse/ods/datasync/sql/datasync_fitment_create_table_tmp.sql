CREATE EXTERNAL TABLE ods_datasync_systemproduct_bundleebayfitment_tmp
(
    `BundleEbayFitmentId` BIGINT COMMENT 'BundleEbayFitmentId',
    `BundleId`            BIGINT COMMENT 'BundleId',
    `ePID`                STRING COMMENT 'ePID',
    `VehicleOther`        STRING COMMENT 'VehicleOther',
    `Note`                STRING COMMENT 'Note',
    `CreateMan`           STRING COMMENT '创建人',
    `CreateDateTime`      TIMESTAMP COMMENT '创建时间',
    `TrMan`               STRING COMMENT '异动人',
    `TrDateTime`          TIMESTAMP COMMENT '异动时间',
    `TrVersion`           TIMESTAMP COMMENT '时间戳'

) COMMENT 'BundleEbayFitment'
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');



CREATE EXTERNAL TABLE ods_datasync_systemproduct_bundlevcdbfitment_tmp
(
    `BundleVCDBFitmentId` BIGINT COMMENT 'BundleVCDBFitmentId',
    `BundleId`            BIGINT COMMENT 'BundleId',
    `FitmentCode`         STRING COMMENT 'FitmentCode',
    `VehicleOther`        STRING COMMENT 'VehicleOther',
    `Note`                STRING COMMENT 'Note',
    `CreateMan`           STRING COMMENT '创建人',
    `CreateDateTime`      TIMESTAMP COMMENT '创建时间',
    `TrMan`               STRING COMMENT '异动人',
    `TrDateTime`          TIMESTAMP COMMENT '异动时间',
    `TrVersion`           TIMESTAMP COMMENT '时间戳'


) COMMENT 'BundleVCDBFitment'
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');



CREATE EXTERNAL TABLE ods_datasync_systemproduct_ebayfitment_tmp
(
    `EbayFitmentId`    BIGINT COMMENT 'EbayFitmentID',
    `ePID`             STRING COMMENT 'ePID',
    `YEAR`             BIGINT COMMENT 'Year',
    `Make`             STRING COMMENT 'Make',
    `Model`            STRING COMMENT 'Model',
    `DriveType`        STRING COMMENT 'DriveType',
    `Region`           STRING COMMENT 'Region',
    `TRIM`             STRING COMMENT 'Trim',
    `SubModel`         STRING COMMENT 'SubModel',
    `Body`             STRING COMMENT 'Body',
    `NumDoors`         STRING COMMENT 'NumDoors',
    `ENGINE`           STRING COMMENT 'Engine',
    `Liter_Display`    STRING COMMENT 'Liter_Display',
    `CC`               STRING COMMENT 'CC',
    `CID`              STRING COMMENT 'CID',
    `BlockType`        STRING COMMENT 'BlockType',
    `Cylinders`        STRING COMMENT 'Cylinders',
    `FuelTypeName`     STRING COMMENT 'FuelTypeName',
    `CylinderTypeName` STRING COMMENT 'CylinderTypeName',
    `Aspiration`       STRING COMMENT 'Aspiration',
    `VERSION`          STRING COMMENT 'Version',
    `CreateMan`        STRING COMMENT '创建人',
    `CreateDateTime`   TIMESTAMP COMMENT '创建时间',
    `TrMan`            STRING COMMENT '异动人',
    `TrDateTime`       TIMESTAMP COMMENT '异动时间',
    `TrVersion`        TIMESTAMP COMMENT '时间戳'
) COMMENT 'EbayFitment'
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');



CREATE EXTERNAL TABLE ods_datasync_systemproduct_ebayfitment_change_tmp
(
    `EbayFitment_ChangeId` BIGINT COMMENT 'EbayFitment_ChangeId',
    `OperationType`        SMALLINT COMMENT 'OperationType(0:Add;1:Delete;2:Modify)',
    `ePID`                 STRING COMMENT 'ePID',
    `YEAR`                 STRING COMMENT 'Year',
    `YEAR_Old`             STRING COMMENT 'YEAR_Old',
    `Make`                 STRING COMMENT 'Make',
    `Make_Old`             STRING COMMENT 'Make_Old',
    `Model`                STRING COMMENT 'Model',
    `Model_Old`            STRING COMMENT 'Model_Old',
    `DriveType`            STRING COMMENT 'DriveType',
    `DriveType_Old`        STRING COMMENT 'DriveType_Old',
    `Region`               STRING COMMENT 'Region',
    `Region_Old`           STRING COMMENT 'Region_Old',
    `TRIM`                 STRING COMMENT 'Trim',
    `TRIM_Old`             STRING COMMENT 'Trim_Old',
    `SubModel`             STRING COMMENT 'SubModel',
    `SubModel_Old`         STRING COMMENT 'SubModel_Old',
    `Body`                 STRING COMMENT 'Body',
    `Body_Old`             STRING COMMENT 'Body_Old',
    `NumDoors`             STRING COMMENT 'NumDoors',
    `NumDoors_Old`         STRING COMMENT 'NumDoors_Old',
    `ENGINE`               STRING COMMENT 'Engine',
    `ENGINE_Old`           STRING COMMENT 'Engine_Old',
    `Liter_Display`        STRING COMMENT 'Liter_Display',
    `Liter_Display_Old`    STRING COMMENT 'Liter_Display_Old',
    `CC`                   STRING COMMENT 'CC',
    `CC_Old`               STRING COMMENT 'CC_Old',
    `CID`                  STRING COMMENT 'CID',
    `CID_Old`              STRING COMMENT 'CID_Old',
    `BlockType`            STRING COMMENT 'BlockType',
    `BlockType_Old`        STRING COMMENT 'BlockType_Old',
    `Cylinders`            STRING COMMENT 'Cylinders',
    `Cylinders_Old`        STRING COMMENT 'Cylinders_Old',
    `FuelTypeName`         STRING COMMENT 'FuelTypeName',
    `FuelTypeName_Old`     STRING COMMENT 'FuelTypeName_Old',
    `CylinderTypeName`     STRING COMMENT 'CylinderTypeName',
    `CylinderTypeName_Old` STRING COMMENT 'CylinderTypeName_Old',
    `Aspiration`           STRING COMMENT 'Aspiration',
    `Aspiration_Old`       STRING COMMENT 'Aspiration_Old',
    `VERSION`              STRING COMMENT 'Version',
    `VERSION_Old`          STRING COMMENT 'Version_Old',
    `ChangeReason`         STRING COMMENT 'ChangeReason',
    `CreateMan`            STRING COMMENT '创建人',
    `CreateDateTime`       TIMESTAMP COMMENT '创建时间',
    `TrMan`                STRING COMMENT '异动人',
    `TrDateTime`           TIMESTAMP COMMENT '异动时间',
    `TrVersion`            TIMESTAMP COMMENT '时间戳'


) COMMENT 'EbayFitment_Change'
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');



CREATE EXTERNAL TABLE ods_datasync_systemproduct_multibrandbundleebayfitment_tmp
(
    `MultiBrandBundleEbayFitmentId` BIGINT COMMENT 'MultiBrandBundleEbayFitmentId',
    `MultiBrandBundleId`            BIGINT COMMENT 'MultiBrandBundleId',
    `ePID`                          STRING COMMENT 'ePID',
    `VehicleOther`                  STRING COMMENT 'VehicleOther',
    `Note`                          STRING COMMENT 'Note',
    `CreateMan`                     STRING COMMENT '创建人',
    `CreateDateTime`                TIMESTAMP COMMENT '创建时间',
    `TrMan`                         STRING COMMENT '异动人',
    `TrDateTime`                    TIMESTAMP COMMENT '异动时间',
    `TrVersion`                     TIMESTAMP COMMENT '时间戳'


) COMMENT 'MultiBrandBundleEbayFitment'
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');



CREATE EXTERNAL TABLE ods_datasync_systemproduct_multibrandbundlevcdbfitment_tmp
(
    `MultiBrandBundleVCDBFitmentId` BIGINT COMMENT 'MultiBrandBundleVCDBFitmentId',
    `MultiBrandBundleId`            BIGINT COMMENT 'MultiBrandBundleId',
    `FitmentCode`                   STRING COMMENT 'FitmentCode',
    `VehicleOther`                  STRING COMMENT 'VehicleOther',
    `Note`                          STRING COMMENT 'Note',
    `CreateMan`                     STRING COMMENT '创建人',
    `CreateDateTime`                TIMESTAMP COMMENT '创建时间',
    `TrMan`                         STRING COMMENT '异动人',
    `TrDateTime`                    TIMESTAMP COMMENT '异动时间',
    `TrVersion`                     TIMESTAMP COMMENT '时间戳'


) COMMENT 'MultiBrandBundleVCDBFitment'
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');



CREATE EXTERNAL TABLE ods_datasync_systemproduct_multibrandpublishedgoodsebayfitment_tmp
(
    `MultiBrandPublishedGoodsEbayFitmentId` BIGINT COMMENT '跨品牌刊登商品EbayFitmentId',
    `MultiBrandPublishedGoodsId`            BIGINT COMMENT '跨品牌刊登商品Id',
    `ePID`                                  STRING COMMENT 'ePID',
    `YEAR`                                  BIGINT COMMENT 'Year',
    `Make`                                  STRING COMMENT 'Make',
    `Model`                                 STRING COMMENT 'Model',
    `TRIM`                                  STRING COMMENT 'Trim',
    `ENGINE`                                STRING COMMENT 'Engine',
    `Note`                                  STRING COMMENT 'Note',
    `CreateMan`                             STRING COMMENT '创建人',
    `CreateDateTime`                        TIMESTAMP COMMENT '创建时间',
    `TrMan`                                 STRING COMMENT '异动人',
    `TrDateTime`                            TIMESTAMP COMMENT '异动时间',
    `TrVersion`                             TIMESTAMP COMMENT '时间戳'

) COMMENT '跨品牌刊登商品EbayFitment'
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');



CREATE EXTERNAL TABLE ods_datasync_systemproduct_multibrandpublishedgoodsvcdbfitment_tmp
(
    `MultiBrandPublishedGoodsVCDBFitmentId` BIGINT COMMENT '跨品牌刊登商品VCDBFitmentId',
    `MultiBrandPublishedGoodsId`            BIGINT COMMENT '跨品牌刊登商品Id',
    `FitmentCode`                           STRING COMMENT 'FitmentCode',
    `Note`                                  STRING COMMENT 'Note',
    `CreateMan`                             STRING COMMENT '创建人',
    `CreateDateTime`                        TIMESTAMP COMMENT '创建时间',
    `TrMan`                                 STRING COMMENT '异动人',
    `TrDateTime`                            TIMESTAMP COMMENT '异动时间',
    `TrVersion`                             TIMESTAMP COMMENT '时间戳'


) COMMENT '跨品牌刊登商品VCDBFitment'
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');



CREATE EXTERNAL TABLE ods_datasync_systemproduct_productfitment_tmp
(
    `ProductFitmentId` BIGINT COMMENT 'ProductFitmentId',
    `ProductId`        BIGINT COMMENT '商品Id',
    `FitmentCode`      STRING COMMENT 'FitmentCode',
    `PartTypeId`       BIGINT COMMENT 'PartTypeID',
    `PositionId`       BIGINT COMMENT 'PositionId',
    `Qty`              BIGINT COMMENT 'Qty',
    `VehicleOther`     STRING COMMENT 'VehicleOther',
    `IsValid`          SMALLINT COMMENT '状态|0/1,禁用/启用',
    `Note`             STRING COMMENT 'Note',
    `CreateMan`        STRING COMMENT '创建人',
    `CreateDateTime`   TIMESTAMP COMMENT '创建时间',
    `TrMan`            STRING COMMENT '异动人',
    `TrDateTime`       TIMESTAMP COMMENT '异动时间',
    `TrVersion`        TIMESTAMP COMMENT '时间戳'


) COMMENT 'ProductFitment'
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');



CREATE EXTERNAL TABLE ods_datasync_systemproduct_publishedgoodsebayfitment_tmp
(
    `PublishedGoodsEbayFitmentId` BIGINT COMMENT '刊登商品EbayFitmentId',
    `PublishedGoodsId`            BIGINT COMMENT '刊登商品Id',
    `ePID`                        STRING COMMENT 'ePID',
    `YEAR`                        BIGINT COMMENT 'Year',
    `Make`                        STRING COMMENT 'Make',
    `Model`                       STRING COMMENT 'Model',
    `TRIM`                        STRING COMMENT 'Trim',
    `ENGINE`                      STRING COMMENT 'Engine',
    `Note`                        STRING COMMENT 'Note',
    `CreateMan`                   STRING COMMENT '创建人',
    `CreateDateTime`              TIMESTAMP COMMENT '创建时间',
    `TrMan`                       STRING COMMENT '异动人',
    `TrDateTime`                  TIMESTAMP COMMENT '异动时间',
    `TrVersion`                   TIMESTAMP COMMENT '时间戳'


) COMMENT '刊登商品EbayFitment'
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');



CREATE EXTERNAL TABLE ods_datasync_systemproduct_publishedgoodsvcdbfitment_tmp
(
    `PublishedGoodsVCDBFitmentId` BIGINT COMMENT '刊登商品VCDBFitmentId',
    `PublishedGoodsId`            BIGINT COMMENT '刊登商品Id',
    `FitmentCode`                 STRING COMMENT 'FitmentCode',
    `Note`                        STRING COMMENT 'Note',
    `CreateMan`                   STRING COMMENT '创建人',
    `CreateDateTime`              TIMESTAMP COMMENT '创建时间',
    `TrMan`                       STRING COMMENT '异动人',
    `TrDateTime`                  TIMESTAMP COMMENT '异动时间',
    `TrVersion`                   TIMESTAMP COMMENT '时间戳'


) COMMENT '刊登商品VCDBFitment'
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');



CREATE EXTERNAL TABLE ods_datasync_systemproduct_systemproductebayfitment_tmp
(
    `SystemProductEbayFitmentId` BIGINT COMMENT '系统商品EbayFitmentId',
    `SystemProductId`            BIGINT COMMENT '系统商品Id',
    `ePID`                       STRING COMMENT 'ePID',
    `VehicleOther`               STRING COMMENT 'VehicleOther',
    `Note`                       STRING COMMENT 'Note',
    `CreateMan`                  STRING COMMENT '创建人',
    `CreateDateTime`             TIMESTAMP COMMENT '创建时间',
    `TrMan`                      STRING COMMENT '异动人',
    `TrDateTime`                 TIMESTAMP COMMENT '异动时间',
    `TrVersion`                  TIMESTAMP COMMENT '时间戳'


) COMMENT '系统商品EbayFitment'
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');



CREATE EXTERNAL TABLE ods_datasync_systemproduct_systemproductvcdbfitment_tmp
(
    `SystemProductVCDBFitmentId` BIGINT COMMENT '系统商品VCDBFitmentId',
    `SystemProductId`            BIGINT COMMENT '系统商品Id',
    `FitmentCode`                STRING COMMENT 'FitmentCode',
    `VehicleOther`               STRING COMMENT 'VehicleOther',
    `Note`                       STRING COMMENT 'Note',
    `CreateMan`                  STRING COMMENT '创建人',
    `CreateDateTime`             TIMESTAMP COMMENT '创建时间',
    `TrMan`                      STRING COMMENT '异动人',
    `TrDateTime`                 TIMESTAMP COMMENT '异动时间',
    `TrVersion`                  TIMESTAMP COMMENT '时间戳'


) COMMENT '系统商品VCDBFitment'
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');



CREATE EXTERNAL TABLE ods_datasync_systemproduct_vcdbebayfitmentcontrast_tmp
(
    `VCDBEbayFitmentContrastId` BIGINT COMMENT 'VCDBEbayFitmentContrastId',
    `FitmentCode`               STRING COMMENT 'FitmentCode',
    `ePID`                      STRING COMMENT 'ePID',
    `ContrastStatus`            SMALLINT COMMENT 'ContrastStatus:0:Pending;1:Confirm;2:Manual;3:Failure;4:Void',
    `Reason`                    STRING COMMENT 'Reason',
    `ConfirmMan`                STRING COMMENT '确认人',
    `ConfirmDateTime`           TIMESTAMP COMMENT '确认时间',
    `CreateMan`                 STRING COMMENT '创建人',
    `CreateDateTime`            TIMESTAMP COMMENT '创建时间',
    `TrMan`                     STRING COMMENT '异动人',
    `TrDateTime`                TIMESTAMP COMMENT '异动时间',
    `TrVersion`                 TIMESTAMP COMMENT '时间戳'


) COMMENT 'VCDB与EbayFitment对照关系'
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');



CREATE EXTERNAL TABLE ods_datasync_systemproduct_vcdbfitment_tmp
(
    `VCDBFitmentId`        BIGINT COMMENT 'VCDBFitmentID',
    `FitmentCode`          STRING COMMENT 'FitmentCode',
    `BaseVehicleID`        BIGINT COMMENT 'BaseVehicleID',
    `YearID`               BIGINT COMMENT 'YearID',
    `MakeID`               BIGINT COMMENT 'MakeID',
    `MakeName`             STRING COMMENT 'MakeName',
    `ModelID`              BIGINT COMMENT 'ModelID',
    `ModelName`            STRING COMMENT 'ModelName',
    `RegionID`             STRING COMMENT 'RegionID',
    `RegionAbbr`           STRING COMMENT 'RegionAbbr',
    `DriveTypeID`          STRING COMMENT 'DriveTypeID',
    `DriveTypeName`        STRING COMMENT 'DriveTypeName',
    `Trim`                 STRING COMMENT 'Trim',
    `SubModelID`           BIGINT COMMENT 'SubModelID',
    `SubModelName`         STRING COMMENT 'SubModelName',
    `BodyTypeID`           BIGINT COMMENT 'BodyTypeID',
    `BodyTypeName`         STRING COMMENT 'BodyTypeName',
    `BodyNumDoorsID`       BIGINT COMMENT 'BodyNumDoorsID',
    `BodyNumDoors`         STRING COMMENT 'BodyNumDoors',
    `EngineBaseID`         BIGINT COMMENT 'EngineBaseID',
    `EngineBlockId`        BIGINT COMMENT 'EngineBlockID',
    `Engine`               STRING COMMENT 'Engine',
    `Liter`                STRING COMMENT ' Liter',
    `CC`                   STRING COMMENT 'CC',
    `CID`                  STRING COMMENT 'CID',
    `BlockType`            STRING COMMENT 'BlockType',
    `Cylinders`            STRING COMMENT 'Cylinders',
    `FuelTypeID`           BIGINT COMMENT 'FuelTypeID',
    `FuelTypeName`         STRING COMMENT 'FuelTypeName',
    `CylinderHeadTypeID`   BIGINT COMMENT 'CylinderHeadTypeID',
    `CylinderHeadTypeName` STRING COMMENT 'CylinderHeadTypeName',
    `AspirationID`         BIGINT COMMENT 'AspirationID',
    `AspirationName`       STRING COMMENT 'AspirationName',
    `FitmentStatus`        SMALLINT COMMENT 'FitmentStatus:0:Normal;1:Void',
    `CreateMan`            STRING COMMENT '创建人',
    `CreateDateTime`       TIMESTAMP COMMENT '创建时间',
    `TrMan`                STRING COMMENT '异动人',
    `TrDateTime`           TIMESTAMP COMMENT '异动时间',
    `TrVersion`            TIMESTAMP COMMENT '时间戳'

) COMMENT 'VCDBFitment'
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');


CREATE EXTERNAL TABLE ods_datasync_systemproduct_acesmanage_tmp
(
    `ACESManagementId`     BIGINT COMMENT 'ACES管理表Id',
    `CategoryProductId`    BIGINT COMMENT '分类商品Id',
    `BrandId`              BIGINT COMMENT 'BrandID',
    `ProductId`            BIGINT COMMENT '商品Id',
    `PartNo`               STRING COMMENT 'PartNo',
    `PartTypeId`           BIGINT COMMENT 'PartTypeID',
    `BaseVehicleId`        BIGINT COMMENT 'BaseVehicleID',
    `YearId`               BIGINT COMMENT 'YearID',
    `MakeId`               BIGINT COMMENT 'MakeID',
    `MakeName`             STRING COMMENT 'MakeName',
    `ModelId`              BIGINT COMMENT 'ModelID',
    `ModelName`            STRING COMMENT 'ModelName',
    `VehicleTypeId`        BIGINT COMMENT 'VehicleTypeID',
    `VehicleTypeName`      STRING COMMENT 'VehicleTypeName',
    `SubModelId`           BIGINT COMMENT 'SubModelID',
    `SubModelName`         STRING COMMENT 'SubModelName',
    `RegionId`             BIGINT COMMENT 'RegionID',
    `RegionAbbr`           STRING COMMENT 'RegionAbbr',
    `RegionName`           STRING COMMENT 'RegionName',
    `DriveTypeId`          BIGINT COMMENT 'DriveTypeID',
    `DriveTypeName`        STRING COMMENT 'DriveTypeName',
    `BodyNumDoorsId`       BIGINT COMMENT 'BodyNumDoorsID',
    `BodyNumDoors`         STRING COMMENT 'BodyNumDoors',
    `BodyTypeId`           BIGINT COMMENT 'BodyTypeID',
    `BodyTypeName`         STRING COMMENT 'BodyTypeName',
    `CylinderHeadTypeId`   BIGINT COMMENT 'CylinderHeadTypeID',
    `CylinderHeadTypeName` STRING COMMENT 'CylinderHeadTypeName',
    `EngineBaseId`         BIGINT COMMENT 'EngineBaseID',
    `EngineBlockId`        BIGINT COMMENT 'EngineBlockID',
    `Liter`                STRING COMMENT ' Liter',
    `CC`                   STRING COMMENT 'CC',
    `CID`                  STRING COMMENT 'CID',
    `Cylinders`            STRING COMMENT 'Cylinders',
    `BlockType`            STRING COMMENT 'BlockType',
    `AspirationId`         BIGINT COMMENT 'AspirationID',
    `AspirationName`       STRING COMMENT 'AspirationName',
    `FuelTypeId`           BIGINT COMMENT 'FuelTypeID',
    `FuelTypeName`         STRING COMMENT 'FuelTypeName',
    `PositionId`           BIGINT COMMENT 'PositionId',
    `PositionName`         STRING COMMENT 'PositionName',
    `Qty`                  INT COMMENT 'Qty',
    `FileName`             STRING COMMENT 'FileName',
    `SynState`             SMALLINT COMMENT '同步状态|0:Pending;1: Success;2:Failed',
    `CreateMan`            STRING COMMENT '创建人',
    `CreateDateTime`       TIMESTAMP COMMENT '创建时间',
    `TrMan`                STRING COMMENT '异动人',
    `TrDateTime`           TIMESTAMP COMMENT '异动时间',
    `TrVersion`            TIMESTAMP COMMENT '时间戳'

) COMMENT 'ACESManage'
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');;


-- www_gzqp_dbqp_com.acesmanagementdetail definition

CREATE EXTERNAL TABLE ods_datasync_systemproduct_acesmanagementdetail_tmp
(
    `ACESManagementDetailId`       BIGINT COMMENT 'ACESManagementDetailId',
    `ACESManagementId`             BIGINT COMMENT 'ACESManagementId',
    `EngBoreIn`                    STRING COMMENT 'EngBoreIn',
    `EngBoreMetric`                STRING COMMENT 'EngBoreMetric',
    `EngStrokeIn`                  STRING COMMENT 'EngStrokeIn',
    `EngStrokeMetric`              STRING COMMENT 'EngStrokeMetric',
    `EngineDesignationId`          BIGINT COMMENT 'EngineDesignationID',
    `EngineDesignationName`        STRING COMMENT 'EngineDesignationName ',
    `EngineVINId`                  BIGINT COMMENT 'EngineVINID',
    `EngineVINName`                STRING COMMENT 'EngineVINName',
    `EngineMfrId`                  BIGINT COMMENT 'EngineMfrID',
    `EngineMfrName`                STRING COMMENT 'EngineMfrName',
    `ValvesId`                     BIGINT COMMENT 'Valvesid',
    `ValvesPerEngine`              STRING COMMENT 'ValvesPerEngine',
    `IgnitionSystemTypeId`         BIGINT COMMENT 'IgnitionSystemTypeID',
    `IgnitionSystemTypeName`       STRING COMMENT 'IgnitionSystemTypeName',
    `FuelDeliveryTypeId`           BIGINT COMMENT 'FuelDeliveryTypeID',
    `FuelDeliveryTypeName`         STRING COMMENT 'FuelDeliveryTypeName',
    `FuelDeliverySubTypeId`        BIGINT COMMENT 'FuelDeliverySubTypeID',
    `FuelDeliverySubTypeName`      STRING COMMENT 'FuelDeliverySubTypeName',
    `FuelSystemControlTypeId`      BIGINT COMMENT ' FuelSystemControlTypeID',
    `FuelSystemControlTypeName`    STRING COMMENT 'FuelSystemControlTypeName',
    `FuelSystemDesignId`           BIGINT COMMENT 'FuelSystemDesignID',
    `FuelSystemDesignName`         STRING COMMENT 'FuelSystemDesignName',
    `PowerOutputId`                BIGINT COMMENT 'PowerOutputId',
    `HorsePower`                   STRING COMMENT 'HorsePower',
    `KilowattPower`                STRING COMMENT 'KilowattPower',
    `EngineVersionId`              BIGINT COMMENT 'EngineVersionID',
    `EngineVersion`                STRING COMMENT 'EngineVersion',
    `BedLengthId`                  BIGINT COMMENT 'BedLengthID',
    `BedLengthMetric`              STRING COMMENT 'BedLengthMetric',
    `BedLength`                    STRING COMMENT 'BedLength',
    `BedTypeId`                    BIGINT COMMENT 'BedTypeID',
    `BedTypeName`                  STRING COMMENT 'BedTypeName',
    `BrakeABSId`                   BIGINT COMMENT 'BrakeABSID',
    `BrakeABSName`                 STRING COMMENT 'BrakeABSName',
    `BrakeSystemId`                BIGINT COMMENT 'BrakeSystemID',
    `BrakeSystemName`              STRING COMMENT 'BrakeSystemName',
    `RearBrakeTypeId`              BIGINT COMMENT 'RearBrakeTypeID ',
    `RearBrakeTypeName`            STRING COMMENT 'RearBrakeTypeName',
    `FrontBrakeTypeId`             BIGINT COMMENT 'FrontBrakeTypeID',
    `FrontBrakeTypeName`           STRING COMMENT 'FrontBrakeTypeName      ',
    `TransmissionMfrCodeId`        BIGINT COMMENT 'TransmissionMfrCodeID ',
    `TransmissionMfrCode`          STRING COMMENT 'TransmissionMfrCode',
    `TransmissionElecControlledId` BIGINT COMMENT 'TransmissionElecControlledID',
    `ElecControlled`               STRING COMMENT 'ElecControlled',
    `TransmissionMfrId`            BIGINT COMMENT 'TransmissionMfrID',
    `TransmissionMfrName`          STRING COMMENT 'TransmissionMfriName ',
    `TransmissionTypeId`           BIGINT COMMENT 'TransmissionTypeID',
    `TransmissionTypeName`         STRING COMMENT 'TransmissionTypeName',
    `TransmissionControlTypeId`    BIGINT COMMENT 'TransmissionControlTypeID',
    `TransmissionControlTypeName`  STRING COMMENT 'TransmissionControlTypeName ',
    `TransmissionNumSpeedsId`      BIGINT COMMENT 'TransmissionNumSpeedsID',
    `TransmissionNumSpeeds`        STRING COMMENT 'TransmissionNumSpeeds ',
    `MfrBodyCodeId`                BIGINT COMMENT 'MfrBodyCodeID',
    `FrontSpringTypeId`            BIGINT COMMENT 'FrontSpringTypeID',
    `MfrBodyCodeName`              STRING COMMENT 'MfrBodyCodeName',
    `FrontSpringTypeName`          STRING COMMENT 'FrontSpringTypeName',
    `RearSpringTypeId`             BIGINT COMMENT 'RearSpringTypeID',
    `RearSpringName`               STRING COMMENT 'RearSpringName',
    `SteeringTypeId`               BIGINT COMMENT 'SteeringTypeID',
    `SteeringTypeName`             STRING COMMENT 'SteeringTypeName',
    `SteeringSystemId`             BIGINT COMMENT 'SteeringSystemID',
    `SteeringSystemName`           STRING COMMENT 'SteeringSystemName',
    `WheelbaseId`                  BIGINT COMMENT 'WheelbaseID',
    `WheelBase`                    STRING COMMENT 'WheelBase',
    `WheelBaseMetric`              STRING COMMENT 'WheelBaseMetric',
    `MfrLabel`                     STRING COMMENT 'MfrLabel',
    `ACESVerifyState`              SMALLINT COMMENT 'ACES校验状态|0:Unverified（待校验）;1: Verification（校验成功）;2Failed（校验失败）',
    `ACESVerifyInfo`               STRING COMMENT 'ACES校验信息',
    `ACESStatus`                   SMALLINT COMMENT 'ACES状态|0:Normal;1:Discard',
    `BadReason`                    STRING COMMENT 'BadReason',
    `VerifyVersion`                STRING COMMENT '版本号',
    `Note`                         STRING COMMENT '备注',
    `FileName`                     STRING COMMENT 'FileName',
    `CreateMan`                    STRING COMMENT '创建人',
    `CreateDateTime`               TIMESTAMP COMMENT '创建时间',
    `TrMan`                        STRING COMMENT '异动人',
    `TrDateTime`                   TIMESTAMP COMMENT '异动时间',
    `TrVersion`                    TIMESTAMP COMMENT '时间戳'

) COMMENT 'ACESManagementDetail'
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');

create external table if not exists bigdata_dev.ods_datasync_goods_platform_tmp
(
    PlatformId     bigint comment '平台表ID',
    PlatformCode   string comment '平台编码',
    PlatformName   string comment '平台名称',
    PlatformRate   double comment '平台费率',
    ProfitMargin   double comment '利润率',
    IsValid        smallint comment '状态|0/ 1,禁用/ 启用',
    Note           string comment '备注',
    CreateMan      string comment '创建人',
    CreateDateTime timestamp comment '创建时间',
    TrMan          string comment '异动人',
    TrDateTime     timestamp comment '异动时间',
    TrVersion      timestamp comment '时间戳'
)
    comment '平台表'
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');

create external table if not exists ods_datasync_goods_platformclassify_tmp
(
    PlatformClassifyId    bigint comment '平台分类表ID',
    ParentClassifyId      bigint comment '平台父级分类Id',
    PlatformClassifyCode  string comment '平台分类编码',
    PlatformClassifyName  string comment '平台分类名称',
    PlatformClassifyAlias string comment '平台分类别名',
    PlatformId            bigint comment '平台表ID',
    IsValid               smallint comment '状态|0/ 1,禁用/ 启用',
    QUERY                 string comment 'Query',
    CreateMan             string comment '创建人',
    CreateDateTime        timestamp comment '创建时间',
    TrMan                 string comment '异动人',
    TrDateTime            timestamp comment '异动时间',
    TrVersion             timestamp comment '时间戳'
) comment '平台分类表'
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');

create external table if not exists ods_datasync_goods_platformclassifycontrast_tmp
(
    PlatformClassifyContrastId bigint comment '平台分类对照表ID',
    PlatformClassifyId         bigint comment '平台分类表ID',
    SystemCategoryThirdId      bigint comment '系统三级分类ID',
    CreateMan                  string comment '创建人',
    CreateDateTime             timestamp comment '创建时间',
    TrMan                      string comment '异动人',
    TrDateTime                 timestamp comment '异动时间',
    TrVersion                  timestamp comment '时间戳'
)
    comment '平台分类对照表'
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');


create external table ods_datasync_goods_ebay_hot_fitment_data_tmp
(
    site                String,
    make                String,
    model               String,
    year int,
    ebay_category_id int,
    ebay_category_name  String,
    market_competition  String,
    seller_coverage     String,
    seller_sales        String,
    seller_market_share String,
    market_demand_ranking int
) comment ''
    ROW FORMAT DELIMITED FIELDS TERMINATED BY '\001'
    STORED AS ORC
    TBLPROPERTIES (
        'orc.compress' = 'SNAPPY');