/*==============================================================================
  02 Aggregates GroupBy Having  |  Author: Aradhya Rajesh Kesarkar
  Aggregates, GROUP BY, HAVING and order of execution
  Tool: Microsoft SQL Server (T-SQL)
==============================================================================*/

USE [Sales Database];
GO


/*==============================================================================
  1. AGGREGATES, GROUP BY, HAVING  (Sales table)
==============================================================================*/

SELECT SUM(Quantity) AS [Total Quantity] FROM dbo.Sales;

SELECT SUM(Quantity) AS [Total Quantity], SUM(TotalAmount) AS [Sum of Amount] FROM dbo.Sales;

SELECT AVG(Quantity) AS [Avg Quantity], AVG(TotalAmount) AS [Avg Amount] FROM dbo.Sales;

-- Totals and averages per product
SELECT ProductID,
       SUM(Quantity)    AS [Total Quantity],
       SUM(TotalAmount) AS [Sum of Amount],
       AVG(Quantity)    AS [Avg Quantity],
       AVG(TotalAmount) AS [Avg Amount]
FROM dbo.Sales
GROUP BY ProductID;

-- Per product + store combination
SELECT ProductID, StoreID,
       SUM(Quantity)    AS [Total Quantity],
       SUM(TotalAmount) AS [Sum of Amount],
       AVG(Quantity)    AS [Avg Quantity],
       AVG(TotalAmount) AS [Avg Amount]
FROM dbo.Sales
GROUP BY ProductID, StoreID;

-- COUNT variations
SELECT COUNT(*)                    AS [Number of Rows]      FROM dbo.Sales;  -- counts all rows
SELECT COUNT(PaymentMethod)        AS [Non-NULL Payments]   FROM dbo.Sales;  -- ignores NULLs
SELECT COUNT(DISTINCT ProductID)   AS [Distinct Products]   FROM dbo.Sales;

SELECT PaymentMethod, COUNT(*) AS [Payments] FROM dbo.Sales GROUP BY PaymentMethod;

-- HAVING filters AFTER grouping (WHERE filters BEFORE grouping)
SELECT ProductID, SUM(TotalAmount) AS [Sum of Amount]
FROM dbo.Sales
GROUP BY ProductID
HAVING SUM(TotalAmount) < 700;

-- WHERE + GROUP BY + HAVING + ORDER BY together
SELECT ProductID, SUM(TotalAmount) AS [Sum of Sales]
FROM dbo.Sales
WHERE TotalAmount >= 161
GROUP BY ProductID
HAVING SUM(TotalAmount) >= 250
ORDER BY ProductID DESC;


/*==============================================================================
  2. PRACTICE SET: SALES TABLE (SELECT -> WHERE -> ORDER BY -> AGGREGATES -> GROUP BY)
==============================================================================*/

-- ---- Part A: SELECT & WHERE ----
-- 1. All records
SELECT * FROM dbo.Sales;

-- 2. Selected columns
SELECT ProductID, SaleDate, Quantity, TotalAmount FROM dbo.Sales;

-- 3. TotalAmount greater than 200
SELECT * FROM dbo.Sales WHERE TotalAmount > 200;

-- 4. Quantity between 5 and 10
SELECT * FROM dbo.Sales WHERE Quantity BETWEEN 5 AND 10;

-- 5. Sales at StoreID = 2
SELECT * FROM dbo.Sales WHERE StoreID = 2;

-- 6. Sales by CustomerID = 105
SELECT * FROM dbo.Sales WHERE CustomerID = 105;

-- 7. Payment by Cash
SELECT * FROM dbo.Sales WHERE PaymentMethod = 'Cash';

-- 8. Payment method is NULL (use IS NULL, never = NULL)
SELECT * FROM dbo.Sales WHERE PaymentMethod IS NULL;

-- 9. Payment method is not Credit Card
SELECT * FROM dbo.Sales WHERE NOT PaymentMethod = 'Credit Card';
-- NOTE: <> and NOT = skip NULL rows, because NULL is neither equal nor unequal.
-- To include NULLs as well:
SELECT * FROM dbo.Sales WHERE PaymentMethod <> 'Credit Card' OR PaymentMethod IS NULL;

-- 10. Sales on a specific date
SELECT * FROM dbo.Sales WHERE SaleDate = '2023-08-04';

-- ---- Part B: ORDER BY ----
-- 11. Lowest to highest TotalAmount
SELECT * FROM dbo.Sales ORDER BY TotalAmount ASC;

-- 12. Highest to lowest Quantity
SELECT * FROM dbo.Sales ORDER BY Quantity DESC;

-- 13. Oldest to newest
SELECT * FROM dbo.Sales ORDER BY SaleDate ASC;

