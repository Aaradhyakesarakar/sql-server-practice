/*==============================================================================
  05 SQL Joins  |  Author: Aradhya Rajesh Kesarkar
  Joins: INNER, LEFT, RIGHT, FULL, anti joins, self join, multi-table joins
  Tool: Microsoft SQL Server (T-SQL)
==============================================================================*/


/*==============================================================================
  1. JOINS: CONCEPT (table1 / table2 joined on column C1)
==============================================================================*/

USE [Sales Database];
GO

-- INNER JOIN: only matching rows from both tables
SELECT * FROM table1 a INNER JOIN table2 b ON a.C1 = b.C1;

-- LEFT JOIN: all rows from left + matches from right (NULL if no match)
SELECT a.C1, a.C2, b.C3 FROM table1 a LEFT JOIN table2 b ON a.C1 = b.C1;

-- RIGHT JOIN: all rows from right + matches from left
SELECT a.C1, b.C1, b.C3 FROM table1 a RIGHT JOIN table2 b ON a.C1 = b.C1;

-- FULL OUTER JOIN: all rows from both tables
SELECT * FROM table1 a FULL OUTER JOIN table2 b ON a.C1 = b.C1;

-- LEFT ANTI JOIN: rows in table1 with NO match in table2
SELECT * FROM table1 a LEFT JOIN table2 b ON a.C1 = b.C1 WHERE b.C1 IS NULL;

-- RIGHT ANTI JOIN: rows in table2 with NO match in table1
SELECT * FROM table1 a RIGHT JOIN table2 b ON a.C1 = b.C1 WHERE a.C1 IS NULL;

-- SELF JOIN: a table joined with itself
SELECT a.C1, b.C2 FROM table1 a INNER JOIN table1 b ON a.C1 = b.C1;


/*==============================================================================
  2. JOIN PRACTICE
==============================================================================*/

-- ---------- 2.1 Authors / Books / Categories (multi-table join) ----------
-- Create the database only if it doesn't exist yet
IF DB_ID('db_inner_join') IS NULL CREATE DATABASE db_inner_join;
GO
USE db_inner_join;
GO

-- Clean start so this section can be re-run
DROP TABLE IF EXISTS book_categories;
DROP TABLE IF EXISTS categories;
DROP TABLE IF EXISTS books;
DROP TABLE IF EXISTS authors;
GO

CREATE TABLE authors (
    author_id   INT PRIMARY KEY,
    first_name  VARCHAR(50),
    last_name   VARCHAR(50),
    birth_year  INT
);

CREATE TABLE books (
    book_id           INT PRIMARY KEY,
    title             VARCHAR(100),
    author_id         INT,
    publication_year  INT,
    price             DECIMAL(6,2)
);

INSERT INTO authors (author_id, first_name, last_name, birth_year) VALUES
    (1, 'Jane',   'Austen',    1775),
    (2, 'George', 'Orwell',    1903),
    (3, 'Ernest', 'Hemingway', 1899),
    (4, 'Agatha', 'Christie',  1890),
    (5, 'J.K.',   'Rowling',   1965);

INSERT INTO books (book_id, title, author_id, publication_year, price) VALUES
    (101, 'Pride and Prejudice',          1, 1813, 12.99),
    (102, '1984',                         2, 1949, 14.50),
    (103, 'Animal Farm',                  2, 1945, 11.75),
    (104, 'The Old Man and the Sea',      3, 1952, 10.99),
    (105, 'Murder on the Orient Express', 4, 1934, 13.25),
    (106, 'Death on the Nile',            4, 1937, 12.50),
    (107, 'Emma',                         1, 1815, 11.99),
    (108, 'For Whom the Bell Tolls',      3, 1940, 15.75);

-- Books with their authors
SELECT b.title, a.author_id, a.first_name, a.last_name, a.birth_year
FROM authors AS a
INNER JOIN books AS b ON a.author_id = b.author_id
ORDER BY a.author_id;

-- Number of books per author (J.K. Rowling has none, so she is excluded by INNER JOIN)
SELECT a.first_name, a.last_name, COUNT(*) AS [book count]
FROM authors AS a
INNER JOIN books AS b ON a.author_id = b.author_id
GROUP BY a.author_id, a.first_name, a.last_name;

-- Many-to-many: books <-> categories through a bridge table
CREATE TABLE categories (
    category_id    INT PRIMARY KEY,
    category_name  VARCHAR(50)
);

