---07_Views_Stored_Procedures_and_Indexes---

------------------------------------------------
USE RETAIL_SALES_ANALYSIS;
GO
-----------------------------------------

-- TASK 1: CREATE SALES DETAILS VIEW

CREATE OR ALTER VIEW VW_Sales_Details
AS
SELECT
    O.Order_ID,
    O.Order_Date,
    C.Customer_ID,
    C.Customer_Name,
    C.Gender,
    P.Product_ID,
    P.Product_Name,
    CT.Category_Name,
    S.Store_ID,
    S.Store_Name,
    S.City AS Store_City,
    O.Payment_Method,
    OD.Quantity,
    OD.Unit_Price,
    OD.Unit_Cost,
    OD.Discount,

    CAST(
        OD.Quantity * OD.Unit_Price *
        (1 - OD.Discount / 100.0)
        AS DECIMAL(18,2)
    ) AS Revenue,

    CAST(
        OD.Quantity * OD.Unit_Cost
        AS DECIMAL(18,2)
    ) AS Total_Cost,

    CAST(
        (OD.Quantity * OD.Unit_Price *
        (1 - OD.Discount / 100.0))
        - (OD.Quantity * OD.Unit_Cost)
        AS DECIMAL(18,2)
    ) AS Profit

FROM Orders O

INNER JOIN Customers C
ON O.Customer_ID = C.Customer_ID

INNER JOIN Stores S
ON O.Store_ID = S.Store_ID

INNER JOIN Order_Details OD
ON O.Order_ID = OD.Order_ID

INNER JOIN Products P
ON OD.Product_ID = P.Product_ID

INNER JOIN Categories CT
ON P.Category_ID = CT.Category_ID

WHERE O.Order_Status = 'Completed';
GO


SELECT TOP 10 *
FROM VW_Sales_Details;

-------------------------------------------------

-- TASK 2: CREATE MONTHLY SALES SUMMARY VIEW

GO

CREATE OR ALTER VIEW VW_Monthly_Sales_Summary
AS
SELECT
    YEAR(Order_Date) AS Sales_Year,
    MONTH(Order_Date) AS Sales_Month,

    COUNT(DISTINCT Order_ID) AS Total_Orders,

    SUM(Quantity) AS Total_Quantity_Sold,

    CAST(SUM(Revenue) AS DECIMAL(18,2))
        AS Monthly_Revenue,

    CAST(SUM(Total_Cost) AS DECIMAL(18,2))
        AS Monthly_Cost,

    CAST(SUM(Profit) AS DECIMAL(18,2))
        AS Monthly_Profit

FROM VW_Sales_Details

GROUP BY
    YEAR(Order_Date),
    MONTH(Order_Date);
GO

SELECT *
FROM VW_Monthly_Sales_Summary
ORDER BY Sales_Year, Sales_Month;

------------------------------------------------

-- TASK 3: CREATE CUSTOMER SPENDING VIEW

GO

CREATE OR ALTER VIEW VW_Customer_Spending
AS
SELECT
    Customer_ID,
    Customer_Name,

    COUNT(DISTINCT Order_ID) AS Total_Orders,

    SUM(Quantity) AS Total_Quantity_Purchased,

    CAST(SUM(Revenue) AS DECIMAL(18,2))
        AS Total_Spending,

    CAST(SUM(Profit) AS DECIMAL(18,2))
        AS Total_Profit,

    MIN(Order_Date) AS First_Purchase_Date,

    MAX(Order_Date) AS Last_Purchase_Date

FROM VW_Sales_Details

GROUP BY
    Customer_ID,
    Customer_Name;
GO

SELECT *
FROM VW_Customer_Spending
ORDER BY Total_Spending DESC;

----------------------------------------------

-- TASK 4: MONTHLY SALES STORED PROCEDURE

GO

CREATE OR ALTER PROCEDURE SP_Monthly_Sales_Report
    @Sales_Year INT,
    @Sales_Month INT
