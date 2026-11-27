

USE RETAIL_SALES_ANALYSIS;
GO

-- DAY 8: BUSINESS INSIGHTS AND RECOMMENDATIONS

-- TASK 1: OVERALL BUSINESS PERFORMANCE

SELECT
    COUNT(DISTINCT Order_ID) AS Total_Orders,

    COUNT(DISTINCT Customer_ID) AS Total_Customers,

    SUM(Quantity) AS Total_Quantity_Sold,

    CAST(SUM(Revenue)
        AS DECIMAL(18,2)) AS Total_Revenue,

    CAST(SUM(Profit)
        AS DECIMAL(18,2)) AS Total_Profit,

    CAST(
        SUM(Profit) * 100.0 /
        NULLIF(SUM(Revenue), 0)
        AS DECIMAL(10,2)
    ) AS Profit_Margin_Percentage,

    CAST(
        SUM(Revenue) /
        NULLIF(COUNT(DISTINCT Order_ID), 0)
        AS DECIMAL(18,2)
    ) AS Average_Order_Value

FROM VW_Sales_Details;

-- BUSINESS INSIGHTS:
-- Total Revenue: 206833842.50
-- Total Profit: 50476516.60
-- Profit Margin: 24.40%
-- Total Orders: 5532
-- Total Customers: 1466
-- Total Quantity Sold: 41614
-- Average Order Value: 37388.62

-- BUSINESS RECOMMENDATIONS:
-- Improve sales through cross-selling.
-- Focus on high-margin products.
-- Introduce customer loyalty programmes.

-------------------------------------------------------------

-- TASK 2: YEARLY SALES AND REVENUE INSIGHTS

;WITH Yearly_Sales AS
(
    SELECT
        YEAR(Order_Date) AS Sales_Year,
        COUNT(DISTINCT Order_ID) AS Total_Orders,
        SUM(Quantity) AS Total_Quantity_Sold,
        SUM(Revenue) AS Total_Revenue,
        SUM(Profit) AS Total_Profit
    FROM VW_Sales_Details
    GROUP BY YEAR(Order_Date)
),
Previous_Year AS
(
    SELECT *,
        LAG(Total_Revenue) OVER
        (ORDER BY Sales_Year) AS Previous_Year_Revenue
    FROM Yearly_Sales
)
SELECT
    Sales_Year,
    Total_Orders,
    Total_Quantity_Sold,
    CAST(Total_Revenue AS DECIMAL(18,2))
        AS Total_Revenue,
    CAST(Total_Profit AS DECIMAL(18,2))
        AS Total_Profit,
    CAST(Previous_Year_Revenue AS DECIMAL(18,2))
        AS Previous_Year_Revenue,
    CAST(
        (Total_Revenue - Previous_Year_Revenue)
        * 100.0 /
        NULLIF(Previous_Year_Revenue, 0)
        AS DECIMAL(10,2)
    ) AS YoY_Growth_Percentage
FROM Previous_Year
ORDER BY Sales_Year;

-- BUSINESS INSIGHTS:
-- 2023 recorded the highest annual revenue.
-- Revenue declined by 6.32% in 2024.
-- Revenue recovered by 4.40% in 2025.
-- 2025 revenue remained below 2023 revenue.

-- BUSINESS RECOMMENDATIONS:
-- Investigate the reasons for the 2024 decline.
-- Identify products and stores driving recovery.
-- Improve marketing and customer retention.
-- Monitor monthly and yearly revenue growth.

----------------------------------------------------------

-- TASK 3: PRODUCT AND CATEGORY INSIGHTS

SELECT
    Category_Name,

    COUNT(DISTINCT Product_ID) AS Total_Products,

    SUM(Quantity) AS Total_Quantity_Sold,

    CAST(SUM(Revenue) AS DECIMAL(18,2))
        AS Total_Revenue,

    CAST(SUM(Profit) AS DECIMAL(18,2))
        AS Total_Profit,

    CAST(
        SUM(Profit) * 100.0 /
        NULLIF(SUM(Revenue), 0)
        AS DECIMAL(10,2)
    ) AS Profit_Margin_Percentage,

    CAST(
        SUM(Revenue) * 100.0 /
        NULLIF(SUM(SUM(Revenue)) OVER(), 0)
        AS DECIMAL(10,2)
    ) AS Revenue_Contribution_Percentage

