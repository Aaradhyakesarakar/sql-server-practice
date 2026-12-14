/*==============================================================================
  07 Window Functions  |  Author: Aradhya Rajesh Kesarkar
  Window functions: ROW_NUMBER, RANK, DENSE_RANK, LEAD, LAG, FIRST/LAST_VALUE, running totals
  Table used: EmployeeSalaries (EmployeeID, EmployeeName, Salary, Department)
  Tool: Microsoft SQL Server (T-SQL)
==============================================================================*/

USE WINDOW_Function;
GO


/*==============================================================================
  1. WINDOW FUNCTIONS
==============================================================================*/

-- ---------- 1.1 FIRST_VALUE & LAST_VALUE ----------
-- Employee with the lowest salary / the lowest salary itself
SELECT *,
       FIRST_VALUE(EmployeeName) OVER (ORDER BY Salary) AS [Emp with Minimum Salary],
       FIRST_VALUE(Salary)       OVER (ORDER BY Salary) AS [Minimum Salary]
FROM dbo.EmployeeSalaries;

-- Highest paid employee in each department
SELECT *,
       FIRST_VALUE(EmployeeName) OVER (PARTITION BY Department ORDER BY Salary DESC) AS [Highest Paid Emp],
       FIRST_VALUE(Salary)       OVER (PARTITION BY Department ORDER BY Salary DESC) AS [Highest Salary]
FROM dbo.EmployeeSalaries;

-- LAST_VALUE gotcha: the default window ends at the CURRENT row, so it just returns
-- the current row's value. Incorrect:
-- SELECT *, LAST_VALUE(EmployeeName) OVER (ORDER BY Salary DESC) FROM dbo.EmployeeSalaries;
-- Correct: extend the window to the end with a frame clause
SELECT *,
       LAST_VALUE(EmployeeName) OVER (PARTITION BY Department ORDER BY Salary DESC
           ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING) AS [Emp with Lowest Salary],
       LAST_VALUE(Salary) OVER (PARTITION BY Department ORDER BY Salary DESC
           ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING) AS [Lowest Salary]
FROM dbo.EmployeeSalaries;

-- ---------- 1.2 PRACTICE: EmployeeSalaries (rank, average, running total) ----------
-- Columns: EmployeeID, EmployeeName, Salary, Department
SELECT * FROM dbo.EmployeeSalaries;

-- 1. Rank employees by salary inside each department (1 = highest paid)
SELECT EmployeeID, EmployeeName, Department, Salary,
       DENSE_RANK() OVER (PARTITION BY Department ORDER BY Salary DESC) AS [SalaryRank]
FROM dbo.EmployeeSalaries;

-- 2. Highest paid employee in each department
WITH RankedSalaries AS (
    SELECT EmployeeID, EmployeeName, Department, Salary,
           DENSE_RANK() OVER (PARTITION BY Department ORDER BY Salary DESC) AS [SalaryRank]
    FROM dbo.EmployeeSalaries
)
SELECT EmployeeID, EmployeeName, Department, Salary
FROM RankedSalaries
WHERE SalaryRank = 1;

-- 3. Second highest salary in each department (classic interview question)
WITH RankedSalaries AS (
    SELECT EmployeeID, EmployeeName, Department, Salary,
           DENSE_RANK() OVER (PARTITION BY Department ORDER BY Salary DESC) AS [SalaryRank]
    FROM dbo.EmployeeSalaries
)
SELECT EmployeeID, EmployeeName, Department, Salary
FROM RankedSalaries
WHERE SalaryRank = 2;

-- 4. Compare each salary with the department average
WITH dept_avg AS (
    SELECT EmployeeID, EmployeeName, Department, Salary,
           AVG(Salary * 1.0) OVER (PARTITION BY Department) AS [DepartmentAverageSalary]   -- * 1.0 avoids integer rounding
    FROM dbo.EmployeeSalaries
)
SELECT EmployeeID, EmployeeName, Department, Salary, DepartmentAverageSalary,
       CASE
           WHEN Salary > DepartmentAverageSalary THEN 'Above Average'
           WHEN Salary < DepartmentAverageSalary THEN 'Below Average'
           ELSE 'Equal Average'
       END AS [SalaryStatus]
FROM dept_avg;

-- 5. Employees earning more than the company average
--    (AVG() OVER () with an empty OVER = one window over the whole table)
WITH company_avg AS (
    SELECT EmployeeID, EmployeeName, Salary,
           AVG(Salary * 1.0) OVER () AS [CompanyAverageSalary]   -- * 1.0 avoids integer rounding
    FROM dbo.EmployeeSalaries
)
SELECT EmployeeID, EmployeeName, Salary, CompanyAverageSalary
FROM company_avg
WHERE Salary > CompanyAverageSalary;

-- 6. How far each salary is below the highest salary in its department
SELECT EmployeeID, EmployeeName, Department, Salary,
       MAX(Salary) OVER (PARTITION BY Department) - Salary AS [Gap From Top Salary]
FROM dbo.EmployeeSalaries;

