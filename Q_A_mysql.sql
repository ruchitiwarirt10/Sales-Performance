-- Questions and results: MySQL 8.0 version
-- Saved results below come from the original SQLite queries.
-- USE your_database_name;

-- Q1. The quantity of noodle flour sold in 2023
SELECT Group_Product,
       DATE_FORMAT(Posting_Date, '%Y-%m') AS MonthID,
       SUM(Quantity_Total) AS SUM_Quantity
FROM Sale_Order_Batch
WHERE Group_Product = 'NOODLE FLOUR'
  AND YEAR(Posting_Date) = 2023
GROUP BY Group_Product, MonthID
ORDER BY MonthID;

-- Results (SQLite):
-- | Materialdescription   | MonthID   |   SUM_Quantity  |
-- |:----------------------|:----------|---------------: |
-- | NOODLE FLOUR          | 2023-01   |        296910   |
-- | NOODLE FLOUR          | 2023-02   |        297832.5 |
-- | NOODLE FLOUR          | 2023-03   |        484042.4 |
-- | NOODLE FLOUR          | 2023-04   |        388777.5 |
-- | NOODLE FLOUR          | 2023-05   |        621855   |
-- | NOODLE FLOUR          | 2023-06   |        479295   |
-- | NOODLE FLOUR          | 2023-07   |        526815   |
-- | NOODLE FLOUR          | 2023-08   |        576967.5 |
-- | NOODLE FLOUR          | 2023-09   |        578317.5 |
-- | NOODLE FLOUR          | 2023-10   |        541890   |
-- | NOODLE FLOUR          | 2023-11   |        552645   |
-- | NOODLE FLOUR          | 2023-12   |        417735   |


-- Q2. Top 10 customers with the most Products purchases in 2022
SELECT l.Company_name,
       SUM(b.Quantity_Total) AS SUM_Quantity
FROM Sale_Order_Batch AS b
JOIN Sale_Order_List AS l ON b.Customer = l.Sale_Order
WHERE YEAR(b.Posting_Date) = 2022
GROUP BY l.Company_name
ORDER BY SUM_Quantity DESC
LIMIT 10;

-- Results (SQLite):
-- | Company_name |   YEAR |   SUM_Quantity    |
-- |:-------------|-------:|-----------------: |
-- | DY_COMPANY   |    2022 |       2636586    |
-- | CH_COMPANY   |    2022 |       1136317.5  |
-- | IR_COMPANY   |    2022 |       1105820    |
-- | BI_COMPANY   |    2022 |        879525    |
-- | BL_COMPANY   |    2022 |        671745    |
-- | HQ_COMPANY   |    2022 |        618750    |
-- | BT_COMPANY   |    2022 |        592042.5  |
-- | IG_COMPANY   |    2022 |        495630    |
-- | BH_COMPANY   |    2022 |        449100    |
-- | CA_COMPANY   |    2022 |        431597.52 |


-- Q3. Cost price, selling price, and profit in 2023
WITH rm AS (
    SELECT SUBSTRING(Process_Order, 9, 4) AS PO,
           DATE_FORMAT(MIN(Posting_Date), '%Y-%m') AS MonthID,
           SUM(Quantity_Total) AS Quantity,
           SUM(Cost) AS Cost
    FROM Transaction_Table
    WHERE Movement_type IN (261, 262)
    GROUP BY PO
),
fg AS (
    SELECT SUBSTRING(Process_Order, 9, 4) AS PO,
           -SUM(Quantity_Total) AS Quantity,
           -SUM(Cost) AS Cost
    FROM Transaction_Table
    WHERE Movement_type NOT IN (261, 262)
    GROUP BY PO
)
SELECT rm.MonthID,
       ROUND(SUM(rm.Quantity), 2) AS Quantity_RM,
       ROUND(SUM(fg.Quantity), 2) AS Quantity_FG,
       ROUND(SUM(rm.Quantity - fg.Quantity), 2) AS Diff,
       ROUND(SUM(rm.Cost), 2) AS RM_Cost,
       ROUND(SUM(fg.Cost), 2) AS FG_Cost,
       ROUND(SUM(fg.Cost - rm.Cost), 2) AS Profit
FROM rm
JOIN fg ON rm.PO = fg.PO
WHERE rm.MonthID LIKE '2023%'
GROUP BY rm.MonthID
ORDER BY rm.MonthID;

