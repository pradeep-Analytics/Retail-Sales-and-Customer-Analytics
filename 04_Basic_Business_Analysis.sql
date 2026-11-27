-- PROJECT: RETAIL SALES AND CUSTOMER ANALYTICS
-- DAY 4: BASIC BUSINESS ANALYSIS
-- DATABASE: RETAIL_SALES_ANALYSIS
-- DATE: 26-11-2026
--------------------------------------------------->
USE RETAIL_SALES_ANALYSIS;
GO

---------------------------------------------

-- TASK 1: TOTAL REVENUE ANALYSIS

-- Query 1: Calculate total sales revenue

SELECT
    ROUND(SUM(OD.Quantity * OD.Unit_Price *
    (1 - OD.Discount / 100.0)), 2)
    AS Total_Revenue
FROM Order_Details OD
INNER JOIN Orders O
ON OD.Order_ID = O.Order_ID
WHERE O.Order_Status = 'Completed';

-- Query 2: Calculate total refund amount

SELECT
    CAST(SUM(R.Refund_Amount) AS DECIMAL(18,2))
    AS Total_Refund_Amount
FROM Returns R
INNER JOIN Order_Details OD
ON R.Detail_ID = OD.Detail_ID
INNER JOIN Orders O
ON OD.Order_ID = O.Order_ID
WHERE O.Order_Status = 'Completed';


-- Query 3: Calculate net revenue

SELECT
    CAST(
        SUM(OD.Quantity * OD.Unit_Price *
        (1 - OD.Discount / 100.0))
        -
        (SELECT ISNULL(SUM(R.Refund_Amount), 0)
         FROM Returns R
         INNER JOIN Order_Details OD2
         ON R.Detail_ID = OD2.Detail_ID
         INNER JOIN Orders O2
         ON OD2.Order_ID = O2.Order_ID
         WHERE O2.Order_Status = 'Completed')
    AS DECIMAL(18,2)) AS Net_Revenue
FROM Order_Details OD
INNER JOIN Orders O
ON OD.Order_ID = O.Order_ID
WHERE O.Order_Status = 'Completed';


-- TASK 2: TOTAL ORDERS AND CUSTOMERS ANALYSIS

-- Query 4: Calculate total orders

SELECT
    COUNT(Order_ID) AS Total_Orders
FROM Orders;


-- Query 5: Calculate orders by status

SELECT
    Order_Status,
    COUNT(Order_ID) AS Total_Orders
FROM Orders
GROUP BY Order_Status
ORDER BY Total_Orders DESC;


-- Query 6: Calculate total customers

SELECT
    COUNT(Customer_ID) AS Total_Customers
FROM Customers;

-- Query 7: Calculate total purchasing customers

SELECT
    COUNT(DISTINCT Customer_ID) AS Purchasing_Customers
FROM Orders
WHERE Order_Status = 'Completed';

-- Query 8: Calculate customer conversion rate

SELECT
    CAST(
        COUNT(DISTINCT O.Customer_ID) * 100.0 /
        (SELECT COUNT(*) FROM Customers)
        AS DECIMAL(10,2)
    ) AS Customer_Conversion_Rate
FROM Orders O
WHERE O.Order_Status = 'Completed';


-- Query 9: Calculate total profit before returns

SELECT
    CAST(
        SUM(
            OD.Quantity * OD.Unit_Price *
            (1 - OD.Discount / 100.0)
            - (OD.Quantity * OD.Unit_Cost)
        ) AS DECIMAL(18,2)
    ) AS Total_Profit_Before_Returns
FROM Order_Details OD
INNER JOIN Orders O
ON OD.Order_ID = O.Order_ID
WHERE O.Order_Status = 'Completed';


-- Query 10: Calculate cost of returned products

SELECT
    CAST(
        SUM(R.Return_Quantity * OD.Unit_Cost)
        AS DECIMAL(18,2)
    ) AS Total_Returned_Product_Cost
FROM Returns R
INNER JOIN Order_Details OD
ON R.Detail_ID = OD.Detail_ID
INNER JOIN Orders O
ON OD.Order_ID = O.Order_ID
WHERE O.Order_Status = 'Completed';


-- Query 11: Calculate gross profit after returns

SELECT
    CAST(
        SUM(
            OD.Quantity * OD.Unit_Price *
            (1 - OD.Discount / 100.0)
            - OD.Quantity * OD.Unit_Cost
        )
        -
        (SELECT ISNULL(SUM(
            R.Refund_Amount -
            R.Return_Quantity * OD2.Unit_Cost
        ), 0)
        FROM Returns R
        INNER JOIN Order_Details OD2
        ON R.Detail_ID = OD2.Detail_ID
        INNER JOIN Orders O2
        ON OD2.Order_ID = O2.Order_ID
        WHERE O2.Order_Status = 'Completed')
        AS DECIMAL(18,2)
    ) AS Gross_Profit_After_Returns
FROM Order_Details OD
INNER JOIN Orders O
ON OD.Order_ID = O.Order_ID
WHERE O.Order_Status = 'Completed';


-- Query 12: Calculate gross profit margin

