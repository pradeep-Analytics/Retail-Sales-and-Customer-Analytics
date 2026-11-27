-- =============================================
--RETAIL SALES ANALYSIS PROJECT
-- DAY 1: DATABASE CREATION AND DATA IMPORT
-- =============================================


---------------------------------------------------------------------------------------------
CREATE DATABASE RETAIL_SALES_ANALYSIS;

----------------------------------------------------------------
SELECT NAME
FROM SYS.DATABASES
WHERE NAME = 'RETAIL_SALES_ANALYSIS'

-------------------------------------------------------------------
-------->
USE RETAIL_SALES_ANALYSIS

CREATE TABLE CUSTOMERS 
(
  CUSTOMER_ID INT PRIMARY KEY,
  CUSTOMER_NAME VARCHAR (100) NOT NULL,
  GENDER VARCHAR (20),
  EMAIL VARCHAR (150),
  PHONE VARCHAR (15),
  CITY VARCHAR (50),
  STATE VARCHAR (50),
  REGISTRATION_DATE DATE
  );

  SELECT * FROM CUSTOMERS

  EXEC SP_HELP 'Customers';

  -------------------------------------------------------

  USE RETAIL_SALES_ANALYSIS

  CREATE TABLE CATEGORIES
  (
    CATEGORY_ID INT PRIMARY KEY,
	CATEGORY_NAME VARCHAR(100) NOT NULL UNIQUE,
	CATEGORY_DESCRIPTION VARCHAR (250)
	);

  SELECT * FROM CATEGORIES

  EXEC SP_HELP 'Categories';

-------------------------------------------------->
  USE RETAIL_SALES_ANALYSIS

CREATE TABLE PRODUCTS
(
    Product_ID INT PRIMARY KEY,
    Product_Name VARCHAR(150) NOT NULL,
    Category_ID INT NOT NULL,
    Brand VARCHAR(100),
    Price DECIMAL(10,2) NOT NULL CHECK (Price > 0),
    Cost DECIMAL(10,2) NOT NULL CHECK (Cost >= 0),

    FOREIGN KEY (Category_ID)
    REFERENCES Categories(Category_ID)
);
SELECT * FROM Products;

EXEC SP_HELP 'Products';

---------------------------------------------------->
  USE RETAIL_SALES_ANALYSIS

CREATE TABLE Stores
(
    Store_ID INT PRIMARY KEY,
    Store_Name VARCHAR(100) NOT NULL,
    City VARCHAR(50) NOT NULL,
    State VARCHAR(50) NOT NULL,
    Store_Type VARCHAR(50),
    Opening_Date DATE
); 

SELECT * FROM Stores;

EXEC SP_HELP 'Stores';

----------------------------------------------------------->

  USE RETAIL_SALES_ANALYSIS

CREATE TABLE Orders
(
    Order_ID INT PRIMARY KEY,
    Customer_ID INT NOT NULL,
    Store_ID INT NOT NULL,
    Order_Date DATE NOT NULL,
    Payment_Method VARCHAR(50) NOT NULL,
    Order_Status VARCHAR(20) NOT NULL,

    FOREIGN KEY (Customer_ID)
    REFERENCES Customers(Customer_ID),

    FOREIGN KEY (Store_ID)
    REFERENCES Stores(Store_ID),

    CHECK (Order_Status IN
    ('Completed', 'Cancelled', 'Pending'))
);

SELECT * FROM Orders;

EXEC SP_HELP 'Orders';

-------------------------------------------------------------->

  USE RETAIL_SALES_ANALYSIS

CREATE TABLE Order_Details
(
    Detail_ID INT PRIMARY KEY,
    Order_ID INT NOT NULL,
    Product_ID INT NOT NULL,
    Quantity INT NOT NULL CHECK (Quantity > 0),
    Unit_Price DECIMAL(10,2) NOT NULL CHECK (Unit_Price > 0),
    Unit_Cost DECIMAL(10,2) NOT NULL CHECK (Unit_Cost >= 0),
    Discount DECIMAL(5,2) NOT NULL DEFAULT 0
    CHECK (Discount BETWEEN 0 AND 100),

    FOREIGN KEY (Order_ID)
    REFERENCES Orders(Order_ID),

    FOREIGN KEY (Product_ID)
    REFERENCES Products(Product_ID)
);

SELECT * FROM Order_Details;

EXEC SP_HELP 'Order_Details';

-------------------------------------------------------------------------->

  USE RETAIL_SALES_ANALYSIS

CREATE TABLE Returns
(
    Return_ID INT PRIMARY KEY,
    Detail_ID INT NOT NULL,
    Return_Date DATE NOT NULL,
    Return_Quantity INT NOT NULL
    CHECK (Return_Quantity > 0),
    Return_Reason VARCHAR(250),
    Refund_Amount DECIMAL(12,2) NOT NULL
    CHECK (Refund_Amount >= 0),

    FOREIGN KEY (Detail_ID)
    REFERENCES Order_Details(Detail_ID)
);

SELECT * FROM Returns;

EXEC SP_HELP 'Returns';

------------------------------------------------------------------------------>
--TABLES CREATED

