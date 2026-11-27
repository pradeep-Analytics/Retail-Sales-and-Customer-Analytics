-- =============================================
-- PROJECT: RETAIL SALES AND CUSTOMER ANALYTICS
-- DAY 2: DATA CLEANING AND TRANSFORMATION
-- =============================================

USE RETAIL_SALES_ANALYSIS;
GO

-- TASK 1: INSPECT RAW DATA

-- Inspect Customers table

SELECT TOP 20 *
FROM Customers
ORDER BY Customer_ID;

-- Inspect Categories table

SELECT TOP 20 *
FROM Categories
ORDER BY Category_ID;

-- Inspect Products table

SELECT TOP 20 *
FROM Products
ORDER BY Product_ID;

-- Inspect Stores table

SELECT TOP 20 *
FROM Stores
ORDER BY Store_ID;

-- Inspect Orders table

SELECT TOP 20 *
FROM Orders
ORDER BY Order_ID;

-- Inspect Order_Details table

SELECT TOP 20 *
FROM Order_Details
ORDER BY Detail_ID;

-- Inspect Returns table

SELECT TOP 20 *
FROM Returns
ORDER BY Return_ID;

------------------------------------------------------>

-- TASK 2: IDENTIFY NULL VALUES

-- Find customers with missing gender

SELECT *
FROM Customers
WHERE Gender IS NULL;


SELECT COUNT(*) AS Missing_Gender
FROM Customers
WHERE Gender IS NULL;

SELECT COUNT(*) AS Missing_Phone
FROM Customers
WHERE Phone IS NULL;

-- Check NULL values in customers

SELECT
    COUNT(*) AS Total_Customers,
    COUNT(*) - COUNT(Customer_ID) AS Missing_ID,
    COUNT(*) - COUNT(Customer_Name) AS Missing_Name,
    COUNT(*) - COUNT(Gender) AS Missing_Gender,
    COUNT(*) - COUNT(Email) AS Missing_Email,
    COUNT(*) - COUNT(Phone) AS Missing_Phone,
    COUNT(*) - COUNT(City) AS Missing_City,
    COUNT(*) - COUNT(State) AS Missing_State,
    COUNT(*) - COUNT(Registration_Date) AS Missing_Date
FROM Customers;

-----------------------------------------------------------------
-- Check NULL values in Categories

SELECT
    COUNT(*) AS Total_Categories,
    COUNT(*) - COUNT(Category_ID) AS Missing_ID,
    COUNT(*) - COUNT(Category_Name) AS Missing_Name,
    COUNT(*) - COUNT(Category_Description) AS Missing_Description
FROM Categories;

----------------------------------------------------------------------

-- Check NULL values in Products

SELECT
    COUNT(*) AS Total_Products,
    COUNT(*) - COUNT(Product_ID) AS Missing_ID,
    COUNT(*) - COUNT(Product_Name) AS Missing_Name,
    COUNT(*) - COUNT(Category_ID) AS Missing_Category,
    COUNT(*) - COUNT(Brand) AS Missing_Brand,
    COUNT(*) - COUNT(Price) AS Missing_Price,
    COUNT(*) - COUNT(Cost) AS Missing_Cost
FROM Products;


-----------------------------------------------------------

-- Check NULL values in Stores

SELECT
    COUNT(*) AS Total_Stores,
    COUNT(*) - COUNT(Store_ID) AS Missing_ID,
    COUNT(*) - COUNT(Store_Name) AS Missing_Name,
    COUNT(*) - COUNT(City) AS Missing_City,
    COUNT(*) - COUNT(State) AS Missing_State,
    COUNT(*) - COUNT(Store_Type) AS Missing_Type,
    COUNT(*) - COUNT(Opening_Date) AS Missing_Date
FROM Stores;

----------------------------------------------------------------

-- Check NULL values in Orders

