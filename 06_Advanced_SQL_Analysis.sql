-- PROJECT: RETAIL SALES AND CUSTOMER ANALYTICS
-- DAY 6: ADVANCED SQL ANALYSIS

USE RETAIL_SALES_ANALYSIS;
GO

-------------------------------------------------------

-- TASK 1: PRODUCT RANKING

-- Query 1: Rank products within each category

;WITH Product_Revenue AS
(
    SELECT
        C.Category_Name,
        P.Product_ID,
        P.Product_Name,
        SUM(OD.Quantity * OD.Unit_Price *
            (1 - OD.Discount / 100.0))
            AS Total_Revenue
    FROM Categories C
    INNER JOIN Products P
    ON C.Category_ID = P.Category_ID
    INNER JOIN Order_Details OD
    ON P.Product_ID = OD.Product_ID
    INNER JOIN Orders O
    ON OD.Order_ID = O.Order_ID
    WHERE O.Order_Status = 'Completed'
    GROUP BY
        C.Category_Name,
        P.Product_ID,
        P.Product_Name
)
SELECT
    Category_Name,
    Product_ID,
    Product_Name,
    CAST(Total_Revenue AS DECIMAL(18,2))
        AS Total_Revenue,
    DENSE_RANK() OVER
    (
        PARTITION BY Category_Name
        ORDER BY Total_Revenue DESC
    ) AS Product_Rank
FROM Product_Revenue
ORDER BY Category_Name, Product_Rank;

-- TASK 2: RUNNING TOTAL REVENUE

-- Query 2: Calculate cumulative monthly revenue

;WITH Monthly_Sales AS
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
)
SELECT
    Sales_Year,
    Sales_Month,
    CAST(Monthly_Revenue AS DECIMAL(18,2))
        AS Monthly_Revenue,
    CAST(
        SUM(Monthly_Revenue) OVER
        (
            ORDER BY Sales_Year, Sales_Month
            ROWS BETWEEN UNBOUNDED PRECEDING
            AND CURRENT ROW
        )
        AS DECIMAL(18,2)
    ) AS Running_Total_Revenue
FROM Monthly_Sales
ORDER BY Sales_Year, Sales_Month;

-- TASK 3: INACTIVE CUSTOMERS

-- Query 3: Identify inactive customers

SELECT
    C.Customer_ID,
    C.Customer_Name,
    MAX(O.Order_Date) AS Last_Purchase_Date,
    DATEDIFF(
        DAY,
        MAX(O.Order_Date),
        (SELECT MAX(Order_Date) FROM Orders
         WHERE Order_Status = 'Completed')
    ) AS Days_Since_Last_Purchase
FROM Customers C
INNER JOIN Orders O
ON C.Customer_ID = O.Customer_ID
WHERE O.Order_Status = 'Completed'
GROUP BY
    C.Customer_ID,
    C.Customer_Name
HAVING MAX(O.Order_Date) <
(
    SELECT DATEADD(MONTH, -6, MAX(Order_Date))
    FROM Orders
    WHERE Order_Status = 'Completed'
)
ORDER BY Days_Since_Last_Purchase DESC;

-- TASK 4: REVENUE BY CUSTOMER SEGMENT

-- Query 4: Analyze customer segment performance

;WITH Customer_Spending AS
(
    SELECT
        C.Customer_ID,
        SUM(OD.Quantity * OD.Unit_Price *
            (1 - OD.Discount / 100.0))
            AS Total_Spending
    FROM Customers C
    INNER JOIN Orders O
    ON C.Customer_ID = O.Customer_ID
    INNER JOIN Order_Details OD
    ON O.Order_ID = OD.Order_ID
    WHERE O.Order_Status = 'Completed'
    GROUP BY C.Customer_ID
),
Customer_Segments AS
(
    SELECT
        Customer_ID,
        Total_Spending,
        CASE
            WHEN Total_Spending >= 300000
                THEN 'High Value'
            WHEN Total_Spending >= 100000
                THEN 'Medium Value'
            ELSE 'Low Value'
        END AS Customer_Segment
    FROM Customer_Spending
)
SELECT
    Customer_Segment,
    COUNT(*) AS Total_Customers,
    CAST(SUM(Total_Spending)
        AS DECIMAL(18,2)) AS Total_Revenue,
    CAST(AVG(Total_Spending)
        AS DECIMAL(18,2)) AS Average_Spending
FROM Customer_Segments
GROUP BY Customer_Segment
ORDER BY Total_Revenue DESC;

-- TASK 5: PRODUCT RETURN RATES

-- Query 5: Calculate product-wise return rate

