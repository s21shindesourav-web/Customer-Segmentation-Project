-- ============================================================
-- Customer Segmentation Analysis — MySQL Queries
-- Tables: customers, transactions
-- ============================================================

-- 1. CREATE TABLES
-- ============================================================

CREATE TABLE IF NOT EXISTS customers (
    Customer_ID       VARCHAR(20) PRIMARY KEY,
    Customer_Name     VARCHAR(100),
    Age               INT,
    Gender            VARCHAR(10),
    City              VARCHAR(50),
    Region            VARCHAR(20),
    Join_Date         DATE,
    Email             VARCHAR(100),
    Loyalty_Points    INT,
    Preferred_Channel VARCHAR(20)
);

CREATE TABLE IF NOT EXISTS transactions (
    Transaction_ID   VARCHAR(20) PRIMARY KEY,
    Customer_ID      VARCHAR(20),
    Transaction_Date DATE,
    Category         VARCHAR(50),
    Product_Name     VARCHAR(100),
    Quantity         INT,
    Unit_Price       DECIMAL(10,2),
    Discount         DECIMAL(5,2),
    Amount           DECIMAL(10,2),
    Channel          VARCHAR(20),
    Payment_Method   VARCHAR(30),
    Return_Flag      VARCHAR(5),
    FOREIGN KEY (Customer_ID) REFERENCES customers(Customer_ID)
);

-- ============================================================
-- 2. BASIC OVERVIEW
-- ============================================================

-- Total customers and transactions
SELECT
    (SELECT COUNT(*) FROM customers)    AS Total_Customers,
    (SELECT COUNT(*) FROM transactions) AS Total_Transactions,
    (SELECT ROUND(SUM(Amount), 2) FROM transactions WHERE Return_Flag = 'No') AS Net_Revenue;

-- Customer demographics breakdown
SELECT
    Gender,
    COUNT(*) AS Count,
    ROUND(AVG(Age), 1) AS Avg_Age,
    ROUND(AVG(Loyalty_Points), 0) AS Avg_Loyalty_Points
FROM customers
GROUP BY Gender;

-- ============================================================
-- 3. RFM ANALYSIS (Recency, Frequency, Monetary)
-- ============================================================

-- Step 1: Calculate RFM values per customer
CREATE OR REPLACE VIEW rfm_base AS
SELECT
    c.Customer_ID,
    c.Customer_Name,
    c.Region,
    c.Gender,
    c.Age,
    DATEDIFF('2024-01-01', MAX(t.Transaction_Date)) AS Recency_Days,
    COUNT(t.Transaction_ID)                          AS Frequency,
    ROUND(SUM(t.Amount), 2)                          AS Monetary
FROM customers c
JOIN transactions t ON c.Customer_ID = t.Customer_ID
WHERE t.Return_Flag = 'No'
GROUP BY c.Customer_ID, c.Customer_Name, c.Region, c.Gender, c.Age;

-- Step 2: Assign RFM Scores (1–4 scale)
CREATE OR REPLACE VIEW rfm_scored AS
SELECT *,
    CASE
        WHEN Recency_Days <= 90  THEN 4
        WHEN Recency_Days <= 180 THEN 3
        WHEN Recency_Days <= 270 THEN 2
        ELSE 1
    END AS R_Score,
    CASE
        WHEN Frequency >= 15 THEN 4
        WHEN Frequency >= 8  THEN 3
        WHEN Frequency >= 3  THEN 2
        ELSE 1
    END AS F_Score,
    CASE
        WHEN Monetary >= 100000 THEN 4
        WHEN Monetary >= 50000  THEN 3
        WHEN Monetary >= 20000  THEN 2
        ELSE 1
    END AS M_Score
FROM rfm_base;

-- Step 3: Segment customers based on RFM
SELECT
    Customer_ID,
    Customer_Name,
    Recency_Days,
    Frequency,
    Monetary,
    (R_Score + F_Score + M_Score) AS RFM_Total_Score,
    CASE
        WHEN (R_Score + F_Score + M_Score) >= 10 THEN 'Champions'
        WHEN (R_Score + F_Score + M_Score) >= 8  THEN 'Loyal Customers'
        WHEN (R_Score + F_Score + M_Score) >= 6  THEN 'Potential Loyalists'
        WHEN R_Score >= 3 AND (F_Score + M_Score) <= 3 THEN 'New Customers'
        WHEN R_Score <= 2 AND (F_Score + M_Score) >= 6 THEN 'At Risk'
        ELSE 'Lost Customers'
    END AS Segment
FROM rfm_scored
ORDER BY RFM_Total_Score DESC;

-- ============================================================
-- 4. SEGMENT SUMMARY
-- ============================================================
SELECT
    Segment,
    COUNT(*) AS Customer_Count,
    ROUND(AVG(Recency_Days), 0)  AS Avg_Recency,
    ROUND(AVG(Frequency), 1)     AS Avg_Frequency,
    ROUND(AVG(Monetary), 2)      AS Avg_Monetary,
    ROUND(SUM(Monetary), 2)      AS Total_Revenue
FROM (
    SELECT *,
        CASE
            WHEN (R_Score + F_Score + M_Score) >= 10 THEN 'Champions'
            WHEN (R_Score + F_Score + M_Score) >= 8  THEN 'Loyal Customers'
            WHEN (R_Score + F_Score + M_Score) >= 6  THEN 'Potential Loyalists'
            WHEN R_Score >= 3 AND (F_Score + M_Score) <= 3 THEN 'New Customers'
            WHEN R_Score <= 2 AND (F_Score + M_Score) >= 6 THEN 'At Risk'
            ELSE 'Lost Customers'
        END AS Segment
    FROM rfm_scored
) seg_data
GROUP BY Segment
ORDER BY Total_Revenue DESC;

