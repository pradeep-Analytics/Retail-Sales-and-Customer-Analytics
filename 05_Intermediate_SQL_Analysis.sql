-- PROJECT: RETAIL SALES AND CUSTOMER ANALYTICS
-- DAY 5: INTERMEDIATE SQL ANALYSIS
-- DATE: 26-11-2026
-------------------------------------------------------------
USE RETAIL_SALES_ANALYSIS;
GO

--------------------------------------------------------------

-- TASK 1: MONTHLY SALES ANALYSIS

-- Query 1: Calculate monthly sales revenue

SELECT
    YEAR(O.Order_Date) AS Sales_Year,
    MONTH(O.Order_Date) AS Sales_Month,
    CAST(
        SUM(OD.Quantity * OD.Unit_Price *
        (1 - OD.Discount / 100.0))
        AS DECIMAL(18,2)
    ) AS Monthly_Revenue
FROM Orders O
INNER JOIN Order_Details OD
ON O.Order_ID = OD.Order_ID
WHERE O.Order_Status = 'Completed'
GROUP BY
    YEAR(O.Order_Date),
    MONTH(O.Order_Date)
ORDER BY
    Sales_Year,
    Sales_Month;

	-- TASK 2: MONTH-OVER-MONTH GROWTH

-- Query 2: Calculate MoM revenue growth

WITH Monthly_Sales AS
(
    SELECT
        YEAR(O.Order_Date) AS Sales_Year,
        MONTH(O.Order_Date) AS Sales_Month,
        SUM(OD.Quantity * OD.Unit_Price *
        (1 - OD.Discount / 100.0))
        AS Monthly_Revenue
    FROM Orders O
    INNER JOIN Order_Details OD
    ON O.Order_ID = OD.Order_ID
    WHERE O.Order_Status = 'Completed'
    GROUP BY
        YEAR(O.Order_Date),
        MONTH(O.Order_Date)
),
Previous_Sales AS
(
    SELECT *,
        LAG(Monthly_Revenue) OVER
        (ORDER BY Sales_Year, Sales_Month)
        AS Previous_Month_Revenue
    FROM Monthly_Sales
)
SELECT
    Sales_Year,
    Sales_Month,
    CAST(Monthly_Revenue AS DECIMAL(18,2))
        AS Monthly_Revenue,
    CAST(Previous_Month_Revenue AS DECIMAL(18,2))
        AS Previous_Month_Revenue,
    CAST(
        (Monthly_Revenue - Previous_Month_Revenue)
        * 100.0 /
        NULLIF(Previous_Month_Revenue, 0)
        AS DECIMAL(10,2)
    ) AS MoM_Growth_Percentage
FROM Previous_Sales
ORDER BY Sales_Year, Sales_Month;


-- TASK 3: QUARTER-OVER-QUARTER GROWTH

-- Query 3: Calculate QoQ revenue growth

WITH Quarterly_Sales AS
(
    SELECT
        YEAR(O.Order_Date) AS Sales_Year,
        DATEPART(QUARTER, O.Order_Date)
            AS Sales_Quarter,
        SUM(OD.Quantity * OD.Unit_Price *
        (1 - OD.Discount / 100.0))
            AS Quarterly_Revenue
    FROM Orders O
    INNER JOIN Order_Details OD
    ON O.Order_ID = OD.Order_ID
    WHERE O.Order_Status = 'Completed'
    GROUP BY
        YEAR(O.Order_Date),
        DATEPART(QUARTER, O.Order_Date)
),
Previous_Sales AS
(
    SELECT *,
        LAG(Quarterly_Revenue) OVER
        (ORDER BY Sales_Year, Sales_Quarter)
            AS Previous_Quarter_Revenue
    FROM Quarterly_Sales
)
SELECT
    Sales_Year,
    Sales_Quarter,
    CAST(Quarterly_Revenue AS DECIMAL(18,2))
        AS Quarterly_Revenue,
    CAST(Previous_Quarter_Revenue AS DECIMAL(18,2))
        AS Previous_Quarter_Revenue,
    CAST(
        (Quarterly_Revenue - Previous_Quarter_Revenue)
        * 100.0 /
        NULLIF(Previous_Quarter_Revenue, 0)
        AS DECIMAL(10,2)
    ) AS QoQ_Growth_Percentage
FROM Previous_Sales
ORDER BY Sales_Year, Sales_Quarter;

-- TASK 4: YEAR-OVER-YEAR GROWTH

-- Query 4: Calculate YoY revenue growth