SELECT
    COUNT(*) AS Total_Orders,
    COUNT(*) - COUNT(Order_ID) AS Missing_ID,
    COUNT(*) - COUNT(Customer_ID) AS Missing_Customer,
    COUNT(*) - COUNT(Store_ID) AS Missing_Store,
    COUNT(*) - COUNT(Order_Date) AS Missing_Date,
    COUNT(*) - COUNT(Payment_Method) AS Missing_Payment,
    COUNT(*) - COUNT(Order_Status) AS Missing_Status
FROM Orders;

----------------------------------------------------------------

-- Check NULL values in Order_Details

SELECT
    COUNT(*) AS Total_Order_Details,
    COUNT(*) - COUNT(Detail_ID) AS Missing_ID,
    COUNT(*) - COUNT(Order_ID) AS Missing_Order,
    COUNT(*) - COUNT(Product_ID) AS Missing_Product,
    COUNT(*) - COUNT(Quantity) AS Missing_Quantity,
    COUNT(*) - COUNT(Unit_Price) AS Missing_Price,
    COUNT(*) - COUNT(Unit_Cost) AS Missing_Cost,
    COUNT(*) - COUNT(Discount) AS Missing_Discount
FROM Order_Details;
---------------------------------------------------------

-- Check NULL values in Returns

SELECT
    COUNT(*) AS Total_Returns,
    COUNT(*) - COUNT(Return_ID) AS Missing_ID,
    COUNT(*) - COUNT(Detail_ID) AS Missing_Detail,
    COUNT(*) - COUNT(Return_Date) AS Missing_Date,
    COUNT(*) - COUNT(Return_Quantity) AS Missing_Quantity,
    COUNT(*) - COUNT(Return_Reason) AS Missing_Reason,
    COUNT(*) - COUNT(Refund_Amount) AS Missing_Refund
FROM Returns;

--------------------------------------------------------------------------->
-- TASK 3: HANDLE MISSING VALUES

-- Replace NULL values in query output using ISNULL

SELECT
    Customer_ID,
    Customer_Name,
    ISNULL(Gender, 'Unknown') AS Gender,
    ISNULL(Email, 'Not Available') AS Email,
    ISNULL(Phone, 'Not Available') AS Phone,
    City,
    State,
    Registration_Date
FROM Customers;

--------------------------------------------------------->

SELECT
    Customer_ID,
    Customer_Name,
    COALESCE(Gender, 'Unknown') AS Gender,
    COALESCE(Email, 'Not Available') AS Email,
    COALESCE(Phone, 'Not Available') AS Phone
FROM Customers;


-- Verify original NULL values after transformation

SELECT
    COUNT(*) AS Total_Customers,
    COUNT(*) - COUNT(Gender) AS Missing_Gender,
    COUNT(*) - COUNT(Email) AS Missing_Email,
    COUNT(*) - COUNT(Phone) AS Missing_Phone
FROM Customers;

--------------------------------------------------------
-- MISSING VALUE ANALYSIS

-- Total Customers: 1500
-- Missing Gender: 497 (33.13%)
-- Missing Email: 88 (5.87%)
-- Missing Phone: 1500 (100%)

-- CLEANING DECISIONS

-- Gender: Display as Unknown
-- Email: Display as Not Available
-- Phone: Display as Not Available

-- ISNULL and COALESCE used for reporting.
-- Original NULL values preserved.
-- No customer records deleted.
-- No artificial values generated.

-------------------------------------------------------------

-- TASK 4: IDENTIFY DUPLICATE RECORDS

-- Check duplicate Customer IDs

SELECT
    Customer_ID,
    COUNT(*) AS Duplicate_Count
FROM Customers
GROUP BY Customer_ID
HAVING COUNT(*) > 1;

-- Check repeated customer names

SELECT
    Customer_Name,
    COUNT(*) AS Duplicate_Count
FROM Customers
GROUP BY Customer_Name
HAVING COUNT(*) > 1
ORDER BY Duplicate_Count DESC;

-- Check duplicate email addresses

SELECT
    Email,
    COUNT(*) AS Duplicate_Count
FROM Customers
WHERE Email IS NOT NULL
GROUP BY Email
HAVING COUNT(*) > 1
ORDER BY Duplicate_Count DESC;

