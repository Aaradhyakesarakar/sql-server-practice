/*==============================================================================
  08 Date Time Functions  |  Author: Aradhya Rajesh Kesarkar
  Date and time functions
  Tool: Microsoft SQL Server (T-SQL)
==============================================================================*/

USE [Date_time_fun.];
GO


/*==============================================================================
  1. DATE & TIME FUNCTIONS
==============================================================================*/

SELECT OrderID, CustomerName, OrderDate,
       -- EOMONTH / DATETRUNC
       EOMONTH(OrderDate)                          AS [End of Month],
       CAST(DATETRUNC(MONTH, OrderDate) AS DATE)   AS [Start of Month],
       DATETRUNC(YEAR,  OrderDate)                 AS [Year_dt],
       DATETRUNC(MONTH, OrderDate)                 AS [Month_dt],
       DATETRUNC(DAY,   OrderDate)                 AS [Day_dt],
       -- DATENAME returns a STRING (e.g. 'February', 'Monday')
       DATENAME(MONTH,   OrderDate)                AS [Month Name],
       DATENAME(WEEKDAY, OrderDate)                AS [Weekday Name],
       DATENAME(YEAR,    OrderDate)                AS [Year (string)],
       -- DATEPART returns an INT
       DATEPART(YEAR,    OrderDate)                AS [Year],
       DATEPART(QUARTER, OrderDate)                AS [Quarter],
       DATEPART(MONTH,   OrderDate)                AS [Month],
       DATEPART(WEEK,    OrderDate)                AS [Week],
       DATEPART(WEEKDAY, OrderDate)                AS [Weekday No.],
       DATEPART(DAY,     OrderDate)                AS [Day],
       -- Shortcuts
       YEAR(OrderDate)  AS [Year_fn],
       MONTH(OrderDate) AS [Month_fn],
       DAY(OrderDate)   AS [Day_fn]
FROM DateTime_Practice;

-- Orders per day
SELECT OrderDate, COUNT(*) AS [Nr of Orders]
FROM DateTime_Practice
GROUP BY OrderDate;

-- Orders per month / per year (DATETRUNC keeps year + month together)
SELECT DATETRUNC(MONTH, OrderDate) AS [Month], COUNT(*) AS [Nr of Orders]
FROM DateTime_Practice
GROUP BY DATETRUNC(MONTH, OrderDate);

SELECT YEAR(OrderDate) AS [Year], COUNT(*) AS [Nr of Orders]
FROM DateTime_Practice
GROUP BY YEAR(OrderDate);

-- Orders per month name (Note: this merges the same month from different years)
SELECT DATENAME(MONTH, OrderDate) AS [Month], COUNT(*) AS [Nr of Orders]
FROM DateTime_Practice
GROUP BY DATENAME(MONTH, OrderDate);

-- Only February: count, then the full rows
SELECT DATENAME(MONTH, OrderDate) AS [Month], COUNT(*) AS [Nr of Orders]
FROM DateTime_Practice
GROUP BY DATENAME(MONTH, OrderDate)
HAVING DATENAME(MONTH, OrderDate) = 'February';

SELECT * FROM DateTime_Practice WHERE MONTH(OrderDate) = 2;
