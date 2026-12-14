/*==============================================================================
  01 SQL Basics  |  Author: Aradhya Rajesh Kesarkar
  SQL Basics: SELECT, filtering, sorting, INSERT/UPDATE, NULL handling
  Tool: Microsoft SQL Server (T-SQL)
==============================================================================*/

USE employee_details;
GO


/*==============================================================================
  1. BASICS: SELECT, DISTINCT, CONCAT, TEMP TABLE
==============================================================================*/

SELECT * FROM dbo.EmployeeRecords;

-- Unique first names
SELECT DISTINCT FirstName FROM dbo.EmployeeRecords;

-- DISTINCT applied to the whole row (removes fully duplicate rows)
SELECT DISTINCT * FROM dbo.EmployeeRecords;

-- Combine two columns into one with an alias
SELECT CONCAT(FirstName, ' ', LastName) AS [FullName] FROM dbo.EmployeeRecords;

-- Global temp table (##) - visible to all sessions until the last one disconnects
SELECT * INTO ##temp1 FROM dbo.EmployeeRecords;
SELECT * FROM ##temp1;

-- TOP n rows
SELECT TOP 7 * FROM dbo.Employees;


/*==============================================================================
  2. FILTERING & SORTING: WHERE, ORDER BY, IN, BETWEEN, AND / OR / NOT
==============================================================================*/

SELECT * FROM dbo.EmployeeRecords WHERE Department = 'IT';

-- Sort: FirstName A-Z, then highest salary first within the same name
SELECT * FROM dbo.EmployeeRecords ORDER BY FirstName ASC, Salary DESC;

-- Exclude several values
SELECT * FROM dbo.EmployeeRecords WHERE Department NOT IN ('IT', 'Finance');

-- Range filter (inclusive on both ends)
SELECT * FROM dbo.EmployeeRecords WHERE Salary BETWEEN 75000 AND 85000;

-- AND = both conditions true, OR = at least one true
SELECT * FROM dbo.EmployeeRecords WHERE FirstName = 'John' AND EmployeeID = 3;
SELECT * FROM dbo.EmployeeRecords WHERE Department = 'HR' OR Department = 'Finance';


/*==============================================================================
  3. INSERT / UPDATE / NULL CHECKS
==============================================================================*/

-- Insert with all columns named
INSERT INTO dbo.Employees (EmployeeID, FirstName, LastName, Department, Salary, HireDate)
VALUES (6, 'Aradhya', 'Kesarkar', 'IT', 67000, '2028-01-11');

-- Insert only some columns (the rest become NULL)
INSERT INTO dbo.Employees (EmployeeID, FirstName, LastName)
VALUES (7, 'Vedant', 'Kande');

-- Insert without column names (values must match column order exactly)
INSERT INTO dbo.Employees
VALUES (8, 'Vaibhav', 'Dighe', 'HR', 56000, '2030-12-29');

-- Check column names / data types of a table
SELECT * FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_NAME = 'Employees';

-- NOTE: 'null' (text) is NOT the same as NULL (missing value)
SELECT * FROM dbo.Employees WHERE Department = 'null';   -- matches the text "null"
SELECT * FROM dbo.Employees WHERE Department IS NULL;    -- matches real NULLs

-- UPDATE: always use WHERE, otherwise every row changes
-- (Fixed: original used "#1", an unquoted value and "employee id")
UPDATE dbo.Employees SET Department = 'HR' WHERE Department IS NULL;
UPDATE dbo.Employees SET LastName = 'Patil' WHERE EmployeeID = 9;

-- Comments: single line uses --, multi line uses /* ... */


/*==============================================================================
  4. FINAL PRACTICE: EMPLOYEES TABLE (20 questions)
==============================================================================*/

-- 1.  All employees
SELECT * FROM Employees;
-- 2.  Only first and last name
SELECT FirstName, LastName FROM Employees;
-- 3.  IT department
SELECT * FROM Employees WHERE Department = 'IT';
-- 4.  Salary above 70000
SELECT * FROM Employees WHERE Salary > 70000;
-- 5.  Sorted by last name
SELECT * FROM Employees ORDER BY LastName ASC;
-- 6.  Unique departments
SELECT DISTINCT Department FROM Employees;
-- 7.  Employees per department
SELECT Department, COUNT(*) AS [No. of Employees] FROM Employees GROUP BY Department;
-- 8.  Highest salary
SELECT MAX(Salary) AS [Max Salary] FROM Employees;
-- 9.  Average Finance salary
SELECT AVG(Salary) AS [Avg Salary] FROM Employees WHERE Department = 'Finance';
-- 10. Last name starts with 'M'
SELECT * FROM Employees WHERE LastName LIKE 'M%';
-- 11. IT and salary > 75000
SELECT * FROM Employees WHERE Department = 'IT' AND Salary > 75000;
-- 12. HR or salary < 60000
SELECT * FROM Employees WHERE Department = 'HR' OR Salary < 60000;
-- 13. Not Finance
SELECT * FROM Employees WHERE NOT Department = 'Finance';
-- 14. Finance with salary between 60000 and 70000
SELECT * FROM Employees WHERE Salary BETWEEN 60000 AND 70000 AND Department = 'Finance';
-- 15. IT with salary NOT above 80000
SELECT * FROM Employees WHERE Department = 'IT' AND NOT Salary > 80000;
-- 16. HR, or Finance with salary >= 65000 (AND is evaluated before OR)
SELECT * FROM Employees WHERE Department = 'HR' OR (Department = 'Finance' AND Salary >= 65000);
-- 17. Last name starts with 'D' and not HR
SELECT * FROM Employees WHERE LastName LIKE 'D%' AND NOT Department = 'HR';
-- 18. Not IT and salary > 70000
SELECT * FROM Employees WHERE NOT Department = 'IT' AND Salary > 70000;
-- 19. IT with (salary > 75000 OR first name is Laura) - brackets control the logic
SELECT * FROM Employees WHERE Department = 'IT' AND (Salary > 75000 OR FirstName = 'Laura');
-- 20. Neither HR nor IT
SELECT * FROM Employees WHERE Department NOT IN ('HR', 'IT');


/*==============================================================================
  5. NULL HANDLING: ISNULL vs COALESCE
==============================================================================*/

-- ISNULL(a, b)        : 2 arguments only, returns b if a is NULL (T-SQL specific)
-- COALESCE(a, b, c..) : any number of arguments, returns the first non-NULL (ANSI standard)

SELECT ISNULL(NULL, '1st value is NULL');      -- 1st value is NULL
SELECT ISNULL('abc', NULL);                    -- abc
SELECT COALESCE('A', 'B', 'C');                -- A
SELECT COALESCE(NULL, 'B', 'C');               -- B
SELECT COALESCE(NULL, NULL, 'C');              -- C

-- Customers table columns: customer_id, customer_name, email
SELECT * FROM Customers;

-- ISNULL: replace a missing email with a default text
SELECT customer_id,
       customer_name,
       ISNULL(email, 'Email NA') AS [Email]
FROM Customers;

-- COALESCE: returns the first non-NULL value from the list
-- Use email, else customer name, else 'Contact NA'
SELECT customer_id,
       COALESCE(email, customer_name, 'Contact NA') AS [Contact]
FROM Customers;