FROM VW_Sales_Details

GROUP BY Category_Name

ORDER BY Total_Revenue DESC;

-- BUSINESS INSIGHTS:
-- Electronics contributes 50.63% of total revenue.
-- Furniture contributes 38.85% of total revenue.
-- Both categories contribute 89.48% of revenue.
-- Beauty has the highest profit margin of 26.02%.
-- Furniture has the highest quantity sold: 7120.
-- Groceries has the lowest profit margin: 22.25%.

-- BUSINESS RECOMMENDATIONS:
-- Maintain sufficient Electronics and Furniture stock.
-- Promote high-margin Beauty products.
-- Review pricing and costs in Groceries.
-- Diversify revenue across other product categories.


-----------------------------------------------------------

-- TASK 4: STORE PERFORMANCE INSIGHTS

SELECT
    Store_ID,
    Store_Name,
    Store_City,

    COUNT(DISTINCT Order_ID) AS Total_Orders,

    SUM(Quantity) AS Total_Quantity_Sold,

    CAST(SUM(Revenue) AS DECIMAL(18,2))
        AS Total_Revenue,

    CAST(SUM(Profit) AS DECIMAL(18,2))
        AS Total_Profit,

    CAST(
        SUM(Profit) * 100.0 /
        NULLIF(SUM(Revenue), 0)
        AS DECIMAL(10,2)
    ) AS Profit_Margin_Percentage,

    CAST(
        SUM(Revenue) * 100.0 /
        NULLIF(SUM(SUM(Revenue)) OVER(), 0)
        AS DECIMAL(10,2)
    ) AS Revenue_Contribution_Percentage,

    DENSE_RANK() OVER
    (
        ORDER BY SUM(Revenue) DESC
    ) AS Store_Rank

FROM VW_Sales_Details

GROUP BY
    Store_ID,
    Store_Name,
    Store_City

ORDER BY Store_Rank;


-- BUSINESS INSIGHTS:
-- Mumbai is the highest revenue-generating store.
-- Mumbai has the highest profit margin of 25.31%.
-- Vijayawada has the lowest revenue and orders.
-- Bengaluru has the lowest profit margin of 23.69%.
-- Hyderabad has the second-highest profit margin.

-- BUSINESS RECOMMENDATIONS:
-- Study Mumbai's successful sales strategies.
-- Improve marketing campaigns in Vijayawada.
-- Review operational costs and discounts in Bengaluru.
-- Increase customer acquisition in Hyderabad.
-- Monitor store performance regularly.

----------------------------------------------------------------

-- TASK 5: CUSTOMER PERFORMANCE INSIGHTS

SELECT TOP 10
    Customer_ID,
    Customer_Name,
    Total_Orders,
    Total_Quantity_Purchased,
    Total_Spending,
    Total_Profit,

    CAST(
        Total_Spending /
        NULLIF(Total_Orders, 0)
        AS DECIMAL(18,2)
    ) AS Average_Order_Value,

    CAST(
        Total_Spending * 100.0 /
        NULLIF(SUM(Total_Spending) OVER(), 0)
        AS DECIMAL(10,2)
    ) AS Revenue_Contribution_Percentage,

    DENSE_RANK() OVER
    (
        ORDER BY Total_Spending DESC
    ) AS Customer_Rank

FROM VW_Customer_Spending

ORDER BY Customer_Rank;


-- BUSINESS INSIGHTS:
-- Ravi Kumar is the highest-spending customer.
-- Meera Sharma has a high average order value.
-- High-value customers contribute significantly
-- to individual customer sales performance.

-- BUSINESS RECOMMENDATIONS:
-- Introduce loyalty programs for valuable customers.
-- Provide personalized offers and discounts.
-- Encourage repeat purchases.
-- Focus on customer retention.

---------------------------------------------------------

-- TASK 6: CUSTOMER SEGMENTATION INSIGHTS

WITH Customer_Segmentation AS
(
    SELECT
        Customer_ID,
        Total_Spending,
        Total_Profit,
        CASE
            WHEN Total_Spending >= 300000
                THEN 'High Value'
            WHEN Total_Spending >= 100000
                THEN 'Medium Value'
            ELSE 'Low Value'
        END AS Customer_Segment

    FROM VW_Customer_Spending
)

