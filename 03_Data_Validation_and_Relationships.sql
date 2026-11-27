/*
====================================================
PROJECT: RETAIL SALES AND CUSTOMER ANALYTICS
DAY 3: DATA VALIDATION AND RELATIONSHIPS
DATABASE: RETAIL_SALES_ANALYSIS
TOOL: SQL SERVER MANAGEMENT STUDIO
====================================================
*/

USE RETAIL_SALES_ANALYSIS;
GO

-- TASK 1: DATABASE STRUCTURE VERIFICATION


SELECT
    TABLE_SCHEMA,
    TABLE_NAME,
    TABLE_TYPE
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_TYPE = 'BASE TABLE'
ORDER BY TABLE_NAME;

-- TASK 2: PRIMARY KEY VALIDATION

-- Identify primary keys in all tables

SELECT
    TC.TABLE_NAME,
    KU.COLUMN_NAME AS Primary_Key_Column,
    TC.CONSTRAINT_NAME,
    TC.CONSTRAINT_TYPE
FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS TC
INNER JOIN INFORMATION_SCHEMA.KEY_COLUMN_USAGE KU
ON TC.CONSTRAINT_NAME = KU.CONSTRAINT_NAME
AND TC.CONSTRAINT_SCHEMA = KU.CONSTRAINT_SCHEMA
WHERE TC.CONSTRAINT_TYPE = 'PRIMARY KEY'
ORDER BY TC.TABLE_NAME;


-- Verify primary key uniqueness and NULL values

SELECT
    'Customers' AS Table_Name,
    COUNT(*) AS Total_Records,
    COUNT(DISTINCT Customer_ID) AS Unique_IDs,
    COUNT(*) - COUNT(Customer_ID) AS Null_IDs,
    COUNT(Customer_ID) - COUNT(DISTINCT Customer_ID) AS Duplicate_IDs
FROM Customers

UNION ALL

SELECT
    'Categories',
    COUNT(*),
    COUNT(DISTINCT Category_ID),
    COUNT(*) - COUNT(Category_ID),
    COUNT(Category_ID) - COUNT(DISTINCT Category_ID)
FROM Categories

UNION ALL

SELECT
    'Products',
    COUNT(*),
    COUNT(DISTINCT Product_ID),
    COUNT(*) - COUNT(Product_ID),
    COUNT(Product_ID) - COUNT(DISTINCT Product_ID)
FROM Products

UNION ALL

SELECT
    'Stores',
    COUNT(*),
    COUNT(DISTINCT Store_ID),
    COUNT(*) - COUNT(Store_ID),
    COUNT(Store_ID) - COUNT(DISTINCT Store_ID)
FROM Stores

UNION ALL

SELECT
    'Orders',
    COUNT(*),
    COUNT(DISTINCT Order_ID),
    COUNT(*) - COUNT(Order_ID),
    COUNT(Order_ID) - COUNT(DISTINCT Order_ID)
FROM Orders

UNION ALL

SELECT
    'Order_Details',
    COUNT(*),
    COUNT(DISTINCT Detail_ID),
    COUNT(*) - COUNT(Detail_ID),
    COUNT(Detail_ID) - COUNT(DISTINCT Detail_ID)
FROM Order_Details

UNION ALL

SELECT
    'Returns',
    COUNT(*),
    COUNT(DISTINCT Return_ID),
    COUNT(*) - COUNT(Return_ID),
    COUNT(Return_ID) - COUNT(DISTINCT Return_ID)
FROM Returns;


-- TASK 3: FOREIGN KEY VALIDATION

-- Identify foreign key relationships

SELECT
    FK.NAME AS Foreign_Key_Name,
    OBJECT_NAME(FK.PARENT_OBJECT_ID) AS Child_Table,
    COL_NAME(FKC.PARENT_OBJECT_ID,
             FKC.PARENT_COLUMN_ID) AS Foreign_Key_Column,
    OBJECT_NAME(FK.REFERENCED_OBJECT_ID) AS Parent_Table,
    COL_NAME(FKC.REFERENCED_OBJECT_ID,
             FKC.REFERENCED_COLUMN_ID) AS Referenced_Column