-- Check potential duplicate customer records

SELECT
    Customer_Name,
    Gender,
    Email,
    Phone,
    City,
    State,
    Registration_Date,
    COUNT(*) AS Duplicate_Count
FROM Customers
GROUP BY
    Customer_Name,
    Gender,
    Email,
    Phone,
    City,
    State,
    Registration_Date
HAVING COUNT(*) > 1;


-- Check duplicate categories

SELECT
    Category_Name,
    COUNT(*) AS Duplicate_Count
FROM Categories
GROUP BY Category_Name
HAVING COUNT(*) > 1;


-- Check potential duplicate products

SELECT
    Product_Name,
    Category_ID,
    Brand,
    Price,
    Cost,
    COUNT(*) AS Duplicate_Count
FROM Products
GROUP BY
    Product_Name,
    Category_ID,
    Brand,
    Price,
    Cost
HAVING COUNT(*) > 1;


-- Check potential duplicate stores

SELECT
    Store_Name,
    City,
    State,
    Store_Type,
    Opening_Date,
    COUNT(*) AS Duplicate_Count
FROM Stores
GROUP BY
    Store_Name,
    City,
    State,
    Store_Type,
    Opening_Date
HAVING COUNT(*) > 1;


-- Check potential duplicate orders

SELECT
    Customer_ID,
    Store_ID,
    Order_Date,
    Payment_Method,
    Order_Status,
    COUNT(*) AS Duplicate_Count
FROM Orders
GROUP BY
    Customer_ID,
    Store_ID,
    Order_Date,
    Payment_Method,
    Order_Status
HAVING COUNT(*) > 1;


-- Check potential duplicate order details

SELECT
    Order_ID,
    Product_ID,
    Quantity,
    Unit_Price,
    Unit_Cost,
    Discount,
    COUNT(*) AS Duplicate_Count
FROM Order_Details
GROUP BY
    Order_ID,
    Product_ID,
    Quantity,
    Unit_Price,
    Unit_Cost,
    Discount
HAVING COUNT(*) > 1;


-- Check potential duplicate returns

SELECT
    Detail_ID,
    Return_Date,
    Return_Quantity,
    Return_Reason,
    Refund_Amount,
    COUNT(*) AS Duplicate_Count
FROM Returns
GROUP BY
    Detail_ID,
    Return_Date,
    Return_Quantity,
    Return_Reason,
    Refund_Amount
HAVING COUNT(*) > 1;

---------------------------------------------------------->

-- TASK 5: HANDLE DUPLICATE RECORDS

-- DUPLICATE ANALYSIS RESULTS

-- Customers: No matching duplicate customer records
-- Categories: No duplicates found
-- Products: No duplicates found
-- Stores: No duplicates found
-- Orders: No duplicates found
-- Order_Details: No duplicates found
-- Returns: No duplicates found

-- CLEANING DECISION

-- Repeated customer names are retained.
-- No records require duplicate removal.
-- No DELETE operation is required.
-- All 23370 records are preserved.


--------------------------------------------------------->


-- TASK 6: REMOVE UNWANTED SPACES AND CHARACTERS

-- Check leading and trailing spaces in customer names

SELECT
    Customer_ID,
    Customer_Name,
    DATALENGTH(Customer_Name) AS Original_Length,
    DATALENGTH(TRIM(Customer_Name)) AS Cleaned_Length
FROM Customers
WHERE DATALENGTH(Customer_Name) <>
      DATALENGTH(TRIM(Customer_Name));


-- Check unwanted spaces in customer text columns

SELECT *
FROM Customers
WHERE DATALENGTH(Customer_Name) <> DATALENGTH(TRIM(Customer_Name))
   OR DATALENGTH(Gender) <> DATALENGTH(TRIM(Gender))
   OR DATALENGTH(Email) <> DATALENGTH(TRIM(Email))
   OR DATALENGTH(Phone) <> DATALENGTH(TRIM(Phone))
   OR DATALENGTH(City) <> DATALENGTH(TRIM(City))
   OR DATALENGTH(State) <> DATALENGTH(TRIM(State));


   -- Check double spaces in customer names

