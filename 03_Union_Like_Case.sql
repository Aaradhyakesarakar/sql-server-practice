/*==============================================================================
  03 Union Like Case  |  Author: Aradhya Rajesh Kesarkar
  UNION, LIKE wildcards, CASE and nested CASE
  Tool: Microsoft SQL Server (T-SQL)
==============================================================================*/

USE [Sales Database];
GO


/*==============================================================================
  1. UNION vs UNION ALL
==============================================================================*/

-- Rules: same number of columns, compatible data types, same column order.
-- Column names in the result come from the FIRST select.

-- UNION ALL keeps duplicates
SELECT c1, c2, c3 FROM append1
UNION ALL
SELECT c1, c2, c3 FROM append2;

-- UNION removes duplicates
SELECT c1, c2, c3 FROM append1
UNION
SELECT c1, c2, c3 FROM append2;

-- Aliases from the first SELECT are used in the output
SELECT c1 AS [column1], c2 AS [column2], c3 AS [column3] FROM append1
UNION
SELECT c1, c2, c3 FROM append2;

-- These FAIL:
-- SELECT c1, c2, c3 FROM append1 UNION SELECT c1, c2 FROM append2;   -- different column count
-- SELECT c1, c2, c3 FROM append1 UNION SELECT c1, c3, c2 FROM append2; -- c2 is text, c3 is int


/*==============================================================================
  2. LIKE OPERATOR & WILDCARDS  (Employees_US)
==============================================================================*/

-- %      = 0, 1 or many characters
-- _      = exactly 1 character
-- [abc]  = any ONE character from the list
-- [a-l]  = any ONE character in the range
-- [^abc] = any ONE character NOT in the list

-- 1. Last name starts with 'S'
SELECT * FROM Employees_US WHERE LastName LIKE 'S%';

-- 2. First name ends with 'a'
SELECT * FROM Employees_US WHERE FirstName LIKE '%a';

-- 3. Department contains 'Eng'
SELECT * FROM Employees_US WHERE Department LIKE '%Eng%';

-- 4. Last name is exactly 5 characters
SELECT * FROM Employees_US WHERE LastName LIKE '_____';

-- 5. First name starts with 'C' or 'D'
SELECT * FROM Employees_US WHERE FirstName LIKE '[CD]%';

-- 6. Last name contains 'son'
SELECT * FROM Employees_US WHERE LastName LIKE '%son%';

-- 7. 'i' is the second character of first name
SELECT * FROM Employees_US WHERE FirstName LIKE '_i%';

-- 8. Last name starts with a letter between A and L
SELECT * FROM Employees_US WHERE LastName LIKE '[A-L]%';

-- 9. First name does not contain 'o'
SELECT * FROM Employees_US WHERE FirstName NOT LIKE '%o%';

-- 10. Last name ends with 'a' and is exactly 5 characters
SELECT * FROM Employees_US WHERE LastName LIKE '____a';

-- 11. Department starts with 'Mar' and ends with 'ing'
SELECT * FROM Employees_US WHERE Department LIKE 'Mar%ing';

-- 12. 'a' is the third character of first name
SELECT * FROM Employees_US WHERE FirstName LIKE '__a%';

-- 13. Last name starts with 'Br' or 'Bl'
--     (Fixed: '[BrBL]%' only checks ONE character, so it is wrong for two-letter prefixes)
SELECT * FROM Employees_US WHERE LastName LIKE 'Br%' OR LastName LIKE 'Bl%';
-- or in one pattern:
SELECT * FROM Employees_US WHERE LastName LIKE 'B[rl]%';

-- 14. First name starts with a vowel
SELECT * FROM Employees_US WHERE FirstName LIKE '[aeiou]%';

-- 15. First name starts with a consonant
SELECT * FROM Employees_US WHERE FirstName LIKE '[^aeiou]%';

-- ---- Extra LIKE practice ----
SELECT * FROM Employees_US WHERE FirstName LIKE 'A%';            -- starts with A
SELECT * FROM Employees_US WHERE LastName  LIKE '%n';            -- ends with n
SELECT * FROM Employees_US WHERE FirstName LIKE '%ar%';          -- contains 'ar'
SELECT * FROM Employees_US WHERE LastName  LIKE '%ll%';          -- contains 'll'
SELECT * FROM Employees_US WHERE FirstName NOT LIKE 'A%';        -- does not start with A
SELECT * FROM Employees_US WHERE FirstName LIKE '___';           -- exactly 3 letters
SELECT * FROM Employees_US WHERE FirstName LIKE 'B__';           -- B + any 2 letters
SELECT * FROM Employees_US WHERE LastName  LIKE '__l%';          -- 'l' as third letter


/*==============================================================================
  3. CASE STATEMENT
==============================================================================*/

-- Categorise products by price
-- (Fixed: original "price <= 500 AND price < 200" was a logic error)
SELECT *,
       CASE
           WHEN Price > 500  THEN 'High'
           WHEN Price >= 200 THEN 'Medium'
           ELSE 'Low'
       END AS [Price Level]
FROM Products;

-- CASE inside ORDER BY: custom sort priority
SELECT * FROM Products
ORDER BY CASE
             WHEN Category = 'Electronics' THEN 1
             WHEN Category = 'Furniture'   THEN 2
             ELSE 3
         END;