--1. Customers
--2. Categories
--3. Products
--4. Stores
--5. Orders
--6. Order_Details
--7. Returns  

---------------------------------------------------------------------->
----Verify all seven tables

  USE RETAIL_SALES_ANALYSIS

SELECT TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_TYPE = 'BASE TABLE'
ORDER BY TABLE_NAME;

 ------------------------------------------------------->
 ---Verify foreign key relationships


 SELECT
    OBJECT_NAME(parent_object_id) AS Child_Table,
    OBJECT_NAME(referenced_object_id) AS Parent_Table
FROM SYS.FOREIGN_KEYS
ORDER BY Child_Table, Parent_Table;

------------------------------------------------------------------------->


--> DATESETS IMPORTING  

------------------------------------------------>
USE RETAIL_SALES_ANALYSIS;

BULK INSERT dbo.Customers
FROM 'C:\Users\DELL\OneDrive\Desktop\Retail sales and customer analysis\raw data sets\Customers.csv'
WITH
(
    FORMAT = 'CSV',
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '0x0a',
    KEEPNULLS,
    CHECK_CONSTRAINTS
);


SELECT COUNT(*) AS Total_Customers
FROM Customers;

SELECT TOP 10 *
FROM Customers
ORDER BY Customer_ID;

SELECT * FROM CUSTOMERS

--------------------------------------->

USE RETAIL_SALES_ANALYSIS;

BULK INSERT dbo.Categories
FROM 'C:\Users\DELL\OneDrive\Desktop\Retail sales and customer analysis\raw data sets\Categories.csv'
WITH
(
    FORMAT = 'CSV',
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '0x0a',
    KEEPNULLS,
    CHECK_CONSTRAINTS
);

SELECT COUNT(*) AS Total_Categories
FROM Categories;

SELECT * FROM Categories;

------------------------------------------------>

USE RETAIL_SALES_ANALYSIS;

BULK INSERT dbo.Products
FROM 'C:\Users\DELL\OneDrive\Desktop\Retail sales and customer analysis\raw data sets\Products.csv'
WITH
(
    FORMAT = 'CSV',
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '0x0a',
    KEEPNULLS,
    CHECK_CONSTRAINTS
);

SELECT COUNT(*) AS Total_Products
FROM Products;

SELECT * FROM Products;

------------------------------>

USE RETAIL_SALES_ANALYSIS;

BULK INSERT dbo.Stores
FROM 'C:\Users\DELL\OneDrive\Desktop\Retail sales and customer analysis\raw data sets\Stores.csv'
WITH
(
    FORMAT = 'CSV',
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '0x0a',
    KEEPNULLS,
    CHECK_CONSTRAINTS
);

SELECT COUNT(*) AS Total_Stores
FROM Stores;

SELECT * FROM Stores;

------------------------------------------------------------>

USE RETAIL_SALES_ANALYSIS;

BULK INSERT dbo.Orders
FROM 'C:\Users\DELL\OneDrive\Desktop\Retail sales and customer analysis\raw data sets\Orders.csv'
WITH
(
    FORMAT = 'CSV',
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '0x0d0a',
    KEEPNULLS,
    CHECK_CONSTRAINTS
);

SELECT COUNT(*) AS Total_Orders
FROM dbo.Orders;

SELECT * FROM Orders
------------------------------------------>


USE RETAIL_SALES_ANALYSIS;

BULK INSERT dbo.Order_Details
FROM 'C:\Users\DELL\OneDrive\Desktop\Retail sales and customer analysis\raw data sets\Order_Details.csv'
WITH
(
    FORMAT = 'CSV',
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '0x0d0a',
    KEEPNULLS,
    CHECK_CONSTRAINTS
);

SELECT COUNT(*) AS Total_Order_Details
FROM Order_Details;

SELECT TOP 10 *
FROM Order_Details
ORDER BY Detail_ID;
 
 SELECT * FROM Order_Details
----------------------------------------------------->

USE RETAIL_SALES_ANALYSIS;

BULK INSERT dbo.Returns
FROM 'C:\Users\DELL\OneDrive\Desktop\Retail sales and customer analysis\raw data sets\Returns.csv'
WITH
(
    FORMAT = 'CSV',
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '0x0d0a',
    KEEPNULLS,
    CHECK_CONSTRAINTS
);

SELECT COUNT(*) AS Total_Returns
FROM Returns;

SELECT TOP 10 *
FROM Returns
ORDER BY Return_ID;

SELECT * FROM Returns

------------------------------------------------->

----all seven tables together
-------------------------------------------------->

USE RETAIL_SALES_ANALYSIS;

SELECT 'Customers' AS Table_Name,
COUNT(*) AS Total_Records
FROM Customers

UNION ALL

SELECT 'Categories', COUNT(*)
FROM Categories

UNION ALL

SELECT 'Products', COUNT(*)
FROM Products

UNION ALL

SELECT 'Stores', COUNT(*)
FROM Stores

UNION ALL

SELECT 'Orders', COUNT(*)
FROM Orders

UNION ALL

SELECT 'Order_Details', COUNT(*)
FROM Order_Details

UNION ALL

SELECT 'Returns', COUNT(*)
FROM Returns;

------------------------------------------------------->