SELECT
    Customer_ID,
    Customer_Name
FROM Customers
WHERE Customer_Name LIKE '%  %';

-- Check tabs and line breaks in customer names

SELECT
    Customer_ID,
    Customer_Name
FROM Customers
WHERE Customer_Name LIKE '%' + CHAR(9) + '%'
   OR Customer_Name LIKE '%' + CHAR(10) + '%'
   OR Customer_Name LIKE '%' + CHAR(13) + '%';

   -- Check unwanted spaces in Categories

SELECT *
FROM Categories
WHERE DATALENGTH(Category_Name) <> 
      DATALENGTH(TRIM(Category_Name))
   OR DATALENGTH(Category_Description) <> 
      DATALENGTH(TRIM(Category_Description));


	  -- Check unwanted spaces in Products

SELECT *
FROM Products
WHERE DATALENGTH(Product_Name) <> 
      DATALENGTH(TRIM(Product_Name))
   OR DATALENGTH(Brand) <> 
      DATALENGTH(TRIM(Brand));


	  -- Check unwanted spaces in Stores

SELECT *
FROM Stores
WHERE DATALENGTH(Store_Name) <> 
      DATALENGTH(TRIM(Store_Name))
   OR DATALENGTH(City) <> 
      DATALENGTH(TRIM(City))
   OR DATALENGTH(State) <> 
      DATALENGTH(TRIM(State))
   OR DATALENGTH(Store_Type) <> 
      DATALENGTH(TRIM(Store_Type));


	  -- Check unwanted spaces in Orders

SELECT *
FROM Orders
WHERE DATALENGTH(Payment_Method) <> 
      DATALENGTH(TRIM(Payment_Method))
   OR DATALENGTH(Order_Status) <> 
      DATALENGTH(TRIM(Order_Status));


	  -- Check unwanted spaces in Returns

SELECT *
FROM Returns
WHERE DATALENGTH(Return_Reason) <> 
      DATALENGTH(TRIM(Return_Reason));


	  -- Check hidden characters in Categories

SELECT
    Category_ID,
    Category_Description
FROM Categories
WHERE Category_Description LIKE '%' + CHAR(9) + '%'
   OR Category_Description LIKE '%' + CHAR(10) + '%'
   OR Category_Description LIKE '%' + CHAR(13) + '%';


   -- Identify the exact hidden character

SELECT
    Category_ID,
    Category_Description,
    CHARINDEX(CHAR(9), Category_Description) AS Tab_Position,
    CHARINDEX(CHAR(10), Category_Description) AS LF_Position,
    CHARINDEX(CHAR(13), Category_Description) AS CR_Position
FROM Categories;


-- Preview cleaned category descriptions

SELECT
    Category_ID,
    Category_Description AS Original_Description,
    TRIM(REPLACE(REPLACE(REPLACE(
        Category_Description,
        CHAR(9), ' '),
        CHAR(10), ' '),
        CHAR(13), ' ')) AS Cleaned_Description
FROM Categories;


----------------------------------------------------------------------->


-- Remove unwanted carriage return characters

UPDATE Categories
SET Category_Description =
    REPLACE(Category_Description, CHAR(13), '')
WHERE CHARINDEX(CHAR(13), Category_Description) > 0;


-- Verify category descriptions after cleaning

SELECT
    Category_ID,
    Category_Description,
    CHARINDEX(CHAR(13), Category_Description) AS CR_Position
FROM Categories;


-- Check hidden characters in Customers

SELECT *
FROM Customers
WHERE CONCAT(Customer_Name, Gender, Email,
             Phone, City, State)
      LIKE '%' + CHAR(9) + '%'
   OR CONCAT(Customer_Name, Gender, Email,
             Phone, City, State)
      LIKE '%' + CHAR(10) + '%'
   OR CONCAT(Customer_Name, Gender, Email,
             Phone, City, State)
      LIKE '%' + CHAR(13) + '%';


	  -- Verify all category text columns