-- Results (SQLite):
-- | MonthID | Quantity_RM | Quantity_FG | Diff       | RM_Cost      | FG_Cost      | Profit      |
-- |---------|-------------|-------------|------------|--------------|--------------|-------------|
-- | 2023-01 | 7657102.25  | 7461143.5   | 195958.75  | 134630890.5  | 137046991.5  | 2416100.97  |
-- | 2023-02 | 5858748.2   | 5707113.5   | 151634.7   | 103205010.6  | 107361976.3  | 4156965.72  |
-- | 2023-03 | 8593895.86  | 8357339.97  | 236555.89  | 151529618.9  | 157590265.1  | 6060646.21  |
-- | 2023-04 | 8572267.08  | 8447285.41  | 124981.67  | 147746928.7  | 159358774.8  | 11611846.1  |
-- | 2023-05 | 10319308.94 | 10107754    | 211554.94  | 176783192.2  | 190244678.5  | 13461486.27 |
-- | 2023-06 | 8955396.48  | 8779719.44  | 175677.04  | 151387816.6  | 165297985.5  | 13910168.82 |
-- | 2023-07 | 10027767.47 | 9834565     | 193202.47  | 162673646.3  | 182758128.2  | 20084481.87 |
-- | 2023-08 | 11017791.02 | 10878489.5  | 139301.52  | 173873267.2  | 200714362.3  | 26841095.17 |
-- | 2023-09 | 10675417.4  | 10495629.89 | 179787.51  | 165709899.8  | 191869422.6  | 26159522.84 |
-- | 2023-10 | 9764250.89  | 9690245.49  | 74005.4    | 151157013.6  | 175932338.6  | 24775325.03 |
-- | 2023-11 | 10499137.76 | 10449469.52 | 49668.24   | 157283391.7  | 165424949.9  | 8141558.17  |
-- | 2023-12 | 8477412.02  | 8472340.63  | 5071.39    | 125722161.1  | 132111089.6  | 6388928.51  |


-- Q4. Traceability inspection of product lot 230621 for food products
WITH t AS (
    SELECT ts.Process_Order,
           SUBSTRING(ts.Process_Order, 9, 4) AS PO,
           ts.Posting_Date, ts.Batch, ts.Quantity_Total,
           ml.Material_Name, oh.Order_Type,
           CASE WHEN ts.Movement_type IN (261, 262) THEN 'GI' ELSE 'GR' END AS Type_Process
    FROM Transaction_Table AS ts
    JOIN Material_list AS ml ON ts.Material = ml.Material_Number
    JOIN Order_Hearder AS oh ON ts.Process_Order = oh.Process_Order
),
pkgr AS (  -- finished products received from packing
    SELECT PO, DATE_FORMAT(MIN(Posting_Date), '%Y-%m') AS MonthID,
           SUBSTRING(Batch, 1, 6) AS Lot, Material_Name AS Product_Name,
           -SUM(Quantity_Total) AS Quantity_Product
    FROM t
    WHERE Order_Type IN (102, 199) AND Type_Process = 'GR'
      AND Material_Name NOT LIKE '%RE%' AND Batch NOT LIKE '%0'
    GROUP BY Process_Order, PO, Product_Name, Lot
    HAVING SUM(Quantity_Total) <> 0
),
pkgi AS (  -- PL issued to packing
    SELECT PO, Material_Name, Batch, SUM(Quantity_Total) AS Quantity
    FROM t
    WHERE Order_Type IN (102, 199) AND Type_Process = 'GI'
      AND Material_Name LIKE 'PL%'
    GROUP BY Process_Order, PO, Material_Name, Batch
    HAVING SUM(Quantity_Total) <> 0
),
pdgr AS (  -- production orders that made the PL
    SELECT PO, Batch
    FROM t
    WHERE Order_Type = 101 AND Type_Process = 'GR'
      AND Material_Name LIKE 'PL%'
    GROUP BY Process_Order, PO, Material_Name, Batch
    HAVING SUM(Quantity_Total) <> 0
),
pdgi AS (  -- raw material issued to production
    SELECT PO, Material_Name, SUBSTRING(Batch, 1, 6) AS Lot,
           SUM(Quantity_Total) AS Quantity
    FROM t
    WHERE Order_Type = 101 AND Type_Process = 'GI'
      AND Material_Name LIKE '%RM%'
    GROUP BY Process_Order, PO, Material_Name, Lot
    HAVING SUM(Quantity_Total) <> 0
)
SELECT pkgr.PO AS PO_Packing, pkgr.MonthID, pkgr.Lot AS Lot_Packing,
       pkgr.Product_Name, pkgr.Quantity_Product,
       pdgr.PO AS PO_PD,
       pkgi.Material_Name AS WIP_Name, pkgi.Batch AS Batch_WIP,
       pkgi.Quantity AS Quantity_WIP,
       pdgi.Material_Name AS RM_Name, pdgi.Lot AS Lot_RM,
       pdgi.Quantity AS Quantity_RM