INSERT INTO categories (category_id, category_name) VALUES
    (1, 'Fiction'), (2, 'Classic'), (3, 'Romance'),
    (4, 'Political'), (5, 'Mystery'), (6, 'Adventure');

CREATE TABLE book_categories (
    book_id      INT,
    category_id  INT,
    PRIMARY KEY (book_id, category_id)     -- composite primary key
);

INSERT INTO book_categories (book_id, category_id) VALUES
    (101, 1), (101, 2), (101, 3),
    (102, 1), (102, 2), (102, 4),
    (103, 1), (103, 2), (103, 4),
    (104, 1), (104, 2), (104, 6),
    (105, 1), (105, 5),
    (106, 1), (106, 5),
    (107, 1), (107, 2), (107, 3),
    (108, 1), (108, 2), (108, 6);

-- Author + book + category (4-table join)
SELECT a.first_name, a.last_name, b.title, c.category_name
FROM books AS b
INNER JOIN authors         AS a  ON a.author_id   = b.author_id
INNER JOIN book_categories AS bc ON bc.book_id    = b.book_id
INNER JOIN categories      AS c  ON bc.category_id = c.category_id;


-- ---------- Setup for 2.2 and 2.3: sample tables in Sales Database ----------
-- Each table is created only if it doesn't exist yet, so existing tables are never overwritten.
USE [Sales Database];
GO

