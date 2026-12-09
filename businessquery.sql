
USE RetailDW;
GO

-- =========================================
-- QUERY 1: TOTAL RECORDS
-- =========================================

SELECT COUNT(*) AS TotalRecords
FROM dbo.OnlineRetail_Staging;


-- =========================================
-- QUERY 2: TOTAL UNIQUE CUSTOMERS
-- =========================================

SELECT COUNT(DISTINCT CustomerID) AS TotalCustomers
FROM dbo.OnlineRetail_Staging
WHERE CustomerID IS NOT NULL;


-- =========================================
-- QUERY 3: TOTAL REVENUE
-- =========================================

SELECT SUM(Quantity * UnitPrice) AS TotalRevenue
FROM dbo.OnlineRetail_Staging;


-- =========================================
-- QUERY 4: MONTHLY REVENUE
-- =========================================

SELECT
    YEAR(InvoiceDate) AS SalesYear,
    MONTH(InvoiceDate) AS SalesMonth,
    DATENAME(MONTH, InvoiceDate) AS MonthName,
    SUM(Quantity * UnitPrice) AS MonthlyRevenue
FROM dbo.OnlineRetail_Staging
WHERE InvoiceDate IS NOT NULL
GROUP BY
    YEAR(InvoiceDate),
    MONTH(InvoiceDate),
    DATENAME(MONTH, InvoiceDate)
ORDER BY SalesYear, SalesMonth;


-- =========================================
-- QUERY 5: COUNTRY-WISE REVENUE
-- =========================================

SELECT
    Country,
    SUM(Quantity * UnitPrice) AS TotalRevenue
FROM dbo.OnlineRetail_Staging
GROUP BY Country
ORDER BY TotalRevenue DESC;


-- =========================================
-- QUERY 6: TOP 10 BEST-SELLING PRODUCTS
-- =========================================

SELECT TOP 10
    StockCode,
    Description,
    SUM(Quantity) AS TotalQuantitySold
FROM dbo.OnlineRetail_Staging
GROUP BY StockCode, Description
ORDER BY TotalQuantitySold DESC;


-- =========================================
-- QUERY 7: TOP 10 CUSTOMERS BY REVENUE
-- =========================================

SELECT TOP 10
    CustomerID,
    SUM(Quantity * UnitPrice) AS TotalRevenue
FROM dbo.OnlineRetail_Staging
WHERE CustomerID IS NOT NULL
GROUP BY CustomerID
ORDER BY TotalRevenue DESC;


-- =========================================
-- QUERY 8: DAILY REVENUE
-- =========================================

SELECT
    CAST(InvoiceDate AS DATE) AS SalesDate,
    SUM(Quantity * UnitPrice) AS DailyRevenue
FROM dbo.OnlineRetail_Staging
WHERE InvoiceDate IS NOT NULL
GROUP BY CAST(InvoiceDate AS DATE)
ORDER BY SalesDate;


-- =========================================
-- QUERY 9: AVERAGE ORDER VALUE
-- =========================================

SELECT
    SUM(Quantity * UnitPrice) /
    NULLIF(COUNT(DISTINCT InvoiceNo), 0) AS AverageOrderValue
FROM dbo.OnlineRetail_Staging;


-- =========================================
-- QUERY 10: MONTHLY PRODUCT SALES
-- =========================================

SELECT
    YEAR(InvoiceDate) AS SalesYear,
    MONTH(InvoiceDate) AS SalesMonth,
    StockCode,
    Description,
    SUM(Quantity) AS TotalQuantity
FROM dbo.OnlineRetail_Staging
WHERE InvoiceDate IS NOT NULL
GROUP BY
    YEAR(InvoiceDate),
    MONTH(InvoiceDate),
    StockCode,
    Description
ORDER BY SalesYear, SalesMonth, TotalQuantity DESC;


-- =========================================
-- QUERY 11: CUSTOMER REVENUE RANKING
-- USING DENSE_RANK()
-- =========================================