;WITH Product_Sales AS
(
    SELECT
        P.Product_ID,
        P.Product_Name,
        SUM(OD.Quantity) AS Total_Quantity_Sold
    FROM Products P
    INNER JOIN Order_Details OD
    ON P.Product_ID = OD.Product_ID
    INNER JOIN Orders O
    ON OD.Order_ID = O.Order_ID
    WHERE O.Order_Status = 'Completed'
    GROUP BY
        P.Product_ID,
        P.Product_Name
),
Product_Returns AS
(
    SELECT
        OD.Product_ID,
        SUM(R.Return_Quantity)
            AS Total_Returned_Quantity
    FROM Returns R
    INNER JOIN Order_Details OD
    ON R.Detail_ID = OD.Detail_ID
    INNER JOIN Orders O
    ON OD.Order_ID = O.Order_ID
    WHERE O.Order_Status = 'Completed'
    GROUP BY OD.Product_ID
)
SELECT
    PS.Product_ID,
    PS.Product_Name,
    PS.Total_Quantity_Sold,
    ISNULL(PR.Total_Returned_Quantity, 0)
        AS Total_Returned_Quantity,
    CAST(
        ISNULL(PR.Total_Returned_Quantity, 0)
        * 100.0 /
        NULLIF(PS.Total_Quantity_Sold, 0)
        AS DECIMAL(10,2)
    ) AS Return_Rate_Percentage
FROM Product_Sales PS
LEFT JOIN Product_Returns PR
ON PS.Product_ID = PR.Product_ID
ORDER BY Return_Rate_Percentage DESC;


-- TASK 6: REPEAT CUSTOMER RATE

-- Query 6: Calculate repeat customer percentage

;WITH Customer_Orders AS
(
    SELECT
        Customer_ID,
        COUNT(Order_ID) AS Total_Orders
    FROM Orders
    WHERE Order_Status = 'Completed'
    GROUP BY Customer_ID
)
SELECT
    COUNT(*) AS Total_Customers,

    SUM(CASE
        WHEN Total_Orders = 1 THEN 1
        ELSE 0
    END) AS One_Time_Customers,

    SUM(CASE
        WHEN Total_Orders > 1 THEN 1
        ELSE 0
    END) AS Repeat_Customers,

    CAST(
        SUM(CASE
            WHEN Total_Orders > 1 THEN 1
            ELSE 0
        END) * 100.0 /
        NULLIF(COUNT(*), 0)
        AS DECIMAL(10,2)
    ) AS Repeat_Customer_Rate
FROM Customer_Orders;


-- TASK 7: MONTHLY REVENUE CONTRIBUTION

-- Query 7: Calculate monthly revenue contribution

-- TASK 7: MONTHLY REVENUE CONTRIBUTION

-- Query 7: Calculate monthly revenue contribution

-- TASK 7: MONTHLY REVENUE CONTRIBUTION

-- Query 7: Calculate monthly revenue contribution

;WITH Monthly_Sales AS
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
)
SELECT
    Sales_Year,
    Sales_Month,
    CAST(Monthly_Revenue AS DECIMAL(18,2))
        AS Monthly_Revenue,
    CAST(
        SUM(Monthly_Revenue) OVER()
        AS DECIMAL(18,2)
    ) AS Total_Revenue,
    CAST(
        Monthly_Revenue * 100.0 /
        NULLIF(SUM(Monthly_Revenue) OVER(), 0)
        AS DECIMAL(10,2)
    ) AS Revenue_Contribution_Percentage
FROM Monthly_Sales
ORDER BY Sales_Year, Sales_Month;


-- TASK 8: TOP 3 PRODUCTS IN EACH CATEGORY

;WITH Product_Sales AS
(
    SELECT
        C.Category_Name,
        P.Product_ID,
        P.Product_Name,
        SUM(OD.Quantity * OD.Unit_Price *
        (1 - OD.Discount / 100.0))
        AS Total_Revenue
    FROM Categories C
    INNER JOIN Products P
    ON C.Category_ID = P.Category_ID
    INNER JOIN Order_Details OD
    ON P.Product_ID = OD.Product_ID
    INNER JOIN Orders O
    ON OD.Order_ID = O.Order_ID
    WHERE O.Order_Status = 'Completed'
    GROUP BY
        C.Category_Name,
        P.Product_ID,
        P.Product_Name
),
Ranked_Products AS
(
    SELECT *,
        DENSE_RANK() OVER
        (
            PARTITION BY Category_Name
            ORDER BY Total_Revenue DESC
        ) AS Product_Rank
    FROM Product_Sales
)
SELECT
    Category_Name,
    Product_ID,
    Product_Name,
    CAST(Total_Revenue AS DECIMAL(18,2))
        AS Total_Revenue,
    Product_Rank
FROM Ranked_Products
WHERE Product_Rank <= 3
ORDER BY Category_Name, Product_Rank;