SELECT
    Customer_Segment,
    COUNT(*) AS Total_Customers,

    CAST(SUM(Total_Spending)
        AS DECIMAL(18,2)) AS Total_Revenue,

    CAST(SUM(Total_Profit)
        AS DECIMAL(18,2)) AS Total_Profit,

    CAST(AVG(Total_Spending)
        AS DECIMAL(18,2)) AS Average_Spending,

    CAST(
        SUM(Total_Spending) * 100.0 /
        NULLIF(SUM(SUM(Total_Spending)) OVER(), 0)
        AS DECIMAL(10,2)
    ) AS Revenue_Contribution_Percentage

FROM Customer_Segmentation

GROUP BY Customer_Segment

ORDER BY Total_Revenue DESC;

-- BUSINESS INSIGHTS:
-- Medium-value customers contribute 65.23% of revenue.
-- High-value customers contribute 21.41% of revenue.
-- Low-value customers contribute 13.36% of revenue.
-- High-value customers have the highest average spending.

-- BUSINESS RECOMMENDATIONS:
-- Retain high-value customers through loyalty programs.
-- Encourage medium-value customers to spend more.
-- Target low-value customers with personalized offers.
-- Improve customer engagement and retention.

---------------------------------------------------------------------

-- TASK 7: PAYMENT METHOD INSIGHTS

SELECT
    Payment_Method,

    COUNT(DISTINCT Order_ID) AS Total_Orders,

    SUM(Quantity) AS Total_Quantity_Sold,

    CAST(SUM(Revenue)
        AS DECIMAL(18,2)) AS Total_Revenue,

    CAST(SUM(Profit)
        AS DECIMAL(18,2)) AS Total_Profit,

    CAST(
        SUM(Revenue) /
        NULLIF(COUNT(DISTINCT Order_ID), 0)
        AS DECIMAL(18,2)
    ) AS Average_Order_Value,

    CAST(
        COUNT(DISTINCT Order_ID) * 100.0 /
        NULLIF(SUM(COUNT(DISTINCT Order_ID)) OVER(), 0)
        AS DECIMAL(10,2)
    ) AS Payment_Usage_Percentage,

    CAST(
        SUM(Revenue) * 100.0 /
        NULLIF(SUM(SUM(Revenue)) OVER(), 0)
        AS DECIMAL(10,2)
    ) AS Revenue_Contribution_Percentage

FROM VW_Sales_Details

GROUP BY Payment_Method

ORDER BY Total_Orders DESC;

-- BUSINESS INSIGHTS:
-- Debit Card is the most frequently used payment method.
-- UPI generates the highest revenue and profit.
-- UPI has the highest average order value.
-- All payment methods have nearly equal usage.

-- BUSINESS RECOMMENDATIONS:
-- Maintain multiple payment options.
-- Promote convenient digital payment methods.
-- Evaluate payment processing costs.
-- Improve the customer payment experience.

-----------------------------------------------------------------

-- TASK 8: PRODUCT RETURN INSIGHTS

WITH Return_Summary AS
(
    SELECT
        Detail_ID,
        SUM(Return_Quantity) AS Returned_Quantity,
        SUM(Refund_Amount) AS Total_Refund

    FROM Returns
    GROUP BY Detail_ID
)

SELECT
    C.Category_Name,

    SUM(OD.Quantity) AS Total_Quantity_Sold,

    SUM(ISNULL(R.Returned_Quantity, 0))
        AS Total_Returned_Quantity,

    CAST(
        SUM(ISNULL(R.Returned_Quantity, 0)) * 100.0 /
        NULLIF(SUM(OD.Quantity), 0)
        AS DECIMAL(10,2)
    ) AS Return_Rate_Percentage,

    CAST(
        SUM(ISNULL(R.Total_Refund, 0))
        AS DECIMAL(18,2)
    ) AS Total_Refund_Amount

FROM Order_Details OD

INNER JOIN Orders O
ON OD.Order_ID = O.Order_ID

INNER JOIN Products P
ON OD.Product_ID = P.Product_ID

INNER JOIN Categories C
ON P.Category_ID = C.Category_ID