SELECT *
FROM Categories
WHERE CONCAT(Category_Name, Category_Description)
      LIKE '%' + CHAR(9) + '%'
   OR CONCAT(Category_Name, Category_Description)
      LIKE '%' + CHAR(10) + '%'
   OR CONCAT(Category_Name, Category_Description)
      LIKE '%' + CHAR(13) + '%';


	  -- Check hidden characters in Products

SELECT *
FROM Products
WHERE CONCAT(Product_Name, Brand)
      LIKE '%' + CHAR(9) + '%'
   OR CONCAT(Product_Name, Brand)
      LIKE '%' + CHAR(10) + '%'
   OR CONCAT(Product_Name, Brand)
      LIKE '%' + CHAR(13) + '%';


	  -- Check hidden characters in Stores

SELECT *
FROM Stores
WHERE CONCAT(Store_Name, City, State, Store_Type)
      LIKE '%' + CHAR(9) + '%'
   OR CONCAT(Store_Name, City, State, Store_Type)
      LIKE '%' + CHAR(10) + '%'
   OR CONCAT(Store_Name, City, State, Store_Type)
      LIKE '%' + CHAR(13) + '%';


	  -- Check hidden characters in Orders

SELECT *
FROM Orders
WHERE CONCAT(Payment_Method, Order_Status)
      LIKE '%' + CHAR(9) + '%'
   OR CONCAT(Payment_Method, Order_Status)
      LIKE '%' + CHAR(10) + '%'
   OR CONCAT(Payment_Method, Order_Status)
      LIKE '%' + CHAR(13) + '%';


	  -- Check hidden characters in Returns

SELECT *
FROM Returns
WHERE Return_Reason LIKE '%' + CHAR(9) + '%'
   OR Return_Reason LIKE '%' + CHAR(10) + '%'
   OR Return_Reason LIKE '%' + CHAR(13) + '%';



   -- TASK 6: FINAL CLEANING RESULTS

-- No unwanted leading or trailing spaces found.
-- Six category descriptions contained CHAR(13).
-- Removed carriage returns using UPDATE and REPLACE.
-- Verified all applicable tables for hidden characters.
-- No tabs, line feeds or carriage returns remain.
-- No records deleted.

-- TASK 6 COMPLETED

-------------------------------------------------------------------

-- TASK 7: STANDARDIZE INCONSISTENT TEXT VALUES

-- Check existing gender values

SELECT
    Gender COLLATE Latin1_General_100_BIN2 AS Gender,
    COUNT(*) AS Total_Customers
FROM Customers
GROUP BY Gender COLLATE Latin1_General_100_BIN2;


-- Check existing city values

SELECT
    City COLLATE Latin1_General_100_BIN2 AS City,
    COUNT(*) AS Total_Customers
FROM Customers
GROUP BY City COLLATE Latin1_General_100_BIN2;


-- Check existing state values

SELECT
    State COLLATE Latin1_General_100_BIN2 AS State,
    COUNT(*) AS Total_Customers
FROM Customers
GROUP BY State COLLATE Latin1_General_100_BIN2;


-- Check email addresses containing uppercase letters

SELECT
    Customer_ID,
    Email
FROM Customers
WHERE Email COLLATE Latin1_General_100_BIN2
      <> LOWER(Email) COLLATE Latin1_General_100_BIN2;


-- Check existing category names

SELECT
    Category_Name COLLATE Latin1_General_100_BIN2 AS Category_Name,
    COUNT(*) AS Total_Categories
FROM Categories
GROUP BY Category_Name COLLATE Latin1_General_100_BIN2;-- Check existing brand values

SELECT
    Brand COLLATE Latin1_General_100_BIN2 AS Brand,
    COUNT(*) AS Total_Products
FROM Products
GROUP BY Brand COLLATE Latin1_General_100_BIN2;


-- Check existing store types

SELECT
    Store_Type COLLATE Latin1_General_100_BIN2 AS Store_Type,
    COUNT(*) AS Total_Stores
