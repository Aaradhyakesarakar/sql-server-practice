/*==============================================================================
  04 SQL Constraints  |  Author: Aradhya Rajesh Kesarkar
  Constraints: NOT NULL, UNIQUE, CHECK, DEFAULT, PRIMARY KEY, FOREIGN KEY
  Tool: Microsoft SQL Server (T-SQL)
==============================================================================*/


/*==============================================================================
  1. CONSTRAINTS
==============================================================================*/

-- Create the database only if it doesn't exist yet
IF DB_ID('constraints') IS NULL CREATE DATABASE constraints;
GO
USE constraints;
GO

-- Clean start so the file can be re-run: drop child tables before parent tables
DROP TABLE IF EXISTS Orders;
DROP TABLE IF EXISTS Students;
DROP TABLE IF EXISTS test_foreign_key_2;
DROP TABLE IF EXISTS test_foreign_key;
DROP TABLE IF EXISTS test_primary_key;
DROP TABLE IF EXISTS test_pk_4;
DROP TABLE IF EXISTS test_pk_1;
DROP TABLE IF EXISTS test_default;
DROP TABLE IF EXISTS test_check;
DROP TABLE IF EXISTS test_unique;
DROP TABLE IF EXISTS test_not_null;
GO

-- ---------- 1.1 NOT NULL ----------
CREATE TABLE test_not_null (
    EID        INT NOT NULL,
    FirstName  VARCHAR(256),
    Age        TINYINT
);

INSERT INTO test_not_null VALUES (1, 'Aradhya', 20), (2, 'Aman', 24), (3, 'Advait', 21);

-- Fails: EID does not allow NULL
-- INSERT INTO test_not_null (FirstName) VALUES ('Hardik');

-- Add NOT NULL to an existing table (existing data must have no NULLs)
ALTER TABLE test_not_null ALTER COLUMN FirstName VARCHAR(256) NOT NULL;
ALTER TABLE test_not_null ALTER COLUMN Age TINYINT NOT NULL;

SELECT * FROM test_not_null;   -- 3 rows: Aradhya, Aman, Advait

-- ---------- 1.2 UNIQUE ----------
CREATE TABLE test_unique (
    SID        INT UNIQUE,
    Firstname  VARCHAR(256),
    Lastname   VARCHAR(256),
    Age        TINYINT
);

INSERT INTO test_unique VALUES
    (1, 'Aradhya', 'Kesarkar', 20),
    (2, 'Shikha',  'Singh',    23),
    (3, 'Aman',    'Sanodiya', 23),
    (4, 'Advait',  'Raje',     21);

-- Fails: duplicate key value (2)
-- INSERT INTO test_unique (SID, Firstname) VALUES (2, 'Vishaka');

-- Add UNIQUE to an existing table
ALTER TABLE test_unique ADD UNIQUE (Firstname);
-- Note: SQL Server allows only ONE NULL in a UNIQUE column

SELECT * FROM test_unique;    -- 4 rows (SID 1 to 4)

-- ---------- 1.3 CHECK ----------
CREATE TABLE test_check (
    EID        INT,
    Firstname  VARCHAR(256),
    Age        TINYINT CHECK (Age >= 18)
);

INSERT INTO test_check VALUES (1, 'Aradhya', 20), (2, 'Aman', 24), (3, 'Advait', 21);

-- Fails: conflicts with CHECK constraint (Age >= 18)
-- INSERT INTO test_check VALUES (4, 'Shikha', 17);

ALTER TABLE test_check ADD CHECK (EID < 100);

SELECT * FROM test_check;     -- 3 rows: Aradhya 20, Aman 24, Advait 21

-- ---------- 1.4 DEFAULT ----------
CREATE TABLE test_default (
    EID        INT DEFAULT 5,
    Firstname  VARCHAR(256) DEFAULT 'Rohit',
    Lastname   VARCHAR(256),
    Age        TINYINT
);