FROM pkgr
JOIN pkgi ON pkgr.PO = pkgi.PO
JOIN pdgr ON pkgi.Batch = pdgr.Batch
JOIN pdgi ON pdgr.PO = pdgi.PO
WHERE pkgr.Lot = '230621'
  AND pkgr.Product_Name NOT LIKE 'VITAL%'
ORDER BY pkgr.PO, pdgr.PO, pkgi.Batch;

-- Results (SQLite):
-- | PO_Packing | MonthID | Lot_Packing | Product_NAME         | Type | Quantity_Product | PO_PD | WIP_NAME | Batch_WIP    | Quantity_WIP | RM_Name | LOT_RM | Quantity_RM  |
-- |------------|---------|-------------|--------------------  |------|------------------|-------|----------|--------------|--------------|---------|--------|--------------|
-- | 3477       | 2023-06 | 230621      | NOODLE FLOUR 10      | FOOD | 6907.5           | 3550  | PL-11    | 230612002A   | 1791         | RM-18   | 230106 | 12659        |
-- | 3477       | 2023-06 | 230621      | NOODLE FLOUR 10      | FOOD | 6907.5           | 3557  | PL-22    | 230614001A   | 713.5        | RM-6    | 230222 | 78391        |
-- | 3477       | 2023-06 | 230621      | NOODLE FLOUR 10      | FOOD | 6907.5           | 3594  | PL-25    | 230620002A   | 4679.5       | RM-8    | 230316 | 19575        |
-- | 3571       | 2023-06 | 230621      | BISCUITS FLOUR 6     | FOOD | 23062.5          | 3550  | PL-11    | 230612002A   | 21731.5      | RM-18   | 230106 | 12659        |
-- | 3571       | 2023-06 | 230621      | BISCUITS FLOUR 6     | FOOD | 23062.5          | 3556  | PL-1     | 230613003A   | 199          | RM-16   | 220928 | 40612        |
-- | 3606       | 2023-06 | 230621      | NOODLE FLOUR 6       | FOOD | 11250            | 3569  | PL-25    | 230615001A   | 11490.5      | RM-8    | 230313 | 785          |
-- | 3607       | 2023-06 | 230621      | NOODLE FLOUR 9       | FOOD | 11587.5          | 3569  | PL-25    | 230615001A   | 9181         | RM-8    | 230313 | 785          |
-- | 3607       | 2023-06 | 230621      | NOODLE FLOUR 9       | FOOD | 11587.5          | 3594  | PL-25    | 230620002A   | 2655.5       | RM-8    | 230316 | 19575        |
-- | 3610       | 2023-06 | 230621      | ALL PURPOSE FLOUR 31 | FOOD | 29340            | 3542  | PL-18    | 230610001A   | 16439        | RM-22   | 230609 | 56636        |
-- | 3610       | 2023-06 | 230621      | ALL PURPOSE FLOUR 31 | FOOD | 29340            | 3557  | PL-22    | 230614001A   | 3447         | RM-6    | 230222 | 78391        |
-- | 3610       | 2023-06 | 230621      | ALL PURPOSE FLOUR 31 | FOOD | 29340            | 3592  | PL-22    | 230619001A   | 9973.5       | RM-6    | 230222 | 88608        |
-- | 3614       | 2023-06 | 230621      | BISCUITS FLOUR 12    | FOOD | 4700             | 3471  | PL-24    | 230530003A   | 305          | RM-7    | 221028 | 78521        |
-- | 3614       | 2023-06 | 230621      | BISCUITS FLOUR 12    | FOOD | 4700             | 3550  | PL-11    | 230612002A   | 1734.5       | RM-18   | 230106 | 12659        |
-- | 3614       | 2023-06 | 230621      | BISCUITS FLOUR 12    | FOOD | 4700             | 3583  | PL-11    | 230617002A   | 1196.5       | RM-18   | 230112 | 38895.12     |
-- | 3614       | 2023-06 | 230621      | BISCUITS FLOUR 12    | FOOD | 4700             | 3592  | PL-22    | 230619001A   | 739          | RM-6    | 230222 | 88608        |
-- | 3614       | 2023-06 | 230621      | BISCUITS FLOUR 12    | FOOD | 4700             | 3595  | PL-13    | 230620003A   | 293.5        | RM-8    | 230529 | 80540        |
-- | 3614       | 2023-06 | 230621      | BISCUITS FLOUR 12    | FOOD | 4700             | 3602  | PL-24    | 230621001A   | 658.5        | RM-7    | 221028 | 89309        |


