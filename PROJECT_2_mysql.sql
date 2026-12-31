-- Wheat Flour Data Analysis: MySQL 8.0 version
-- Select your database first:  USE your_database_name;

-- Q1. Noodle flour quantity sold per month in 2023
SELECT Group_Product,
       DATE_FORMAT(Posting_Date, '%Y-%m') AS MonthID,
       SUM(Quantity_Total) AS SUM_Quantity
FROM Sale_Order_Batch
WHERE Group_Product = 'NOODLE FLOUR'
  AND YEAR(Posting_Date) = 2023
GROUP BY Group_Product, MonthID
ORDER BY MonthID;

-- Q2. Top 10 customers by quantity in 2022
SELECT l.Company_name,
       SUM(b.Quantity_Total) AS SUM_Quantity
FROM Sale_Order_Batch AS b
JOIN Sale_Order_List AS l ON b.Customer = l.Sale_Order
WHERE YEAR(b.Posting_Date) = 2022
GROUP BY l.Company_name
ORDER BY SUM_Quantity DESC
LIMIT 10;

-- Q3. Raw material cost, finished goods cost and difference, 2023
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

-- Q4. Traceability of food lot 230621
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

-- Q5. Bread flour SKUs
SELECT Material_Name
FROM Material_list
WHERE Material_Name LIKE '%BREAD FLOUR%';

-- Q6. Monthly quantity sold by flour type, 2022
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

-- Q7. Quantity by flour type per year, 2021 to 2023 (best seller first)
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