FROM Stores
GROUP BY Store_Type COLLATE Latin1_General_100_BIN2;


-- Check store locations

SELECT
    City COLLATE Latin1_General_100_BIN2 AS City,
    State COLLATE Latin1_General_100_BIN2 AS State,
    COUNT(*) AS Total_Stores
FROM Stores
GROUP BY
    City COLLATE Latin1_General_100_BIN2,
    State COLLATE Latin1_General_100_BIN2;


	-- Check existing payment methods

SELECT
    Payment_Method COLLATE Latin1_General_100_BIN2 AS Payment_Method,
    COUNT(*) AS Total_Orders
FROM Orders
GROUP BY Payment_Method COLLATE Latin1_General_100_BIN2;


-- Check existing order status values

SELECT
    Order_Status COLLATE Latin1_General_100_BIN2 AS Order_Status,
    COUNT(*) AS Total_Orders
FROM Orders
GROUP BY Order_Status COLLATE Latin1_General_100_BIN2;


-- Check existing return reasons

SELECT
    Return_Reason COLLATE Latin1_General_100_BIN2 AS Return_Reason,
    COUNT(*) AS Total_Returns
FROM Returns
GROUP BY Return_Reason COLLATE Latin1_General_100_BIN2;


-- TASK 7: FINAL STANDARDIZATION RESULTS

-- Gender values are consistent.
-- Customer cities and states are consistent.
-- Email addresses contain no uppercase letters.
-- Category names are consistent.
-- Product brands are consistent.
-- Store types and locations are consistent.
-- Payment methods are consistent.
-- Order status values are consistent.
-- Return reasons are consistent.

-- No standardization updates required
-- for the columns checked.

-- TASK 7 COMPLETED


---------------------------------------------------------------

-- TASK 8: CHECK INVALID DATES AND NUMERIC VALUES

-- Check future customer registration dates

SELECT *
FROM Customers
WHERE Registration_Date > CAST(GETDATE() AS DATE);


-- Check future store opening dates

SELECT *
FROM Stores
WHERE Opening_Date > CAST(GETDATE() AS DATE);


-- Check future order dates

SELECT *
FROM Orders
WHERE Order_Date > CAST(GETDATE() AS DATE);


-- Check future return dates

SELECT *
FROM Returns
WHERE Return_Date > CAST(GETDATE() AS DATE);


-- Check orders before customer registration

SELECT
    O.Order_ID,
    C.Customer_ID,
    C.Customer_Name,
    C.Registration_Date,
    O.Order_Date
FROM Orders O
INNER JOIN Customers C
ON O.Customer_ID = C.Customer_ID
WHERE O.Order_Date < C.Registration_Date;


-- Check orders before store opening

SELECT
    O.Order_ID,
    S.Store_ID,
    S.Store_Name,
    S.Opening_Date,
    O.Order_Date
FROM Orders O
INNER JOIN Stores S
ON O.Store_ID = S.Store_ID
WHERE O.Order_Date < S.Opening_Date;


-- Check returns before original order dates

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


-- Check invalid product prices and costs

SELECT *
FROM Products
WHERE Price <= 0
   OR Cost < 0;


   -- Check products selling below cost

SELECT
    Product_ID,
    Product_Name,
    Price,
    Cost,
    Price - Cost AS Profit_Per_Unit
FROM Products
WHERE Price < Cost;


-- Check invalid order quantities

SELECT *
FROM Order_Details
WHERE Quantity <= 0;


-- Check invalid unit prices and costs

SELECT *
FROM Order_Details
WHERE Unit_Price <= 0
   OR Unit_Cost < 0;


   -- Check invalid discount percentages

SELECT *
FROM Order_Details
WHERE Discount NOT BETWEEN 0 AND 100;


-- Check invalid return quantities and refunds

SELECT *
FROM Returns
WHERE Return_Quantity <= 0
   OR Refund_Amount < 0;


-- Check return quantity exceeding purchased quantity