-- ---- Practice ----
-- 1. Expensive vs Affordable
SELECT *, CASE WHEN Price >= 500 THEN 'Expensive' ELSE 'Affordable' END AS [PriceCategory]
FROM Products;

-- 2. Stock status
SELECT *, CASE WHEN StockQuantity >= 150 THEN 'High Stock' ELSE 'Low Stock' END AS [StockStatus]
FROM Products;

-- 3. Rating status
SELECT *, CASE WHEN Rating >= 4.5 THEN 'Excellent' ELSE 'Good' END AS [RatingStatus]
FROM Products;

-- 4. Category -> department type
SELECT *,
       CASE Category
           WHEN 'Electronics' THEN 'Tech'
           WHEN 'Furniture'   THEN 'Home'
           ELSE 'Lifestyle'
       END AS [DepartmentType]
FROM Products;

-- 5. Discount by category
SELECT *,
       CASE Category
           WHEN 'Electronics' THEN '10%'
           WHEN 'Furniture'   THEN '15%'
           ELSE '5%'
       END AS [Discount]
FROM Products;

-- 6. Supplier type
SELECT *, CASE WHEN Supplier = 'Comfort Co' THEN 'Premium Supplier' ELSE 'Regular Supplier' END AS [SupplierType]
FROM Products;

-- 7. Price range (Fixed: used > and < so prices of exactly 100 / 500 fell into the wrong band)
SELECT *,
       CASE
           WHEN Price >= 500 THEN 'Premium'
           WHEN Price >= 100 THEN 'Mid Range'
           ELSE 'Budget'
       END AS [PriceRange]
FROM Products;

-- 8. Inventory status (Fixed: boundaries 100 and 200 were left out of 'Normal')
SELECT *,
       CASE
           WHEN StockQuantity > 200  THEN 'Overstock'
           WHEN StockQuantity >= 100 THEN 'Normal'
           ELSE 'Low'
       END AS [Inventory Status]
FROM Products;

-- 9. Customer recommendation
SELECT *,
       CASE
           WHEN Rating >= 4.8 THEN 'Highly Recommended'
           WHEN Rating >= 4.5 THEN 'Recommended'
           ELSE 'Average'
       END AS [Customer Recommendation]
FROM Products;

-- 10. Warranty by category
SELECT *,
       CASE Category
           WHEN 'Electronics' THEN '2 Years'
           WHEN 'Furniture'   THEN '1 Year'
           ELSE 'No Warranty'
       END AS [Warranty]
FROM Products;

-- 11. Multiple conditions in one WHEN
SELECT ProductName,
       CASE WHEN Rating >= 4.7 AND Price > 100 THEN 'Best Deal' ELSE 'Normal' END AS [Special Offer]
FROM Products;

-- 12. Reorder alert
SELECT *, CASE WHEN StockQuantity < 60 THEN 'Reorder Immediately' ELSE 'Sufficient Stock' END AS [Reorder]
FROM Products;

-- 13. Product grade
SELECT *,
       CASE
           WHEN Rating >= 4.8 THEN 'Grade A'
           WHEN Rating >= 4.5 THEN 'Grade B'
           WHEN Rating >= 4.2 THEN 'Grade C'
           ELSE 'Grade D'
       END AS [Product Grade]
FROM Products;

-- 14. Product type
SELECT *,
       CASE
           WHEN Price > 500 AND Rating > 4.5 THEN 'Premium Product'
           WHEN Category = 'Accessories'     THEN 'Daily Use'
           ELSE 'Standard Product'
       END AS [Product Type]
FROM Products;

-- ---- Nested CASE: a CASE inside another CASE ----
-- Group products by category AND price into Premium / Affordable
SELECT *,
       CASE
           WHEN Category = 'Electronics' THEN
               CASE WHEN Price >= 300 THEN 'Premium Electronics' ELSE 'Affordable Electronics' END
           WHEN Category = 'Furniture' THEN
               CASE WHEN Price >= 250 THEN 'Premium Furniture'   ELSE 'Affordable Furniture' END
           ELSE
               CASE WHEN Price >= 25  THEN 'Premium Accessories' ELSE 'Affordable Accessories' END
       END AS [Groups]
FROM Products;

-- Nested 1: Electronics premium vs regular, everything else = Other
SELECT *,
       CASE
           WHEN Category = 'Electronics' THEN
               CASE WHEN Price >= 500 THEN 'Premium Electronics' ELSE 'Regular Electronics' END
           ELSE 'Other Products'
       END AS [ProductCategory]
FROM Products;

-- Nested 2: Inventory status using stock AND rating
SELECT *,
       CASE
           WHEN StockQuantity >= 100 THEN
               CASE WHEN Rating >= 4.5 THEN 'Top Stock' ELSE 'Normal Stock' END
           ELSE
               CASE WHEN Rating >= 4.5 THEN 'Low Stock But Popular' ELSE 'Low Stock' END
       END AS [Inventory Status]
FROM Products;

-- Nested 3: Discount offer
SELECT *,
       CASE
           WHEN Category = 'Electronics' THEN
               CASE WHEN Rating >= 4.7 THEN '20% Discount' ELSE '10% Discount' END
           ELSE
               CASE WHEN Price >= 100 THEN '15% Discount' ELSE '5% Discount' END
       END AS [DiscountOffer]
FROM Products;