FROM SYS.FOREIGN_KEYS FK
INNER JOIN SYS.FOREIGN_KEY_COLUMNS FKC
ON FK.OBJECT_ID = FKC.CONSTRAINT_OBJECT_ID
ORDER BY Child_Table, Foreign_Key_Column;

-- Check foreign key constraint status

SELECT
    NAME AS Foreign_Key_Name,
    OBJECT_NAME(PARENT_OBJECT_ID) AS Child_Table,
    OBJECT_NAME(REFERENCED_OBJECT_ID) AS Parent_Table,
    IS_DISABLED,
    IS_NOT_TRUSTED
FROM SYS.FOREIGN_KEYS;


-- TASK 4: REFERENTIAL INTEGRITY VALIDATION

-- Identify orphan records across all relationships

SELECT
    'Products - Categories' AS Relationship,
    COUNT(*) AS Orphan_Records
FROM Products P
LEFT JOIN Categories C
ON P.Category_ID = C.Category_ID
WHERE C.Category_ID IS NULL

UNION ALL

SELECT
    'Orders - Customers',
    COUNT(*)
FROM Orders O
LEFT JOIN Customers C
ON O.Customer_ID = C.Customer_ID
WHERE C.Customer_ID IS NULL

UNION ALL

SELECT
    'Orders - Stores',
    COUNT(*)
FROM Orders O
LEFT JOIN Stores S
ON O.Store_ID = S.Store_ID
WHERE S.Store_ID IS NULL

UNION ALL

SELECT
    'Order_Details - Orders',
    COUNT(*)
FROM Order_Details OD
LEFT JOIN Orders O
ON OD.Order_ID = O.Order_ID
WHERE O.Order_ID IS NULL

UNION ALL

SELECT
    'Order_Details - Products',
    COUNT(*)
FROM Order_Details OD
LEFT JOIN Products P
ON OD.Product_ID = P.Product_ID
WHERE P.Product_ID IS NULL

UNION ALL

SELECT
    'Returns - Order_Details',
    COUNT(*)
FROM Returns R
LEFT JOIN Order_Details OD
ON R.Detail_ID = OD.Detail_ID
WHERE OD.Detail_ID IS NULL;


-- TASK 5: CHECK CONSTRAINT VALIDATION

-- Identify existing CHECK constraints

SELECT
    OBJECT_NAME(PARENT_OBJECT_ID) AS Table_Name,
    NAME AS Constraint_Name,
    DEFINITION AS Check_Condition,
    IS_DISABLED,
    IS_NOT_TRUSTED
FROM SYS.CHECK_CONSTRAINTS
ORDER BY Table_Name, Constraint_Name;

-- TASK 6: UNIQUE AND DEFAULT CONSTRAINT VALIDATION

-- Identify existing UNIQUE constraints

SELECT
    TC.TABLE_NAME,
    KU.COLUMN_NAME,
    TC.CONSTRAINT_NAME,
    TC.CONSTRAINT_TYPE
FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS TC
INNER JOIN INFORMATION_SCHEMA.KEY_COLUMN_USAGE KU
ON TC.CONSTRAINT_NAME = KU.CONSTRAINT_NAME
AND TC.CONSTRAINT_SCHEMA = KU.CONSTRAINT_SCHEMA
WHERE TC.CONSTRAINT_TYPE = 'UNIQUE';


-- Identify existing DEFAULT constraints

SELECT
    OBJECT_NAME(PARENT_OBJECT_ID) AS Table_Name,
    COL_NAME(PARENT_OBJECT_ID,
             PARENT_COLUMN_ID) AS Column_Name,
    NAME AS Constraint_Name,
    DEFINITION AS Default_Value
FROM SYS.DEFAULT_CONSTRAINTS
ORDER BY Table_Name, Column_Name;


-- TASK 7: NOT NULL CONSTRAINT VALIDATION

SELECT
    TABLE_NAME,
    COLUMN_NAME,
    DATA_TYPE,
    IS_NULLABLE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'dbo'