SELECT
    R.Return_ID,
    R.Detail_ID,
    OD.Quantity AS Purchased_Quantity,
    R.Return_Quantity
FROM Returns R
INNER JOIN Order_Details OD
ON R.Detail_ID = OD.Detail_ID
WHERE R.Return_Quantity > OD.Quantity;


-- Check cumulative return quantity

SELECT
    OD.Detail_ID,
    OD.Quantity AS Purchased_Quantity,
    SUM(R.Return_Quantity) AS Total_Returned_Quantity
FROM Order_Details OD
INNER JOIN Returns R
ON OD.Detail_ID = R.Detail_ID
GROUP BY
    OD.Detail_ID,
    OD.Quantity
HAVING SUM(R.Return_Quantity) > OD.Quantity;


-- Check excessive refund amounts

SELECT
    R.Return_ID,
    R.Detail_ID,
    R.Return_Quantity,
    OD.Unit_Price,
    OD.Discount,
    ROUND(R.Return_Quantity * OD.Unit_Price *
          (1 - OD.Discount / 100.0), 2)
          AS Expected_Refund,
    R.Refund_Amount
FROM Returns R
INNER JOIN Order_Details OD
ON R.Detail_ID = OD.Detail_ID
WHERE R.Refund_Amount >
      ROUND(R.Return_Quantity * OD.Unit_Price *
            (1 - OD.Discount / 100.0), 2);


			-- Check total refunds exceeding purchase value

SELECT
    OD.Detail_ID,
    OD.Quantity,
    ROUND(OD.Quantity * OD.Unit_Price *
          (1 - OD.Discount / 100.0), 2)
          AS Purchase_Amount,
    SUM(R.Refund_Amount) AS Total_Refund
FROM Order_Details OD
INNER JOIN Returns R
ON OD.Detail_ID = R.Detail_ID
GROUP BY
    OD.Detail_ID,
    OD.Quantity,
    OD.Unit_Price,
    OD.Discount
HAVING SUM(R.Refund_Amount) >
       ROUND(OD.Quantity * OD.Unit_Price *
             (1 - OD.Discount / 100.0), 2);

			 -- TASK 8: VALIDATION SUMMARY

-- Total validation queries executed: 17
-- Invalid dates identified: 0
-- Invalid numeric values identified: 0
-- Excessive return quantities identified: 0
-- Excessive refund amounts identified: 0
-- No data corrections required for these checks.
-- Task 8 completed successfully.


------------------------------------------------------------------------------


-- TASK 9: DATA TRANSFORMATION

-- Calculate gross amount

SELECT
    Detail_ID,
    Order_ID,
    Product_ID,
    Quantity,
    Unit_Price,
    Quantity * Unit_Price AS Gross_Amount
FROM Order_Details;


-- Calculate discount amount

SELECT
    Detail_ID,
    Quantity,
    Unit_Price,
    Discount,
    ROUND(Quantity * Unit_Price *
          Discount / 100.0, 2) AS Discount_Amount
FROM Order_Details;


-- Calculate net sales

SELECT
    Detail_ID,
    Quantity,
    Unit_Price,
    Discount,
    ROUND(Quantity * Unit_Price *
          (1 - Discount / 100.0), 2) AS Net_Sales
FROM Order_Details;


-- Calculate total cost

SELECT
    Detail_ID,
    Quantity,
    Unit_Cost,
    CAST(Quantity * Unit_Cost AS DECIMAL(18,2))
        AS Total_Cost
FROM Order_Details;


-- Calculate profit

SELECT
    Detail_ID,
    Quantity,
    Unit_Price,
    Unit_Cost,
    Discount,
    CAST(
        (Quantity * Unit_Price *
        (1 - Discount / 100.0))
        - (Quantity * Unit_Cost)
        AS DECIMAL(18,2)
    ) AS Profit
FROM Order_Details;


-- Calculate profit margin percentage