-- Q5. How many SKUs of bread are there?
SELECT Material_Name
FROM Material_list
WHERE Material_Name LIKE '%BREAD FLOUR%';

-- Results (SQLite):
-- | Material_Name  |
-- |----------------|
-- | BREAD FLOUR 1  |
-- | BREAD FLOUR 2  |
-- | BREAD FLOUR 3  |
-- | BREAD FLOUR 4  |
-- | BREAD FLOUR 5  |
-- | BREAD FLOUR 6  |
-- | BREAD FLOUR 7  |
-- | BREAD FLOUR 8  |
-- | BREAD FLOUR 9  |
-- | BREAD FLOUR 10 |
-- | BREAD FLOUR 11 |
-- | BREAD FLOUR 12 |
-- | BREAD FLOUR 13 |
-- | BREAD FLOUR 14 |
-- | BREAD FLOUR 15 |
-- | BREAD FLOUR 16 |
-- | BREAD FLOUR 17 |
-- | BREAD FLOUR 18 |
-- | BREAD FLOUR 19 |
-- | BREAD FLOUR 20 |
-- | BREAD FLOUR 21 |
-- | BREAD FLOUR 22 |


-- Q6. Monthly sales of each type of flour in 2022
SELECT CASE
           WHEN ml.Material_Name LIKE '%BREAD%' THEN 'BREAD FLOUR'
           WHEN ml.Material_Name LIKE '%ALL PURPOSE%' THEN 'ALL PURPOSE FLOUR'
           WHEN ml.Material_Name LIKE '%INSTANT%' THEN 'INSTANT NOODLE FLOUR'
           WHEN ml.Material_Name LIKE '%NOODLE%' THEN 'NOODLE FLOUR'
           WHEN ml.Material_Name LIKE '%BISCUITS%' THEN 'BISCUITS FLOUR'
           WHEN ml.Material_Name LIKE '%PIZZA%' THEN 'PIZZA FLOUR'
           WHEN ml.Material_Name LIKE '%SALAPAO%' THEN 'SALAPAO FLOUR'
           WHEN ml.Material_Name LIKE '%CAKE%' THEN 'CAKE FLOUR'
           ELSE 'VITAL FLOUR'
       END AS Type_Flour,
       CASE WHEN ml.Material_Name LIKE 'VITAL%' THEN 'VITAL' ELSE 'FOOD' END AS Type_Product,
       DATE_FORMAT(sb.Posting_Date, '%Y-%m') AS MonthID,
       SUM(sb.Quantity_Total) AS SUM_Quantity
FROM Material_list AS ml
JOIN Sale_Order_Batch AS sb ON ml.Material_Number = sb.Material
WHERE ml.Material_Name LIKE '%FLOUR%'
  AND ml.Material_Name NOT LIKE '%F3%'
  AND ml.Material_Name NOT LIKE '%MIX%'
  AND YEAR(sb.Posting_Date) = 2022
GROUP BY Type_Flour, Type_Product, MonthID
ORDER BY Type_Flour, MonthID;