INSERT INTO test_default VALUES (1, 'Aradhya', 'Kesarkar', 20);
INSERT INTO test_default (EID, Firstname) VALUES (2, 'Aman');       -- Lastname, Age = NULL
INSERT INTO test_default (Lastname, Age)  VALUES ('Sharma', 34);    -- EID = 5, Firstname = 'Rohit'

ALTER TABLE test_default ADD DEFAULT 44 FOR Age;
INSERT INTO test_default (EID, Firstname, Lastname) VALUES (3, 'Vedant', 'Kande');  -- Age = 44

-- Aman keeps Age = NULL because the DEFAULT on Age was added AFTER his row was inserted
SELECT * FROM test_default;

-- ---------- 1.5 PRIMARY KEY ----------
-- Unique + NOT NULL, only ONE per table (can span multiple columns)
CREATE TABLE test_pk_1 (
    Eid        INT PRIMARY KEY,
    Gender     CHAR(1),
    Age        TINYINT,
    Firstname  VARCHAR(256)
);

INSERT INTO test_pk_1 VALUES (1, 'M', 23, 'Mayank');
-- Fails: duplicate primary key value (1)
-- INSERT INTO test_pk_1 VALUES (1, 'F', 19, 'Priya');
-- Fails: primary key cannot be NULL
-- INSERT INTO test_pk_1 VALUES (NULL, 'M', 25, 'Raj');

SELECT * FROM test_pk_1;      -- 1 row: Mayank

-- Adding a PK to an existing table: the column must already be NOT NULL,
-- and the table must not already have a primary key.
CREATE TABLE test_pk_4 (
    EID        INT NOT NULL,
    Firstname  VARCHAR(256),
    Age        TINYINT NOT NULL
);
ALTER TABLE test_pk_4 ADD PRIMARY KEY (EID, Age);   -- composite primary key

SELECT * FROM test_pk_4;      -- empty table, structure only

-- ---------- 1.6 FOREIGN KEY ----------
-- Value must exist in the parent table's key (NULL is allowed)
CREATE TABLE test_primary_key (
    ID    INT PRIMARY KEY,
    name  VARCHAR(256)
);
INSERT INTO test_primary_key VALUES (1, 'Mayank'), (2, 'Raj'), (3, 'Jayant');

SELECT * FROM test_primary_key;   -- 3 rows

CREATE TABLE test_foreign_key (
    ID      INT FOREIGN KEY REFERENCES test_primary_key(ID),
    course  VARCHAR(256)
);

INSERT INTO test_foreign_key VALUES (1, 'A');       -- OK, 1 exists in parent
INSERT INTO test_foreign_key VALUES (NULL, 'B');    -- OK, NULL allowed
-- INSERT INTO test_foreign_key VALUES (5, 'C');    -- Fails: 5 not in parent table

SELECT * FROM test_foreign_key;   -- 2 rows: (1, A) and (NULL, B)

-- Adding a foreign key to an existing table
CREATE TABLE test_foreign_key_2 (ID INT, course VARCHAR(256));
ALTER TABLE test_foreign_key_2 ADD FOREIGN KEY (ID) REFERENCES test_primary_key(ID);

-- Students (parent) -> Orders (child)
CREATE TABLE Students (
    Student_ID  INT PRIMARY KEY,
    Firstname   VARCHAR(256)
);

CREATE TABLE Orders (
    ORDER_ID  INT FOREIGN KEY REFERENCES Students(Student_ID),
    Course    VARCHAR(256)
);

INSERT INTO Students VALUES (1, 'Aradhya'), (2, 'Aditya'), (3, 'Advait'), (4, 'Shikha');
INSERT INTO Orders   VALUES (1, 'A'), (1, 'B'), (NULL, 'D');
-- Fails: Student_ID 5 does not exist
-- INSERT INTO Orders VALUES (5, 'E');

SELECT * FROM Students;
SELECT * FROM Orders;         -- 3 rows: (1, A), (1, B), (NULL, D)