SELECT
    Detail_ID,
    Quantity,
    Unit_Price,
    Unit_Cost,
    Discount,
    CAST(
        (
            (Quantity * Unit_Price *
            (1 - Discount / 100.0))
            - (Quantity * Unit_Cost)
        ) * 100.0
        / NULLIF(
            Quantity * Unit_Price *
            (1 - Discount / 100.0), 0
        )
        AS DECIMAL(18,2)
    ) AS Profit_Margin
FROM Order_Details;


-- Extract order year

SELECT
    Order_ID,
    Order_Date,
    YEAR(Order_Date) AS Order_Year
FROM Orders;


-- Extract order month

SELECT
    Order_ID,
    Order_Date,
    MONTH(Order_Date) AS Month_Number,
    DATENAME(MONTH, Order_Date) AS Month_Name
FROM Orders;


-- Extract order quarter

SELECT
    Order_ID,
    Order_Date,
    DATEPART(QUARTER, Order_Date) AS Quarter_Number,
    CONCAT(YEAR(Order_Date), '-Q',
           DATEPART(QUARTER, Order_Date)) AS Order_Quarter
FROM Orders;


-- Calculate number of days taken to return products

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
ON OD.Order_ID = O.Order_ID;

-- TASK 9: DATA TRANSFORMATION SUMMARY

-- Gross Amount calculated successfully.
-- Discount Amount calculated successfully.
-- Net Sales calculated successfully.
-- Total Cost calculated successfully.
-- Profit calculated successfully.
-- Profit Margin calculated successfully.
-- Order Year extracted successfully.
-- Order Month extracted successfully.
-- Order Quarter extracted successfully.
-- Return Days calculated successfully.

-- All 10 transformation queries executed.
-- Original table data remains unchanged
-- by these transformation queries.
-- Task 9 completed successfully.

------------------------------------------------------------------------->

-- TASK 10: FINAL DATA CLEANING VERIFICATION
-- AND DOCUMENTATION

-- Verify final record counts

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


-- Final missing values verification

SELECT
    COUNT(*) AS Total_Customers,
    COUNT(*) - COUNT(Customer_ID) AS Missing_ID,
    COUNT(*) - COUNT(Customer_Name) AS Missing_Name,
    COUNT(*) - COUNT(Gender) AS Missing_Gender,
    COUNT(*) - COUNT(Email) AS Missing_Email,
    COUNT(*) - COUNT(Phone) AS Missing_Phone,
    COUNT(*) - COUNT(City) AS Missing_City,
    COUNT(*) - COUNT(State) AS Missing_State,
    COUNT(*) - COUNT(Registration_Date) AS Missing_Date
FROM Customers;


-- Final unwanted character verification

SELECT
    Category_ID,
    Category_Description,
    CHARINDEX(CHAR(9), Category_Description) AS Tab_Position,
    CHARINDEX(CHAR(10), Category_Description) AS LF_Position,
    CHARINDEX(CHAR(13), Category_Description) AS CR_Position
FROM Categories;


/*
====================================================
DAY 2 - DATA CLEANING AND TRANSFORMATION SUMMARY
====================================================

Database: RETAIL_SALES_ANALYSIS

1. Total tables analyzed: 7
2. Total records: 23370
3. Missing values identified:
   - Gender: 497
   - Email: 88
   - Phone: 1500

4. Missing values preserved in the original table.
5. COALESCE used to handle NULL values for reporting.
6. Duplicate records checked across all seven tables.
7. Repeated customer names retained.
8. Unwanted spaces and special characters checked.
9. Carriage returns removed from 6 category records.
10. Categorical values checked.
11. Date values and chronological consistency checked.
12. Numeric values and discounts validated.
13. Return quantities and refund amounts validated.
14. Business calculations performed:
    - Gross Amount
    - Discount Amount
    - Net Sales
    - Total Cost
    - Profit
    - Profit Margin

15. Date transformations performed:
    - Year
    - Month Number
    - Month Name
    - Quarter
    - Return Days

16. Final record counts verified.
17. Final missing values verified.
18. Final unwanted characters verified.
19. No records deleted during data cleaning.

====================================================
END OF DAY 2
====================================================
*/