-- 14. StoreID desc, then TotalAmount desc inside each store
SELECT * FROM dbo.Sales ORDER BY StoreID DESC, TotalAmount DESC;

-- ---- Part C: Aggregate functions ----
-- 15. Total, average, max, min sales amount
SELECT SUM(TotalAmount) AS [Sum of TotalAmount]     FROM dbo.Sales;
SELECT AVG(TotalAmount) AS [Avg of TotalAmount]     FROM dbo.Sales;
SELECT MAX(TotalAmount) AS [Maximum TotalAmount]    FROM dbo.Sales;
SELECT MIN(TotalAmount) AS [Minimum TotalAmount]    FROM dbo.Sales;

-- 16. Total number of sales records
SELECT COUNT(*) AS [Total Sales] FROM dbo.Sales;

-- 17. Number of Credit Card sales
SELECT COUNT(PaymentMethod) AS [Credit Card Payments]
FROM dbo.Sales WHERE PaymentMethod = 'Credit Card';

-- 18. Number of NULL / NOT NULL payment methods
SELECT COUNT(*) AS [Payment Method NULL]     FROM dbo.Sales WHERE PaymentMethod IS NULL;
SELECT COUNT(*) AS [Payment Method NOT NULL] FROM dbo.Sales WHERE PaymentMethod IS NOT NULL;

-- ---- Part D: GROUP BY ----
-- 19. Total amount per product
SELECT ProductID, SUM(TotalAmount) AS [Sum of TotalAmount] FROM dbo.Sales GROUP BY ProductID;

-- 20. Total quantity per product
SELECT ProductID, SUM(Quantity) AS [Total Quantity] FROM dbo.Sales GROUP BY ProductID;

-- 21. Number of sales per store
SELECT StoreID, COUNT(*) AS [Total Sales] FROM dbo.Sales GROUP BY StoreID;

-- 22. Average amount per payment method
SELECT PaymentMethod, AVG(TotalAmount) AS [Avg of TotalAmount] FROM dbo.Sales GROUP BY PaymentMethod;

-- 23. Highest amount per store
SELECT StoreID, MAX(TotalAmount) AS [Max TotalAmount] FROM dbo.Sales GROUP BY StoreID;

-- 24. Lowest quantity per product
SELECT ProductID, MIN(Quantity) AS [Min Quantity] FROM dbo.Sales GROUP BY ProductID;

-- 25. Number of sales per customer
SELECT CustomerID, COUNT(*) AS [Number of Sales] FROM dbo.Sales GROUP BY CustomerID;

-- ---- Part E: HAVING ----
-- 26. Products with total amount > 500
SELECT ProductID, SUM(TotalAmount) AS [Sum of TotalAmount]
FROM dbo.Sales GROUP BY ProductID HAVING SUM(TotalAmount) > 500;

-- 27. Stores with more than 3 sales
SELECT StoreID, COUNT(*) AS [Number of Sales]
FROM dbo.Sales GROUP BY StoreID HAVING COUNT(*) > 3;

-- 28. Payment methods with average amount > 200
SELECT PaymentMethod, AVG(TotalAmount) AS [Avg of TotalAmount]
FROM dbo.Sales GROUP BY PaymentMethod HAVING AVG(TotalAmount) > 200;

-- 29. Products with total quantity > 20
SELECT ProductID, SUM(Quantity) AS [Total Quantity]
FROM dbo.Sales GROUP BY ProductID HAVING SUM(Quantity) > 20;


/*==============================================================================
  3. ORDER OF EXECUTION
==============================================================================*/
-- Logical order SQL Server processes a query (NOT the order you write it):
--   1. FROM / JOIN      2. WHERE        3. GROUP BY     4. HAVING
--   5. SELECT           6. DISTINCT     7. ORDER BY     8. TOP

-- Correct: HAVING repeats the expression because the alias doesn't exist yet
SELECT DISTINCT TOP 1 ProductID, AVG(TotalAmount) AS [avg.amount]
FROM dbo.Sales
WHERE TotalAmount > 100
GROUP BY ProductID
HAVING AVG(TotalAmount) > 100
ORDER BY ProductID;

-- Incorrect: HAVING runs BEFORE SELECT, so the alias [avg.amount] is not known yet
-- SELECT DISTINCT TOP 1 ProductID, AVG(TotalAmount) AS [avg.amount]
-- FROM dbo.Sales
-- WHERE TotalAmount > 100
-- GROUP BY ProductID
-- HAVING [avg.amount] > 100      -- ERROR: invalid column name
-- ORDER BY ProductID;
-- (ORDER BY runs AFTER SELECT, so it CAN use aliases)