-- ============================================================
-- 5. HIGH-VALUE CUSTOMERS (Top 20%)
-- ============================================================
SELECT
    c.Customer_ID,
    c.Region,
    c.Gender,
    c.Age,
    COUNT(t.Transaction_ID) AS Orders,
    ROUND(SUM(t.Amount), 2) AS Total_Spent,
    ROUND(AVG(t.Amount), 2) AS Avg_Order_Value,
    MAX(t.Transaction_Date) AS Last_Purchase
FROM customers c
JOIN transactions t ON c.Customer_ID = t.Customer_ID
WHERE t.Return_Flag = 'No'
GROUP BY c.Customer_ID, c.Region, c.Gender, c.Age
ORDER BY Total_Spent DESC
LIMIT 100;

-- ============================================================
-- 6. PURCHASE BEHAVIOR BY CATEGORY
-- ============================================================
SELECT
    Category,
    COUNT(Transaction_ID)   AS Transactions,
    ROUND(SUM(Amount), 2)   AS Total_Revenue,
    ROUND(AVG(Amount), 2)   AS Avg_Transaction_Value,
    COUNT(DISTINCT Customer_ID) AS Unique_Customers
FROM transactions
WHERE Return_Flag = 'No'
GROUP BY Category
ORDER BY Total_Revenue DESC;

-- ============================================================
-- 7. CHANNEL PREFERENCE ANALYSIS
-- ============================================================
SELECT
    Channel,
    COUNT(*)                    AS Transactions,
    COUNT(DISTINCT Customer_ID) AS Unique_Customers,
    ROUND(SUM(Amount), 2)       AS Revenue,
    ROUND(AVG(Amount), 2)       AS Avg_Order_Value
FROM transactions
WHERE Return_Flag = 'No'
GROUP BY Channel
ORDER BY Revenue DESC;

-- ============================================================
-- 8. MONTHLY PURCHASING TREND
-- ============================================================
SELECT
    YEAR(Transaction_Date)  AS Year,
    MONTH(Transaction_Date) AS Month,
    COUNT(*)                AS Transactions,
    COUNT(DISTINCT Customer_ID) AS Active_Customers,
    ROUND(SUM(Amount), 2)   AS Monthly_Revenue
FROM transactions
WHERE Return_Flag = 'No'
GROUP BY Year, Month
ORDER BY Year, Month;

-- ============================================================
-- 9. CUSTOMER RETENTION — REPEAT vs ONE-TIME
-- ============================================================
SELECT
    CASE WHEN Order_Count = 1 THEN 'One-Time Buyer'
         WHEN Order_Count <= 5 THEN 'Occasional (2–5 orders)'
         WHEN Order_Count <= 10 THEN 'Regular (6–10 orders)'
         ELSE 'Frequent (10+ orders)'
    END AS Buyer_Type,
    COUNT(*) AS Customer_Count,
    ROUND(AVG(Total_Spent), 2) AS Avg_Spend
FROM (
    SELECT Customer_ID,
           COUNT(*) AS Order_Count,
           SUM(Amount) AS Total_Spent
    FROM transactions
    WHERE Return_Flag = 'No'
    GROUP BY Customer_ID
) t
GROUP BY Buyer_Type
ORDER BY Avg_Spend DESC;

-- ============================================================
-- 10. REGIONAL CUSTOMER DISTRIBUTION
-- ============================================================
SELECT
    c.Region,
    COUNT(DISTINCT c.Customer_ID)   AS Customers,
    COUNT(t.Transaction_ID)         AS Transactions,
    ROUND(SUM(t.Amount), 2)         AS Revenue,
    ROUND(AVG(t.Amount), 2)         AS Avg_Order_Value
FROM customers c
JOIN transactions t ON c.Customer_ID = t.Customer_ID
WHERE t.Return_Flag = 'No'
GROUP BY c.Region
ORDER BY Revenue DESC;

-- ============================================================
-- 11. PAYMENT METHOD PREFERENCE
-- ============================================================
SELECT
    Payment_Method,
    COUNT(*) AS Transactions,
    ROUND(SUM(Amount), 2) AS Revenue,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM transactions WHERE Return_Flag='No'), 2) AS Pct
FROM transactions
WHERE Return_Flag = 'No'
GROUP BY Payment_Method
ORDER BY Transactions DESC;

-- ============================================================
-- 12. AGE GROUP SEGMENTATION
-- ============================================================
SELECT
    CASE
        WHEN c.Age BETWEEN 18 AND 25 THEN '18–25 (Gen Z)'
        WHEN c.Age BETWEEN 26 AND 35 THEN '26–35 (Millennials)'
        WHEN c.Age BETWEEN 36 AND 50 THEN '36–50 (Gen X)'
        ELSE '50+ (Boomers)'
    END AS Age_Group,
    COUNT(DISTINCT c.Customer_ID) AS Customers,
    ROUND(SUM(t.Amount), 2)       AS Total_Revenue,
    ROUND(AVG(t.Amount), 2)       AS Avg_Order_Value
FROM customers c
JOIN transactions t ON c.Customer_ID = t.Customer_ID
WHERE t.Return_Flag = 'No'
GROUP BY Age_Group
ORDER BY Total_Revenue DESC;
