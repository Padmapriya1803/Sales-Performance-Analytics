
-- =====================================================
-- SALES PERFORMANCE & BUSINESS INTELLIGENCE PROJECT
-- SQL ANALYSIS
-- Database: sales_performance
-- Table: orders
-- =====================================================

USE sales_performance;

-- 1. DATABASE VERIFICATION
SELECT VERSION() AS MySQL_Version;

SHOW TABLES;

DESCRIBE orders;

SELECT COUNT(*) AS Total_Records
FROM orders;


-- 2. DATA QUALITY CHECKS

SELECT
    COUNT(*) AS Total_Rows,
    COUNT(DISTINCT `Row ID`) AS Unique_Row_IDs,
    COUNT(DISTINCT `Order ID`) AS Total_Orders,
    COUNT(DISTINCT `Customer ID`) AS Total_Customers,
    COUNT(DISTINCT `Product ID`) AS Total_Products
FROM orders;

SELECT
    SUM(CASE WHEN Sales IS NULL THEN 1 ELSE 0 END) AS Missing_Sales,
    SUM(CASE WHEN Profit IS NULL THEN 1 ELSE 0 END) AS Missing_Profit,
    SUM(CASE WHEN `Order Date` IS NULL THEN 1 ELSE 0 END) AS Missing_Order_Date
FROM orders;


-- 3. CREATE ANALYSIS VIEW
-- Convert text dates into proper DATE values.

CREATE OR REPLACE VIEW sales_analysis AS
SELECT
    `Row ID`,
    `Order ID`,
    STR_TO_DATE(`Order Date`, '%m/%d/%Y') AS Order_Date,
    STR_TO_DATE(`Ship Date`, '%m/%d/%Y') AS Ship_Date,
    `Ship Mode`,
    `Customer ID`,
    `Customer Name`,
    Segment,
    `Country/Region`,
    City,
    `State/Province`,
    `Postal Code`,
    Region,
    `Product ID`,
    Category,
    `Sub-Category`,
    `Product Name`,
    Sales,
    Quantity,
    Discount,
    Profit
FROM orders;


-- 4. OVERALL BUSINESS KPIs

SELECT
    ROUND(SUM(Sales), 2) AS Total_Sales,
    ROUND(SUM(Profit), 2) AS Total_Profit,
    SUM(Quantity) AS Total_Quantity,
    COUNT(DISTINCT `Order ID`) AS Total_Orders,
    COUNT(DISTINCT `Customer ID`) AS Total_Customers,
    ROUND(SUM(Profit) / NULLIF(SUM(Sales), 0) * 100, 2)
        AS Profit_Margin_Percentage
FROM sales_analysis;


-- 5. YEARLY SALES PERFORMANCE

SELECT
    YEAR(Order_Date) AS Sales_Year,
    ROUND(SUM(Sales), 2) AS Total_Sales,
    ROUND(SUM(Profit), 2) AS Total_Profit,
    COUNT(DISTINCT `Order ID`) AS Total_Orders
FROM sales_analysis
GROUP BY YEAR(Order_Date)
ORDER BY Sales_Year;


-- 6. MONTHLY SALES PERFORMANCE

SELECT
    DATE_FORMAT(Order_Date, '%Y-%m') AS Sales_Month,
    ROUND(SUM(Sales), 2) AS Monthly_Sales,
    ROUND(SUM(Profit), 2) AS Monthly_Profit,
    COUNT(DISTINCT `Order ID`) AS Total_Orders
FROM sales_analysis
GROUP BY DATE_FORMAT(Order_Date, '%Y-%m')
ORDER BY Sales_Month;


-- 7. CATEGORY PERFORMANCE

SELECT
    Category,
    ROUND(SUM(Sales), 2) AS Total_Sales,
    ROUND(SUM(Profit), 2) AS Total_Profit,
    SUM(Quantity) AS Total_Quantity,
    ROUND(SUM(Profit) / NULLIF(SUM(Sales), 0) * 100, 2)
        AS Profit_Margin
FROM sales_analysis
GROUP BY Category
ORDER BY Total_Sales DESC;


-- 8. SUB-CATEGORY PERFORMANCE

SELECT
    Category,
    `Sub-Category`,
    ROUND(SUM(Sales), 2) AS Total_Sales,
    ROUND(SUM(Profit), 2) AS Total_Profit,
    SUM(Quantity) AS Total_Quantity
FROM sales_analysis
GROUP BY Category, `Sub-Category`
ORDER BY Total_Profit DESC;


-- 9. REGIONAL PERFORMANCE

SELECT
    Region,
    ROUND(SUM(Sales), 2) AS Total_Sales,
    ROUND(SUM(Profit), 2) AS Total_Profit,
    COUNT(DISTINCT `Order ID`) AS Total_Orders
FROM sales_analysis
GROUP BY Region
ORDER BY Total_Sales DESC;


-- 10. STATE-WISE PERFORMANCE