AS
BEGIN

    SET NOCOUNT ON;

    SELECT *
    FROM VW_Monthly_Sales_Summary
    WHERE Sales_Year = @Sales_Year
    AND Sales_Month = @Sales_Month;

END;
GO


EXEC SP_Monthly_Sales_Report
    @Sales_Year = 2023,
    @Sales_Month = 1;

	--------------------------------------------------------------

	-- TASK 5: STORE PERFORMANCE STORED PROCEDURE

GO

CREATE OR ALTER PROCEDURE SP_Store_Performance
    @Store_ID INT
AS
BEGIN

    SET NOCOUNT ON;

    SELECT
        Store_ID,
        Store_Name,
        Store_City,
        COUNT(DISTINCT Order_ID) AS Total_Orders,
        SUM(Quantity) AS Total_Quantity_Sold,
        CAST(SUM(Revenue) AS DECIMAL(18,2))
            AS Total_Revenue,
        CAST(SUM(Profit) AS DECIMAL(18,2))
            AS Total_Profit
    FROM VW_Sales_Details
    WHERE Store_ID = @Store_ID
    GROUP BY
        Store_ID,
        Store_Name,
        Store_City;

END;
GO


EXEC SP_Store_Performance @Store_ID = 1;
-----------------------------------------------------------------

-- TASK 6: CUSTOMER PURCHASE HISTORY

GO

CREATE OR ALTER PROCEDURE SP_Customer_Purchase_History
    @Customer_ID INT
AS
BEGIN

    SET NOCOUNT ON;

    SELECT
        Customer_ID,
        Customer_Name,
        Order_ID,
        Order_Date,
        Product_Name,
        Category_Name,
        Store_Name,
        Quantity,
        Payment_Method,
        Revenue,
        Profit
    FROM VW_Sales_Details
    WHERE Customer_ID = @Customer_ID
    ORDER BY Order_Date DESC, Order_ID DESC;

END;
GO


EXEC SP_Customer_Purchase_History
    @Customer_ID = 776;

	-------------------------------------------------------

	-- TASK 7: CREATE INDEXES

CREATE NONCLUSTERED INDEX IX_Orders_Customer_ID
ON Orders(Customer_ID);

CREATE NONCLUSTERED INDEX IX_Orders_Order_Date
ON Orders(Order_Date);

CREATE NONCLUSTERED INDEX IX_Orders_Store_ID
ON Orders(Store_ID);

CREATE NONCLUSTERED INDEX IX_OrderDetails_Order_ID
ON Order_Details(Order_ID);

CREATE NONCLUSTERED INDEX IX_OrderDetails_Product_ID
ON Order_Details(Product_ID);

CREATE NONCLUSTERED INDEX IX_Returns_Detail_ID
ON Returns(Detail_ID);



SELECT
    OBJECT_NAME(Object_ID) AS Table_Name,
    Name AS Index_Name,
    Type_Desc AS Index_Type
FROM SYS.INDEXES
WHERE Name IN
(
    'IX_Orders_Customer_ID',
    'IX_Orders_Order_Date',
    'IX_Orders_Store_ID',
    'IX_OrderDetails_Order_ID',
    'IX_OrderDetails_Product_ID',
    'IX_Returns_Detail_ID'
)
ORDER BY Table_Name, Index_Name;

--------------------------------------------------

-- TASK 8: VERIFY DATABASE OBJECTS

SELECT
    Name AS Object_Name,
    Type_Desc AS Object_Type,
    Create_Date
FROM SYS.OBJECTS
WHERE Type IN ('V', 'P')
AND Is_MS_Shipped = 0
ORDER BY Type_Desc, Name;


-- CHECK QUERY PERFORMANCE

SET STATISTICS IO ON;
SET STATISTICS TIME ON;

SELECT *
FROM VW_Sales_Details
WHERE Customer_ID = 776;

SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;


SELECT *
FROM VW_Sales_Details
WHERE Customer_ID = 776;