SELECT
    CAST(
        (
            SUM(
                OD.Quantity * OD.Unit_Price *
                (1 - OD.Discount / 100.0)
                - OD.Quantity * OD.Unit_Cost
            )
            -
            (SELECT ISNULL(SUM(
                R.Refund_Amount -
                R.Return_Quantity * OD2.Unit_Cost
            ), 0)
            FROM Returns R
            INNER JOIN Order_Details OD2
            ON R.Detail_ID = OD2.Detail_ID
            INNER JOIN Orders O2
            ON OD2.Order_ID = O2.Order_ID
            WHERE O2.Order_Status = 'Completed')
        ) * 100.0
        /
        NULLIF(
            SUM(
                OD.Quantity * OD.Unit_Price *
                (1 - OD.Discount / 100.0)
            )
            -
            (SELECT ISNULL(SUM(R.Refund_Amount), 0)
            FROM Returns R
            INNER JOIN Order_Details OD3
            ON R.Detail_ID = OD3.Detail_ID
            INNER JOIN Orders O3
            ON OD3.Order_ID = O3.Order_ID
            WHERE O3.Order_Status = 'Completed'), 0
        )
        AS DECIMAL(10,2)
    ) AS Gross_Profit_Margin
FROM Order_Details OD
INNER JOIN Orders O
ON OD.Order_ID = O.Order_ID
WHERE O.Order_Status = 'Completed';


-- Query 13: Calculate average order value

SELECT
    CAST(
        SUM(
            OD.Quantity * OD.Unit_Price *
            (1 - OD.Discount / 100.0)
        )
        /
        NULLIF(COUNT(DISTINCT O.Order_ID), 0)
        AS DECIMAL(18,2)
    ) AS Average_Order_Value
FROM Order_Details OD
INNER JOIN Orders O
ON OD.Order_ID = O.Order_ID
WHERE O.Order_Status = 'Completed';


-- Query 14: Calculate net average order value

SELECT
    CAST(
        (
            SUM(OD.Quantity * OD.Unit_Price *
                (1 - OD.Discount / 100.0))
            -
            (SELECT ISNULL(SUM(R.Refund_Amount), 0)
             FROM Returns R
             INNER JOIN Order_Details OD2
             ON R.Detail_ID = OD2.Detail_ID
             INNER JOIN Orders O2
             ON OD2.Order_ID = O2.Order_ID
             WHERE O2.Order_Status = 'Completed')
        )
        / NULLIF(COUNT(DISTINCT O.Order_ID), 0)
        AS DECIMAL(18,2)
    ) AS Net_Average_Order_Value
FROM Order_Details OD
INNER JOIN Orders O
ON OD.Order_ID = O.Order_ID
WHERE O.Order_Status = 'Completed';

-- Query 15: Top 10 best-selling products

SELECT TOP 10
    P.Product_ID,
    P.Product_Name,
    SUM(OD.Quantity) AS Total_Quantity_Sold
FROM Products P
INNER JOIN Order_Details OD
ON P.Product_ID = OD.Product_ID
INNER JOIN Orders O
ON OD.Order_ID = O.Order_ID
WHERE O.Order_Status = 'Completed'
GROUP BY P.Product_ID, P.Product_Name
ORDER BY Total_Quantity_Sold DESC,
         P.Product_ID;

		 -- Query 16: Top 10 products by revenue

SELECT TOP 10
    P.Product_ID,
    P.Product_Name,
    CAST(
        SUM(OD.Quantity * OD.Unit_Price *
        (1 - OD.Discount / 100.0))
        AS DECIMAL(18,2)
    ) AS Total_Revenue
FROM Products P
INNER JOIN Order_Details OD
ON P.Product_ID = OD.Product_ID
INNER JOIN Orders O
ON OD.Order_ID = O.Order_ID
WHERE O.Order_Status = 'Completed'
GROUP BY P.Product_ID, P.Product_Name
ORDER BY Total_Revenue DESC, P.Product_ID;


-- Query 17: Calculate revenue by product category

SELECT
    C.Category_ID,
    C.Category_Name,
    CAST(
        SUM(OD.Quantity * OD.Unit_Price *
        (1 - OD.Discount / 100.0))
        AS DECIMAL(18,2)
    ) AS Total_Revenue
FROM Categories C
INNER JOIN Products P
ON C.Category_ID = P.Category_ID
INNER JOIN Order_Details OD
ON P.Product_ID = OD.Product_ID
INNER JOIN Orders O
ON OD.Order_ID = O.Order_ID
WHERE O.Order_Status = 'Completed'
GROUP BY C.Category_ID, C.Category_Name
ORDER BY Total_Revenue DESC;

-- Query 18: Calculate revenue by city

SELECT
    S.City,
    CAST(
        SUM(OD.Quantity * OD.Unit_Price *
        (1 - OD.Discount / 100.0))
        AS DECIMAL(18,2)
    ) AS Total_Revenue
FROM Stores S
INNER JOIN Orders O
ON S.Store_ID = O.Store_ID
INNER JOIN Order_Details OD
ON O.Order_ID = OD.Order_ID
WHERE O.Order_Status = 'Completed'
GROUP BY S.City
ORDER BY Total_Revenue DESC;

-- Query 19: Most used payment method

SELECT
    Payment_Method,
    COUNT(Order_ID) AS Total_Orders
FROM Orders
WHERE Order_Status = 'Completed'
GROUP BY Payment_Method
ORDER BY Total_Orders DESC;


-- Query 20: Calculate revenue by payment method

SELECT
    O.Payment_Method,
    CAST(
        SUM(OD.Quantity * OD.Unit_Price *
        (1 - OD.Discount / 100.0))
        AS DECIMAL(18,2)
    ) AS Total_Revenue
FROM Orders O
INNER JOIN Order_Details OD
ON O.Order_ID = OD.Order_ID
WHERE O.Order_Status = 'Completed'
GROUP BY O.Payment_Method
ORDER BY Total_Revenue DESC;