SELECT
    `State/Province`,
    ROUND(SUM(Sales), 2) AS Total_Sales,
    ROUND(SUM(Profit), 2) AS Total_Profit
FROM sales_analysis
GROUP BY `State/Province`
ORDER BY Total_Sales DESC
LIMIT 10;


-- 11. CUSTOMER ANALYSIS

SELECT
    `Customer ID`,
    `Customer Name`,
    COUNT(DISTINCT `Order ID`) AS Number_Of_Orders,
    ROUND(SUM(Sales), 2) AS Customer_Sales,
    ROUND(SUM(Profit), 2) AS Customer_Profit
FROM sales_analysis
GROUP BY `Customer ID`, `Customer Name`
ORDER BY Customer_Sales DESC
LIMIT 10;


-- 12. CUSTOMER SEGMENT ANALYSIS

SELECT
    Segment,
    COUNT(DISTINCT `Customer ID`) AS Total_Customers,
    COUNT(DISTINCT `Order ID`) AS Total_Orders,
    ROUND(SUM(Sales), 2) AS Total_Sales,
    ROUND(SUM(Profit), 2) AS Total_Profit
FROM sales_analysis
GROUP BY Segment
ORDER BY Total_Sales DESC;


-- 13. DISCOUNT ANALYSIS

SELECT
    Discount,
    COUNT(*) AS Total_Records,
    ROUND(SUM(Sales), 2) AS Total_Sales,
    ROUND(SUM(Profit), 2) AS Total_Profit
FROM sales_analysis
GROUP BY Discount
ORDER BY Discount;


-- 14. LOSS-MAKING PRODUCTS

SELECT
    `Product Name`,
    ROUND(SUM(Sales), 2) AS Total_Sales,
    ROUND(SUM(Profit), 2) AS Total_Profit
FROM sales_analysis
GROUP BY `Product Name`
HAVING SUM(Profit) < 0
ORDER BY Total_Profit ASC
LIMIT 10;


-- 15. SHIPPING PERFORMANCE

SELECT
    `Ship Mode`,
    COUNT(DISTINCT `Order ID`) AS Total_Orders,
    ROUND(SUM(Sales), 2) AS Total_Sales,
    ROUND(AVG(DATEDIFF(Ship_Date, Order_Date)), 2)
        AS Average_Shipping_Days
FROM sales_analysis
GROUP BY `Ship Mode`
ORDER BY Total_Orders DESC;


-- 16. TOP 10 PRODUCTS BY SALES

SELECT
    `Product Name`,
    ROUND(SUM(Sales), 2) AS Total_Sales,
    SUM(Quantity) AS Total_Quantity
FROM sales_analysis
GROUP BY `Product Name`
ORDER BY Total_Sales DESC
LIMIT 10;


-- 17. COMMON TABLE EXPRESSION (CTE)
-- Category performance ranking

WITH Category_Summary AS (
    SELECT
        Category,
        SUM(Sales) AS Total_Sales,
        SUM(Profit) AS Total_Profit
    FROM sales_analysis
    GROUP BY Category
)
SELECT
    Category,
    ROUND(Total_Sales, 2) AS Total_Sales,
    ROUND(Total_Profit, 2) AS Total_Profit
FROM Category_Summary
ORDER BY Total_Sales DESC;


-- 18. WINDOW FUNCTION
-- Rank products based on sales

WITH Product_Summary AS (
    SELECT
        `Product Name`,
        SUM(Sales) AS Total_Sales
    FROM sales_analysis
    GROUP BY `Product Name`
)
SELECT
    `Product Name`,
    ROUND(Total_Sales, 2) AS Total_Sales,
    RANK() OVER (ORDER BY Total_Sales DESC) AS Sales_Rank
FROM Product_Summary
ORDER BY Sales_Rank
LIMIT 10;


-- 19. RUNNING MONTHLY SALES

WITH Monthly_Summary AS (
    SELECT
        DATE_FORMAT(Order_Date, '%Y-%m') AS Sales_Month,
        SUM(Sales) AS Monthly_Sales
    FROM sales_analysis
    GROUP BY DATE_FORMAT(Order_Date, '%Y-%m')
)
SELECT
    Sales_Month,
    ROUND(Monthly_Sales, 2) AS Monthly_Sales,
    ROUND(
        SUM(Monthly_Sales) OVER (ORDER BY Sales_Month), 2
    ) AS Running_Total_Sales
FROM Monthly_Summary
ORDER BY Sales_Month;


-- 20. FINAL BUSINESS SUMMARY

SELECT
    Region,
    Category,
    ROUND(SUM(Sales), 2) AS Total_Sales,
    ROUND(SUM(Profit), 2) AS Total_Profit,
    COUNT(DISTINCT `Order ID`) AS Total_Orders
FROM sales_analysis
GROUP BY Region, Category
ORDER BY Region, Total_Sales DESC;
