# SQL Server Practice

Hands-on SQL Server (T-SQL) practice while preparing for a Data Analyst role. The files are numbered in the order I learned the topics, and every query has a comment explaining what it does.

## Contents
| File | Database | Topics |
|------|----------|--------|
| `01_SQL_Basics.sql` | `employee_details` | SELECT, DISTINCT, CONCAT, temp tables, WHERE, ORDER BY, IN, BETWEEN, AND/OR/NOT, INSERT, UPDATE, 20-question Employees revision, ISNULL vs COALESCE |
| `02_Aggregates_GroupBy_Having.sql` | `Sales Database` | SUM, AVG, MIN, MAX, COUNT, GROUP BY, HAVING, Sales practice set, logical order of execution |
| `03_Union_Like_Case.sql` | `Sales Database` | UNION vs UNION ALL, LIKE and wildcards, CASE, nested CASE |
| `04_SQL_Constraints.sql` | `constraints` | NOT NULL, UNIQUE, CHECK, DEFAULT, PRIMARY KEY, FOREIGN KEY |
| `05_SQL_Joins.sql` | `Sales Database`, `db_inner_join` | INNER, LEFT, RIGHT, FULL, anti joins, self join, multi-table joins, many-to-many |
| `06_Subqueries_CTE.sql` | `window_pratice` | Scalar, IN, correlated and EXISTS subqueries, derived tables, CTEs, multiple CTEs |
| `07_Window_Functions.sql` | `WINDOW_Function` | ROW_NUMBER, RANK, DENSE_RANK, LEAD, LAG, FIRST_VALUE, LAST_VALUE, running totals |
| `08_Date_Time_Functions.sql` | `Date_time_fun.` | DATETRUNC, EOMONTH, DATENAME, DATEPART, grouping by year / month |

## How to run
1. Open a file in SQL Server Management Studio (SSMS) or Azure Data Studio.
2. Each file starts with a `USE` line that selects its database. Create that database first if you don't have it.
3. Files 04 and 05 create and fill their own sample tables. For the other files, create the tables named in the file header and add some rows.

## Author
Aradhya Rajesh Kesarkar - B.Tech (3rd year), aspiring Data Analyst
