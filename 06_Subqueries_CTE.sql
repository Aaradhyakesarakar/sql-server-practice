/*==============================================================================
  06 Subqueries CTE  |  Author: Aradhya Rajesh Kesarkar
  Subqueries and Common Table Expressions (CTEs)
  Table used: ECommerce_Orders
    (OrderID, CustomerID, CustomerName, ProductCategory, OrderDate,
     OrderAmount, PaymentMethod, OrderStatus, City)
  Tool: Microsoft SQL Server (T-SQL)
==============================================================================*/

USE window_pratice;
GO

SELECT * FROM dbo.ECommerce_Orders;


/*==============================================================================
  1. SUBQUERIES
==============================================================================*/
-- A subquery is a query nested inside another query.

-- 1.1 Scalar subquery (returns ONE value): orders above the overall average amount
SELECT OrderID, CustomerName, OrderAmount
FROM dbo.ECommerce_Orders
WHERE OrderAmount > (SELECT AVG(OrderAmount) FROM dbo.ECommerce_Orders);

-- 1.2 Subquery with IN (returns a LIST): all orders of customers who ever placed an order above 40000
SELECT OrderID, CustomerName, OrderAmount
FROM dbo.ECommerce_Orders
WHERE CustomerID IN (SELECT CustomerID
                     FROM dbo.ECommerce_Orders
                     WHERE OrderAmount > 40000);

-- 1.3 Correlated subquery (runs once per outer row): orders above their OWN city's average
SELECT o.OrderID, o.CustomerName, o.City, o.OrderAmount
FROM dbo.ECommerce_Orders AS o
WHERE o.OrderAmount > (SELECT AVG(i.OrderAmount)
                       FROM dbo.ECommerce_Orders AS i
                       WHERE i.City = o.City);

-- 1.4 EXISTS: customers who have at least one Cancelled order
SELECT DISTINCT o.CustomerID, o.CustomerName
FROM dbo.ECommerce_Orders AS o
WHERE EXISTS (SELECT 1
              FROM dbo.ECommerce_Orders AS c
              WHERE c.CustomerID = o.CustomerID
                AND c.OrderStatus = 'Cancelled');

-- 1.5 Subquery in FROM (derived table): customers whose delivered orders total more than 100000
SELECT CustomerID, CustomerName, TotalSpent
FROM (
    SELECT CustomerID, CustomerName, SUM(OrderAmount) AS [TotalSpent]
    FROM dbo.ECommerce_Orders
    WHERE OrderStatus = 'Delivered'
    GROUP BY CustomerID, CustomerName
) AS t
WHERE TotalSpent > 100000;

-- 1.6 Top spender among delivered orders (DENSE_RANK keeps ties)
SELECT CustomerName, TotalSpent
FROM (
    SELECT CustomerName,
           SUM(OrderAmount) AS [TotalSpent],
           DENSE_RANK() OVER (ORDER BY SUM(OrderAmount) DESC) AS [DR]
    FROM dbo.ECommerce_Orders
    WHERE OrderStatus = 'Delivered'
    GROUP BY CustomerName
) AS m
WHERE DR = 1;


/*==============================================================================
  2. CTE (Common Table Expression)
==============================================================================*/
-- A named temporary result set that exists only for the ONE statement right after it.
-- Easier to read than a nested subquery, and it can be reused in the same query.

-- 2.1 High value orders
WITH HighValueOrders AS (
    SELECT * FROM dbo.ECommerce_Orders WHERE OrderAmount > 40000
)
SELECT * FROM HighValueOrders;

-- 2.2 Delivered orders from Mumbai
WITH MumbaiOrders AS (
    SELECT * FROM dbo.ECommerce_Orders
    WHERE City = 'Mumbai' AND OrderStatus = 'Delivered'
)
SELECT * FROM MumbaiOrders;

-- 2.3 Orders above the average order amount (subquery inside a CTE)
WITH AboveAverageOrders AS (
    SELECT OrderID, CustomerName, OrderAmount
    FROM dbo.ECommerce_Orders
    WHERE OrderAmount > (SELECT AVG(OrderAmount) FROM dbo.ECommerce_Orders)
)
SELECT * FROM AboveAverageOrders;

-- 2.4 Multiple CTEs: cities whose total sales are above the average city total
WITH CityTotals AS (
    SELECT City, SUM(OrderAmount) AS [CityTotal]
    FROM dbo.ECommerce_Orders
    WHERE OrderStatus = 'Delivered'
    GROUP BY City
),
AvgCity AS (
    SELECT AVG(CityTotal) AS [AvgCityTotal] FROM CityTotals
)
SELECT c.City, c.CityTotal, a.AvgCityTotal
FROM CityTotals AS c
CROSS JOIN AvgCity AS a
WHERE c.CityTotal > a.AvgCityTotal;

-- 2.5 CTE + window function: top 2 orders per city
--     (window functions can't be used in WHERE, so rank first in the CTE, then filter)
WITH RankedOrders AS (
    SELECT OrderID, CustomerName, City, OrderAmount,
           DENSE_RANK() OVER (PARTITION BY City ORDER BY OrderAmount DESC) AS [CityRank]
    FROM dbo.ECommerce_Orders
)
SELECT * FROM RankedOrders WHERE CityRank <= 2;