WITH Yearly_Sales AS
(
    SELECT
        YEAR(O.Order_Date) AS Sales_Year,
        SUM(OD.Quantity * OD.Unit_Price *
        (1 - OD.Discount / 100.0))
            AS Yearly_Revenue
    FROM Orders O
    INNER JOIN Order_Details OD
    ON O.Order_ID = OD.Order_ID
    WHERE O.Order_Status = 'Completed'
    GROUP BY YEAR(O.Order_Date)
),
Previous_Sales AS
(
    SELECT *,
        LAG(Yearly_Revenue) OVER
        (ORDER BY Sales_Year)
            AS Previous_Year_Revenue
    FROM Yearly_Sales
)
SELECT
    Sales_Year,
    CAST(Yearly_Revenue AS DECIMAL(18,2))
        AS Yearly_Revenue,
    CAST(Previous_Year_Revenue AS DECIMAL(18,2))
        AS Previous_Year_Revenue,
    CAST(
        (Yearly_Revenue - Previous_Year_Revenue)
        * 100.0 /
        NULLIF(Previous_Year_Revenue, 0)
        AS DECIMAL(10,2)
    ) AS YoY_Growth_Percentage
FROM Previous_Sales
ORDER BY Sales_Year;


-- TASK 5: REPEAT CUSTOMER ANALYSIS

-- Query 5: Identify repeat customers

SELECT
    C.Customer_ID,
    C.Customer_Name,
    COUNT(O.Order_ID) AS Total_Orders
FROM Customers C
INNER JOIN Orders O
ON C.Customer_ID = O.Customer_ID
WHERE O.Order_Status = 'Completed'
GROUP BY
    C.Customer_ID,
    C.Customer_Name
HAVING COUNT(O.Order_ID) > 1
ORDER BY Total_Orders DESC;


-- TASK 6: ABOVE-AVERAGE SPENDING CUSTOMERS

-- Query 6: Identify customers spending above average

;WITH Customer_Spending AS
(
    SELECT
        C.Customer_ID,
        C.Customer_Name,
        SUM(OD.Quantity * OD.Unit_Price *
            (1 - OD.Discount / 100.0))
            AS Total_Spending
    FROM Customers C
    INNER JOIN Orders O
    ON C.Customer_ID = O.Customer_ID
    INNER JOIN Order_Details OD
    ON O.Order_ID = OD.Order_ID
    WHERE O.Order_Status = 'Completed'
    GROUP BY
        C.Customer_ID,
        C.Customer_Name
)
SELECT
    Customer_ID,
    Customer_Name,
    CAST(Total_Spending AS DECIMAL(18,2))
        AS Total_Spending
FROM Customer_Spending
WHERE Total_Spending >
(
    SELECT AVG(Total_Spending)
    FROM Customer_Spending
)
ORDER BY Total_Spending DESC;

-- TASK 7: CUSTOMER SEGMENTATION

-- Query 7: Segment customers based on spending

;WITH Customer_Spending AS
(
    SELECT
        C.Customer_ID,
        C.Customer_Name,
        SUM(OD.Quantity * OD.Unit_Price *
            (1 - OD.Discount / 100.0))
            AS Total_Spending
    FROM Customers C
    INNER JOIN Orders O
    ON C.Customer_ID = O.Customer_ID
    INNER JOIN Order_Details OD
    ON O.Order_ID = OD.Order_ID
    WHERE O.Order_Status = 'Completed'
    GROUP BY
        C.Customer_ID,
        C.Customer_Name
)
SELECT
    Customer_ID,
    Customer_Name,
    CAST(Total_Spending AS DECIMAL(18,2))
        AS Total_Spending,
    CASE
        WHEN Total_Spending >= 300000
            THEN 'High Value'
        WHEN Total_Spending >= 100000
            THEN 'Medium Value'
        ELSE 'Low Value'
    END AS Customer_Segment
FROM Customer_Spending
ORDER BY Total_Spending DESC;


-- TASK 8: STORE PERFORMANCE ANALYSIS

-- Query 8: Analyze store performance

SELECT
    S.Store_ID,
    S.Store_Name,
    S.City,
    COUNT(DISTINCT O.Order_ID) AS Total_Orders,
    SUM(OD.Quantity) AS Total_Quantity_Sold,
    CAST(
        SUM(OD.Quantity * OD.Unit_Price *
        (1 - OD.Discount / 100.0))
        AS DECIMAL(18,2)
    ) AS Total_Revenue,
    CAST(
        SUM(
            OD.Quantity * OD.Unit_Price *
            (1 - OD.Discount / 100.0)
            - OD.Quantity * OD.Unit_Cost
        )
        AS DECIMAL(18,2)
    ) AS Total_Profit
FROM Stores S
INNER JOIN Orders O
ON S.Store_ID = O.Store_ID
INNER JOIN Order_Details OD
ON O.Order_ID = OD.Order_ID
WHERE O.Order_Status = 'Completed'
GROUP BY
    S.Store_ID,
    S.Store_Name,
    S.City
ORDER BY Total_Revenue DESC;