-- 7. Running salary total per department (IMPORTANT: explicit frame clause)
--    Without ROWS BETWEEN, the default frame is RANGE, which adds up all tied
--    salaries together. ROWS adds row by row, so EmployeeID is used to break ties.
WITH total_table AS (
    SELECT EmployeeID, EmployeeName, Department, Salary,
           SUM(Salary) OVER (PARTITION BY Department
                             ORDER BY Salary ASC, EmployeeID
                             ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS [TotalSalary]
    FROM dbo.EmployeeSalaries
)
SELECT EmployeeID, EmployeeName, Department, Salary, TotalSalary
FROM total_table;


-- ---------- 1.3 ROW_NUMBER, RANK, DENSE_RANK, LEAD, LAG on EmployeeSalaries ----------

-- 1. ROW_NUMBER: unique number for every row, highest salary first
SELECT EmployeeID, EmployeeName, Department, Salary,
       ROW_NUMBER() OVER (ORDER BY Salary DESC) AS [RowNo]
FROM dbo.EmployeeSalaries;

-- 2. ROW_NUMBER restarting for each department (1 = lowest paid in that department)
SELECT EmployeeID, EmployeeName, Department, Salary,
       ROW_NUMBER() OVER (PARTITION BY Department ORDER BY Salary) AS [RowNoInDept]
FROM dbo.EmployeeSalaries;

-- 3. Top 2 earners in each department using ROW_NUMBER
WITH NumberedSalaries AS (
    SELECT EmployeeID, EmployeeName, Department, Salary,
           ROW_NUMBER() OVER (PARTITION BY Department ORDER BY Salary DESC) AS [RowNo]
    FROM dbo.EmployeeSalaries
)
SELECT EmployeeID, EmployeeName, Department, Salary
FROM NumberedSalaries
WHERE RowNo <= 2;

-- 4. ROW_NUMBER vs RANK vs DENSE_RANK when there are TIES
--    All salaries are different, so first group them into 10000 bands
--    (e.g. 55000 and 60000 both become 60000). Now some employees tie.
--    General pattern when two rows tie for 2nd place:
--    ROW_NUMBER : 1,2,3,4,5      (ties get different numbers)
--    RANK       : 1,2,2,4,5      (ties share a rank, next rank is skipped)
--    DENSE_RANK : 1,2,2,3,4      (ties share a rank, no gap)
--    In the output below, Grace and Ivan tie (band 90000): RANK goes 2,2 then jumps to 4,
--    while DENSE_RANK goes 2,2 then continues with 3.
WITH SalaryBands AS (
    SELECT EmployeeID, EmployeeName, Department, Salary,
           (Salary + 5000) / 10000 * 10000 AS [SalaryBand]
    FROM dbo.EmployeeSalaries
)
SELECT EmployeeName, Salary, SalaryBand,
       ROW_NUMBER() OVER (ORDER BY SalaryBand DESC) AS [RowNumber],
       RANK()       OVER (ORDER BY SalaryBand DESC) AS [Rank],
       DENSE_RANK() OVER (ORDER BY SalaryBand DESC) AS [DenseRank]
FROM SalaryBands;

-- 5. RANK inside each department (lowest paid = 1)
SELECT EmployeeID, EmployeeName, Department, Salary,
       RANK() OVER (PARTITION BY Department ORDER BY Salary) AS [RankInDept]
FROM dbo.EmployeeSalaries;

-- 6. LAG: salary of the previous (lower paid) employee in the same department
--    The first row in each department has no previous row, so LAG returns NULL
SELECT EmployeeName, Department, Salary,
       LAG(Salary) OVER (PARTITION BY Department ORDER BY Salary) AS [PreviousSalary]
FROM dbo.EmployeeSalaries;

-- 7. LEAD: salary of the next (higher paid) employee in the same department
SELECT EmployeeName, Department, Salary,
       LEAD(Salary) OVER (PARTITION BY Department ORDER BY Salary) AS [NextSalary]
FROM dbo.EmployeeSalaries;

-- 8. LEAD / LAG with offset and default value: LEAD(column, offset, default)
--    Here: look 2 rows ahead, and show 0 instead of NULL when there is no such row
SELECT EmployeeName, Department, Salary,
       LEAD(Salary, 2, 0) OVER (PARTITION BY Department ORDER BY Salary) AS [SalaryTwoRowsAhead]
FROM dbo.EmployeeSalaries;

-- 9. Salary jump from the previous employee, and the % increase
WITH SalaryGap AS (
    SELECT EmployeeName, Department, Salary,
           LAG(Salary) OVER (PARTITION BY Department ORDER BY Salary) AS [PreviousSalary]
    FROM dbo.EmployeeSalaries
)
SELECT EmployeeName, Department, Salary, PreviousSalary,
       Salary - PreviousSalary AS [Difference],
       CAST((Salary - PreviousSalary) * 100.0 / PreviousSalary AS DECIMAL(5,2)) AS [PercentIncrease]
FROM SalaryGap;

-- 10. Compare each employee's salary with the previous EmployeeID (joining order)
SELECT EmployeeID, EmployeeName, Salary,
       LAG(Salary) OVER (ORDER BY EmployeeID) AS [PreviousEmployeeSalary],
       CASE
           WHEN LAG(Salary) OVER (ORDER BY EmployeeID) IS NULL THEN 'First Employee'
           WHEN Salary > LAG(Salary) OVER (ORDER BY EmployeeID) THEN 'Higher'
           WHEN Salary < LAG(Salary) OVER (ORDER BY EmployeeID) THEN 'Lower'
           ELSE 'Same'
       END AS [Comparison]
FROM dbo.EmployeeSalaries;

-- 11. LEAD / LAG on aggregated data: total salary per department vs the previous department
--     (GROUP BY runs first, then the window function works on the grouped rows)
SELECT Department,
       SUM(Salary) AS [Total Salary],
       LAG(SUM(Salary))  OVER (ORDER BY Department) AS [Previous Dept Total],
       LEAD(SUM(Salary)) OVER (ORDER BY Department) AS [Next Dept Total]
FROM dbo.EmployeeSalaries
GROUP BY Department
ORDER BY Department;