-- Results (SQLite):
-- | Type_FLOUR       | SUM(SB.Quantity_Total) | Type_Product | MonthID  |
-- |------------------|------------------------|--------------|----------|
-- | ALL PURPOSE FLOUR | 237700                | FOOD         | 2022-01  |
-- | ALL PURPOSE FLOUR | 178707.5              | FOOD         | 2022-02  |
-- | ALL PURPOSE FLOUR | 293785                | FOOD         | 2022-03  |
-- | ALL PURPOSE FLOUR | 114362.5              | FOOD         | 2022-04  |
-- | ALL PURPOSE FLOUR | 206930                | FOOD         | 2022-05  |
-- | ALL PURPOSE FLOUR | 326052.5              | FOOD         | 2022-06  |
-- | ALL PURPOSE FLOUR | 321457.5              | FOOD         | 2022-07  |
-- | ALL PURPOSE FLOUR | 390857.5              | FOOD         | 2022-08  |
-- | ALL PURPOSE FLOUR | 419512.5              | FOOD         | 2022-09  |
-- | ALL PURPOSE FLOUR | 544602.5              | FOOD         | 2022-10  |
-- | ALL PURPOSE FLOUR | 565427.5              | FOOD         | 2022-11  |
-- | ALL PURPOSE FLOUR | 325702.5              | FOOD         | 2022-12  |
-- | BISCUITS FLOUR    | 39847.5               | FOOD         | 2022-01  |
-- | BISCUITS FLOUR    | 96437.5               | FOOD         | 2022-02  |
-- | BISCUITS FLOUR    | 203978.5              | FOOD         | 2022-03  |
-- | BISCUITS FLOUR    | 170222.5              | FOOD         | 2022-04  |
-- | BISCUITS FLOUR    | 365810                | FOOD         | 2022-05  |
-- | BISCUITS FLOUR    | 451045                | FOOD         | 2022-06  |
-- | BISCUITS FLOUR    | 776365                | FOOD         | 2022-07  |
-- | BISCUITS FLOUR    | 803297.5              | FOOD         | 2022-08  |
-- | BISCUITS FLOUR    | 948860                | FOOD         | 2022-09  |
-- | BISCUITS FLOUR    | 734767.5              | FOOD         | 2022-10  |
-- | BISCUITS FLOUR    | 785320                | FOOD         | 2022-11  |
-- | BISCUITS FLOUR    | 545992.5              | FOOD         | 2022-12  |
-- | BREAD FLOUR       | 224930.01             | FOOD         | 2022-01  |
-- | BREAD FLOUR       | 359352.5              | FOOD         | 2022-02  |
-- | BREAD FLOUR       | 240807.5              | FOOD         | 2022-03  |
-- | BREAD FLOUR       | 112792.51             | FOOD         | 2022-04  |
-- | BREAD FLOUR       | 374667.5              | FOOD         | 2022-05  |
-- | BREAD FLOUR       | 460770                | FOOD         | 2022-06  |
-- | BREAD FLOUR       | 315285                | FOOD         | 2022-07  |
-- | BREAD FLOUR       | 314597.5              | FOOD         | 2022-08  |
-- | BREAD FLOUR       | 385497.5              | FOOD         | 2022-09  |
-- | BREAD FLOUR       | 380160                | FOOD         | 2022-10  |
-- | BREAD FLOUR       | 507485                | FOOD         | 2022-11  |
-- | BREAD FLOUR       | 265572.5              | FOOD         | 2022-12  |
-- | NOODLE FLOUR      | 617400                | FOOD         | 2022-01  |
-- | NOODLE FLOUR      | 490275                | FOOD         | 2022-02  |
-- | NOODLE FLOUR      | 597060                | FOOD         | 2022-03  |
-- | NOODLE FLOUR      | 214560                | FOOD         | 2022-04  |
-- | NOODLE FLOUR      | 275400                | FOOD         | 2022-05  |
-- | NOODLE FLOUR      | 382005                | FOOD         | 2022-06  |
-- | NOODLE FLOUR      | 371137.5              | FOOD         | 2022-07  |
-- | NOODLE FLOUR      | 290992.5              | FOOD         | 2022-08  |
-- | NOODLE FLOUR      | 420075                | FOOD         | 2022-09  |
-- | NOODLE FLOUR      | 481500                | FOOD         | 2022-10  |
-- | NOODLE FLOUR      | 580717.5              | FOOD         | 2022-11  |
-- | NOODLE FLOUR      | 411120                | FOOD         | 2022-12  |
-- | PIZZA FLOUR       | 29925                 | FOOD         | 2022-01  |
-- | PIZZA FLOUR       | 20475                 | FOOD         | 2022-02  |
-- | PIZZA FLOUR       | 15750                 | FOOD         | 2022-03  |
-- | PIZZA FLOUR       | 17325                 | FOOD         | 2022-04  |
-- | PIZZA FLOUR       | 19575                 | FOOD         | 2022-05  |
-- | PIZZA FLOUR       | 23625                 | FOOD         | 2022-06  |
-- | PIZZA FLOUR       | 34650                 | FOOD         | 2022-07  |
-- | PIZZA FLOUR       | 34875                 | FOOD         | 2022-08  |
-- | PIZZA FLOUR       | 29925                 | FOOD         | 2022-09  |
-- | PIZZA FLOUR       | 23625                 | FOOD         | 2022-10  |
-- | PIZZA FLOUR       | 28800                 | FOOD         | 2022-11  |
-- | PIZZA FLOUR       | 21600                 | FOOD         | 2022-12  |
-- | VITAL FLOUR       | 30000                 | VITAL        | 2022-01  |
-- | VITAL FLOUR       | 3000                  | VITAL        | 2022-02  |
-- | VITAL FLOUR       | 1500                  | VITAL        | 2022-04  |
-- | VITAL FLOUR       | 192000                | VITAL        | 2022-05  |
-- | VITAL FLOUR       | 91000                 | VITAL        | 2022-10  |
-- | VITAL FLOUR       | 155675                | VITAL        | 2022-11  |
-- | VITAL FLOUR       | 99000                 | VITAL        | 2022-12  |