WITH CustomerRevenue AS
(
    SELECT
        CustomerID,
        SUM(Quantity * UnitPrice) AS TotalRevenue
    FROM dbo.OnlineRetail_Staging
    WHERE CustomerID IS NOT NULL
    GROUP BY CustomerID
)
SELECT
    CustomerID,
    TotalRevenue,
    DENSE_RANK() OVER
    (
        ORDER BY TotalRevenue DESC
    ) AS RevenueRank
FROM CustomerRevenue
ORDER BY RevenueRank;


-- =========================================
-- QUERY 12: RUNNING TOTAL DAILY REVENUE
-- =========================================

WITH DailySales AS
(
    SELECT
        CAST(InvoiceDate AS DATE) AS SalesDate,
        SUM(Quantity * UnitPrice) AS DailyRevenue
    FROM dbo.OnlineRetail_Staging
    WHERE InvoiceDate IS NOT NULL
    GROUP BY CAST(InvoiceDate AS DATE)
)
SELECT
    SalesDate,
    DailyRevenue,
    SUM(DailyRevenue) OVER
    (
        ORDER BY SalesDate
        ROWS BETWEEN UNBOUNDED PRECEDING
        AND CURRENT ROW
    ) AS RunningTotal
FROM DailySales
ORDER BY SalesDate;


-- =========================================
-- QUERY 13: MONTH-OVER-MONTH REVENUE
-- USING LAG()
-- =========================================

WITH MonthlySales AS
(
    SELECT
        YEAR(InvoiceDate) AS SalesYear,
        MONTH(InvoiceDate) AS SalesMonth,
        SUM(Quantity * UnitPrice) AS MonthlyRevenue
    FROM dbo.OnlineRetail_Staging
    WHERE InvoiceDate IS NOT NULL
    GROUP BY
        YEAR(InvoiceDate),
        MONTH(InvoiceDate)
),
PreviousMonth AS
(
    SELECT
        SalesYear,
        SalesMonth,
        MonthlyRevenue,
        LAG(MonthlyRevenue) OVER
        (
            ORDER BY SalesYear, SalesMonth
        ) AS PreviousRevenue
    FROM MonthlySales
)
SELECT
    SalesYear,
    SalesMonth,
    MonthlyRevenue,
    PreviousRevenue,
    MonthlyRevenue - PreviousRevenue AS RevenueChange
FROM PreviousMonth
ORDER BY SalesYear, SalesMonth;


-- =========================================
-- QUERY 14: YEAR-OVER-YEAR REVENUE
-- USING LAG()
-- =========================================

WITH YearlySales AS
(
    SELECT
        YEAR(InvoiceDate) AS SalesYear,
        SUM(Quantity * UnitPrice) AS YearlyRevenue
    FROM dbo.OnlineRetail_Staging
    WHERE InvoiceDate IS NOT NULL
    GROUP BY YEAR(InvoiceDate)
)
SELECT
    SalesYear,
    YearlyRevenue,
    LAG(YearlyRevenue) OVER
    (
        ORDER BY SalesYear
    ) AS PreviousYearRevenue
FROM YearlySales
ORDER BY SalesYear;


-- =========================================
-- QUERY 15: TOP PRODUCT IN EACH COUNTRY
-- USING RANK()
-- =========================================

WITH ProductSales AS
(
    SELECT
        Country,
        StockCode,
        Description,
        SUM(Quantity) AS TotalQuantity
    FROM dbo.OnlineRetail_Staging
    GROUP BY Country, StockCode, Description
),
ProductRanking AS
(
    SELECT
        Country,
        StockCode,
        Description,
        TotalQuantity,
        RANK() OVER
        (
            PARTITION BY Country
            ORDER BY TotalQuantity DESC
        ) AS ProductRank
    FROM ProductSales
)
SELECT
    Country,
    StockCode,
    Description,
    TotalQuantity,
    ProductRank
FROM ProductRanking
WHERE ProductRank = 1
ORDER BY Country;


-- =========================================
-- END OF 15 SQL QUERIES
-- TABLE: OnlineRetail_Staging
-- =========================================