IF OBJECT_ID('dbo.Departments', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.Departments (
        department_id    INT PRIMARY KEY,
        department_name  VARCHAR(50)
    );
    INSERT INTO dbo.Departments VALUES (1, 'IT'), (2, 'HR'), (3, 'Finance'), (4, 'Marketing');  -- Marketing has no employees
END
GO

IF OBJECT_ID('dbo.Employees', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.Employees (
        employee_id    INT PRIMARY KEY,
        employee_name  VARCHAR(100),
        salary         INT,
        department_id  INT
    );
    INSERT INTO dbo.Employees VALUES
        (1, 'Aman Verma',   70000, 1),
        (2, 'Priya Sharma', 65000, 1),
        (3, 'Rahul Singh',  55000, 2),
        (4, 'Neha Gupta',   60000, 3),
        (5, 'Karan Patel',  52000, NULL),   -- no department
        (6, 'Sneha Joshi',  72000, 3);
END
GO

IF OBJECT_ID('dbo.Customers', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.Customers (
        CustomerID    INT PRIMARY KEY,
        CustomerName  VARCHAR(100),
        Country       VARCHAR(50)
    );
    INSERT INTO dbo.Customers VALUES
        (1, 'Alice',   'USA'),
        (2, 'Bob',     'USA'),
        (3, 'Charlie', 'UK'),
        (4, 'Diana',   'India'),
        (5, 'Ethan',   'India');           -- Ethan has no orders
END
GO

-- NOTE: if Products already exists in this database (e.g. from the CASE practice),
-- it is kept as it is. Make sure it has ProductID, ProductName and Price columns.
IF OBJECT_ID('dbo.Products', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.Products (
        ProductID    INT PRIMARY KEY,
        ProductName  VARCHAR(100),
        Price        DECIMAL(10,2)
    );
    INSERT INTO dbo.Products VALUES
        (1, 'Laptop',   900),
        (2, 'Mouse',     20),
        (3, 'Keyboard',  45),
        (4, 'Monitor',  250),
        (5, 'Webcam',    60);              -- never ordered
END
GO

IF OBJECT_ID('dbo.Orders', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.Orders (
        OrderID     INT PRIMARY KEY,
        CustomerID  INT,
        ProductID   INT,
        OrderDate   DATE
    );
    INSERT INTO dbo.Orders VALUES
        (101, 1, 1, '2024-01-05'),
        (102, 1, 2, '2024-01-18'),
        (103, 2, 4, '2024-02-02'),
        (104, 3, 3, '2024-02-14'),
        (105, 4, 1, '2024-03-01'),
        (106, 3, 2, '2024-03-09');
END
GO

SELECT * FROM dbo.Departments;
SELECT * FROM dbo.Employees;
SELECT * FROM dbo.Customers;
SELECT * FROM dbo.Products;
SELECT * FROM dbo.Orders;

-- ---------- 2.2 Employees / Departments ----------
-- 1. Employees with their department (matching only)
SELECT e.employee_name, e.salary, d.department_name
FROM Employees AS e INNER JOIN Departments AS d ON e.department_id = d.department_id;

-- 2. All employees, even those without a department
SELECT e.employee_name, e.salary, d.department_name
FROM Employees AS e LEFT JOIN Departments AS d ON e.department_id = d.department_id;

-- 3. All departments, even those with no employees
SELECT d.department_name, e.employee_name
FROM Employees AS e RIGHT JOIN Departments AS d ON e.department_id = d.department_id;

-- 4. Employees who do not belong to any department (anti join)
SELECT e.employee_id, e.employee_name, e.salary
FROM Employees AS e LEFT JOIN Departments AS d ON e.department_id = d.department_id
WHERE d.department_id IS NULL;


-- ---------- 2.3 Customers / Orders / Products ----------
-- 1. Customers who have placed an order
SELECT DISTINCT c.CustomerName
FROM Customers AS c INNER JOIN Orders AS o ON c.CustomerID = o.CustomerID;

-- 2. Customers who have NOT placed any order
SELECT DISTINCT c.CustomerName
FROM Customers AS c LEFT JOIN Orders AS o ON c.CustomerID = o.CustomerID
WHERE o.OrderID IS NULL;

-- 3. All orders with product name and price
--    (Fixed: original used DISTINCT and left out OrderID, which hid repeat orders)
SELECT o.OrderID, p.ProductName, p.Price
FROM Orders AS o INNER JOIN Products AS p ON o.ProductID = p.ProductID;

-- 4. Customers and their orders, including customers with no orders
SELECT c.CustomerName, o.OrderID
FROM Customers AS c LEFT JOIN Orders AS o ON c.CustomerID = o.CustomerID;

-- 5. Products that have never been ordered
SELECT p.ProductID, p.ProductName, p.Price
FROM Orders AS o RIGHT JOIN Products AS p ON o.ProductID = p.ProductID
WHERE o.ProductID IS NULL;

-- 6. Number of orders per customer (COUNT on o.OrderID so no-order customers show 0)
SELECT c.CustomerName, COUNT(o.OrderID) AS [No. of Orders]
FROM Customers AS c LEFT JOIN Orders AS o ON c.CustomerID = o.CustomerID
GROUP BY c.CustomerName;

-- 7. Customer, product and order date (including customers with no orders)
SELECT c.CustomerName, p.ProductName, o.OrderDate
FROM Customers AS c
LEFT JOIN Orders   AS o ON c.CustomerID = o.CustomerID
LEFT JOIN Products AS p ON o.ProductID  = p.ProductID;

-- 8. Pairs of customers from the same country (self join)
--    c.CustomerID > c1.CustomerID avoids duplicates like (A,B) and (B,A) and self-pairs
SELECT c.CustomerName AS [Customer 1], c1.CustomerName AS [Customer 2], c.Country
FROM Customers AS c
JOIN Customers AS c1 ON c.Country = c1.Country AND c.CustomerID > c1.CustomerID;

-- 9. Customer who spent the most (DENSE_RANK keeps ties)
SELECT CustomerName
FROM (
    SELECT c.CustomerName,
           SUM(p.Price) AS [Amount Spent],
           DENSE_RANK() OVER (ORDER BY SUM(p.Price) DESC) AS [DR]
    FROM Customers AS c
    INNER JOIN Orders   AS o ON c.CustomerID = o.CustomerID
    INNER JOIN Products AS p ON o.ProductID  = p.ProductID
    GROUP BY c.CustomerName
) AS m
WHERE DR = 1;

-- 10. Customers who ordered more than one product
SELECT c.CustomerName, COUNT(p.ProductName) AS [No. of Products Ordered]
FROM Customers AS c
INNER JOIN Orders   AS o ON c.CustomerID = o.CustomerID
INNER JOIN Products AS p ON o.ProductID  = p.ProductID
GROUP BY c.CustomerName
HAVING COUNT(p.ProductName) > 1;

-- 11. All products with their orders, including never-ordered products (RIGHT JOIN)
SELECT o.OrderID, p.ProductID, p.ProductName
FROM Orders AS o RIGHT JOIN Products AS p ON o.ProductID = p.ProductID;

-- 12. Orders placed by customers from the USA
SELECT o.OrderID, c.CustomerName
FROM Customers AS c INNER JOIN Orders AS o ON c.CustomerID = o.CustomerID
WHERE c.Country = 'USA';