ORDER BY TABLE_NAME, ORDINAL_POSITION;

-- TASK 8: RELATIONSHIP CARDINALITY VALIDATION

-- Customers and Orders Relationship

SELECT
    C.Customer_ID,
    C.Customer_Name,
    COUNT(O.Order_ID) AS Total_Orders
FROM Customers C
LEFT JOIN Orders O
ON C.Customer_ID = O.Customer_ID
GROUP BY C.Customer_ID, C.Customer_Name
ORDER BY Total_Orders DESC;


-- Categories and Products Relationship

SELECT
    C.Category_ID,
    C.Category_Name,
    COUNT(P.Product_ID) AS Total_Products
FROM Categories C
LEFT JOIN Products P
ON C.Category_ID = P.Category_ID
GROUP BY C.Category_ID, C.Category_Name
ORDER BY Total_Products DESC;


-- Stores and Orders Relationship

SELECT
    S.Store_ID,
    S.Store_Name,
    S.City,
    COUNT(O.Order_ID) AS Total_Orders
FROM Stores S
LEFT JOIN Orders O
ON S.Store_ID = O.Store_ID
GROUP BY S.Store_ID, S.Store_Name, S.City
ORDER BY Total_Orders DESC;

-- Orders and Order_Details Relationship

SELECT
    O.Order_ID,
    COUNT(OD.Detail_ID) AS Total_Order_Details
FROM Orders O
LEFT JOIN Order_Details OD
ON O.Order_ID = OD.Order_ID
GROUP BY O.Order_ID
ORDER BY Total_Order_Details DESC;

-- Products and Order_Details Relationship

SELECT
    P.Product_ID,
    P.Product_Name,
    COUNT(OD.Detail_ID) AS Total_Order_Details
FROM Products P
LEFT JOIN Order_Details OD
ON P.Product_ID = OD.Product_ID
GROUP BY P.Product_ID, P.Product_Name
ORDER BY Total_Order_Details DESC;

-- Order_Details and Returns Relationship

SELECT
    OD.Detail_ID,
    COUNT(R.Return_ID) AS Total_Returns
FROM Order_Details OD
LEFT JOIN Returns R
ON OD.Detail_ID = R.Detail_ID
GROUP BY OD.Detail_ID
ORDER BY Total_Returns DESC;


-- TASK 9: BUSINESS LOGIC VALIDATION

-- Validate Return Quantity

SELECT
    OD.Detail_ID,
    OD.Quantity AS Purchased_Quantity,
    SUM(R.Return_Quantity) AS Returned_Quantity
FROM Order_Details OD
INNER JOIN Returns R
ON OD.Detail_ID = R.Detail_ID
GROUP BY OD.Detail_ID, OD.Quantity
HAVING SUM(R.Return_Quantity) > OD.Quantity;


-- Validate Return Date

SELECT
    R.Return_ID,
    O.Order_ID,
    O.Order_Date,
    R.Return_Date,
    DATEDIFF(DAY, O.Order_Date, R.Return_Date)
        AS Return_Days
FROM Returns R
INNER JOIN Order_Details OD
ON R.Detail_ID = OD.Detail_ID
INNER JOIN Orders O
ON OD.Order_ID = O.Order_ID
WHERE R.Return_Date < O.Order_Date;


-- Validate Refund Amount

SELECT
    R.Return_ID,
    OD.Detail_ID,
    R.Return_Quantity,
    OD.Unit_Price,
    OD.Discount,
    R.Refund_Amount,
    ROUND(R.Return_Quantity * OD.Unit_Price *
    (1 - OD.Discount / 100.0), 2)
        AS Maximum_Refund
FROM Returns R
INNER JOIN Order_Details OD
ON R.Detail_ID = OD.Detail_ID
WHERE R.Refund_Amount >
    ROUND(R.Return_Quantity * OD.Unit_Price *
    (1 - OD.Discount / 100.0), 2);


	-- TASK 10: FINAL DATABASE INTEGRITY VALIDATION

DBCC CHECKCONSTRAINTS WITH ALL_CONSTRAINTS;

