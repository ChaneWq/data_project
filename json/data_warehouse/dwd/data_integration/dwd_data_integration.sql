INSERT OVERWRITE TABLE dwd_dataintegration_systemproduct_systemproduct_detail
SELECT
    t1.systemproductid                                                 AS systemproductid,
    t1.multibrandsystemproductid                                       AS multibrandsystemproductid,
    t1.referencecode                                                   AS referencecode,
    t1.source                                                          AS source,
    t1.brand                                                           AS brand,
    t1.category                                                        AS category,
    t1.suppliername                                                    AS suppliername,
    t1.price                                                           AS price,
    `if`(t2.systemproductid IS NULL, t3.currency, t2.currency)         AS currency,
    `if`(t2.systemproductid IS NULL, t3.length, t2.length)             AS length,
    `if`(t2.systemproductid IS NULL, t3.height, t2.height)             AS height,
    `if`(t2.systemproductid IS NULL, t3.width, t2.width)               AS width,
    `if`(t2.systemproductid IS NULL, t3.sizeunit, t2.sizeunit)         AS sizeunit,
    `if`(t2.systemproductid IS NULL, t3.weight, t2.weight)             AS weight,
    `if`(t2.systemproductid IS NULL, t3.weightunit, t2.weightunit)     AS weightunit,
    t1.freight                                                         AS freight,
    t1.stock                                                           AS stock,
    t1.isvalid                                                         AS isvalid,
    t1.trialstatus                                                     AS trialstatus,
    t1.billsstatus                                                     AS billsstatus,
    t1.trialreason                                                     AS trialreason,
    t1.billserrorreason                                                AS billserrorreason,
    t1.createdatetime                                                  AS createdatetime,
    `if`(t2.systemproductid IS NULL, t3.createman, t2.createman)       AS createman,
    t1.trdatetime                                                      AS trdatetime,
    `if`(t2.systemproductid IS NULL, t3.trman, t2.trman)               AS trman,
    DATE_SUB(`current_date`(), 1)                                      AS dt


FROM (SELECT *
      FROM dwd_goodsmonitor_systemproduct_bundle_detail
      WHERE hive_dt = '2024-05-15') t1
         LEFT JOIN
     (SELECT
          systemproductid,
          currency,
          length,
          height,
          width,
          sizeunit,
          weight,
          weightunit,
          createman,
          trman
      FROM ods_pricefix_systemproduct_systemproduct
      WHERE hive_dt = '2024-05-10') t2
     ON t1.systemproductid = t2.systemproductid
         LEFT JOIN
     (SELECT
          multibrandsystemproductid,
          currency,
          length,
          height,
          width,
          sizeunit,
          weight,
          weightunit,
          createman,
          trman
      FROM ods_pricefix_systemproduct_multibrandsystemproduct
      WHERE hive_dt = '2024-05-10') t3
     ON t1.multibrandsystemproductid = t3.multibrandsystemproductid;