LEFT JOIN Return_Summary R
ON OD.Detail_ID = R.Detail_ID

WHERE O.Order_Status = 'Completed'

GROUP BY C.Category_Name

ORDER BY Return_Rate_Percentage DESC;

-- BUSINESS INSIGHTS:
-- Beauty has the highest return rate of 4.34%.
-- Sports has the lowest return rate of 3.39%.
-- Electronics generates the highest refund amount.
-- Furniture has the second-highest refund amount.

-- BUSINESS RECOMMENDATIONS:
-- Investigate the return reasons for Beauty products.
-- Improve product quality and quality checks.
-- Review high-value Electronics product returns.
-- Improve product descriptions and packaging.
-- Monitor category-wise return rates regularly.

-----------------------------------------------------

-- TASK 9: OVERALL BUSINESS PERFORMANCE SUMMARY

WITH Sales_Summary AS
(
    SELECT
        COUNT(DISTINCT Order_ID) AS Total_Orders,
        COUNT(DISTINCT Customer_ID) AS Total_Customers,
        SUM(Quantity) AS Total_Quantity_Sold,
        SUM(Revenue) AS Total_Revenue,
        SUM(Profit) AS Total_Profit
    FROM VW_Sales_Details
),

Customer_Summary AS
(
    SELECT
        SUM(CASE
            WHEN Total_Orders > 1 THEN 1
            ELSE 0
        END) AS Repeat_Customers
    FROM VW_Customer_Spending
),

Return_Summary AS
(
    SELECT
        SUM(R.Return_Quantity) AS Total_Returned_Quantity,
        SUM(R.Refund_Amount) AS Total_Refund_Amount

    FROM Returns R

    INNER JOIN Order_Details OD
    ON R.Detail_ID = OD.Detail_ID

    INNER JOIN Orders O
    ON OD.Order_ID = O.Order_ID

    WHERE O.Order_Status = 'Completed'
)

SELECT
    S.Total_Orders,
    S.Total_Customers,
    S.Total_Quantity_Sold,

    CAST(S.Total_Revenue AS DECIMAL(18,2))
        AS Total_Revenue,

    CAST(S.Total_Profit AS DECIMAL(18,2))
        AS Total_Profit,

    CAST(
        S.Total_Profit * 100.0 /
        NULLIF(S.Total_Revenue, 0)
        AS DECIMAL(10,2)
    ) AS Profit_Margin_Percentage,

    CAST(
        S.Total_Revenue /
        NULLIF(S.Total_Orders, 0)
        AS DECIMAL(18,2)
    ) AS Average_Order_Value,

    C.Repeat_Customers,

    CAST(
        C.Repeat_Customers * 100.0 /
        NULLIF(S.Total_Customers, 0)
        AS DECIMAL(10,2)
    ) AS Repeat_Customer_Rate,

    R.Total_Returned_Quantity,

    CAST(
        R.Total_Returned_Quantity * 100.0 /
        NULLIF(S.Total_Quantity_Sold, 0)
        AS DECIMAL(10,2)
    ) AS Return_Rate_Percentage,

    CAST(R.Total_Refund_Amount AS DECIMAL(18,2))
        AS Total_Refund_Amount

FROM Sales_Summary S
CROSS JOIN Customer_Summary C
CROSS JOIN Return_Summary R;

-- FINAL BUSINESS INSIGHTS:

-- Total revenue generated is approximately 20.68 crore.
-- Total profit generated is approximately 5.05 crore.
-- Overall profit margin is 24.40%.
-- The business completed 5532 orders.
-- Repeat customer rate is 90.04%.
-- Electronics is the highest revenue-generating category.
-- Mumbai is the highest revenue-generating store.
-- Medium-value customers contribute 65.23% of revenue.
-- UPI generates the highest payment-wise revenue.
-- Beauty has the highest product return rate.

-- FINAL BUSINESS RECOMMENDATIONS:

-- Focus on Electronics and Furniture sales.
-- Strengthen customer loyalty programs.
-- Improve underperforming store performance.
-- Reduce product returns and refund expenses.
-- Encourage medium-value customers to spend more.
-- Monitor business KPIs regularly.
-- Develop interactive Power BI dashboards.
-------------------------------------------------------------------------------