-- Q7. What type of flour has sold best between 2021 and 2023
SELECT CASE
           WHEN ml.Material_Name LIKE '%BREAD%' THEN 'BREAD FLOUR'
           WHEN ml.Material_Name LIKE '%ALL PURPOSE%' THEN 'ALL PURPOSE FLOUR'
           WHEN ml.Material_Name LIKE '%INSTANT%' THEN 'INSTANT NOODLE FLOUR'
           WHEN ml.Material_Name LIKE '%NOODLE%' THEN 'NOODLE FLOUR'
           WHEN ml.Material_Name LIKE '%BISCUITS%' THEN 'BISCUITS FLOUR'
           WHEN ml.Material_Name LIKE '%PIZZA%' THEN 'PIZZA FLOUR'
           WHEN ml.Material_Name LIKE '%SALAPAO%' THEN 'SALAPAO FLOUR'
           WHEN ml.Material_Name LIKE '%CAKE%' THEN 'CAKE FLOUR'
           ELSE 'VITAL FLOUR'
       END AS Type_Flour,
       YEAR(sb.Posting_Date) AS Sales_Year,
       SUM(sb.Quantity_Total) AS SUM_Quantity
FROM Material_list AS ml
JOIN Sale_Order_Batch AS sb ON ml.Material_Number = sb.Material
WHERE ml.Material_Name LIKE '%FLOUR%'
  AND ml.Material_Name NOT LIKE '%F3%'
  AND ml.Material_Name NOT LIKE '%MIX%'
  AND YEAR(sb.Posting_Date) BETWEEN 2021 AND 2023
GROUP BY Type_Flour, Sales_Year
ORDER BY Sales_Year, SUM_Quantity DESC;

-- Results (SQLite):
-- | Type_FLOUR       | SUM(SB.Quantity_Total) | Type_Product | MonthID |
-- |------------------|------------------------|--------------|---------|
-- | ALL PURPOSE FLOUR| 1928637.43             | FOOD         | 2021    |
-- | ALL PURPOSE FLOUR| 3925097.5              | FOOD         | 2022    |
-- | ALL PURPOSE FLOUR| 3695120.14             | FOOD         | 2023    |
-- | BISCUITS FLOUR   | 580895                 | FOOD         | 2021    |
-- | BISCUITS FLOUR   | 5921943.5              | FOOD         | 2022    |
-- | BISCUITS FLOUR   | 5318690                | FOOD         | 2023    |
-- | BREAD FLOUR      | 2133713.4              | FOOD         | 2021    |
-- | BREAD FLOUR      | 3941917.52             | FOOD         | 2022    |
-- | BREAD FLOUR      | 5043755                | FOOD         | 2023    |
-- | NOODLE FLOUR     | 3143073.49             | FOOD         | 2021    |
-- | NOODLE FLOUR     | 5132242.5              | FOOD         | 2022    |
-- | NOODLE FLOUR     | 5763082.4              | FOOD         | 2023    |
-- | PIZZA FLOUR      | 299452.5               | FOOD         | 2021    |
-- | PIZZA FLOUR      | 300150                 | FOOD         | 2022    |
-- | PIZZA FLOUR      | 305595                 | FOOD         | 2023    |
-- | VITAL FLOUR      | 1752668.46             | VITAL        | 2021    |
-- | VITAL FLOUR      | 572175                 | VITAL        | 2022    |
-- | VITAL FLOUR      | 3250000                | VITAL        | 2023    |

