
USE RetailDW;
GO

/*====================================================
  RETAIL DATA WAREHOUSE - STAR SCHEMA
  SOURCE TABLE: dbo.OnlineRetail_Staging
  SOURCE ROWS: 541909
====================================================*/



-- =========================================
-- STEP 1: CREATE DIMCUSTOMER TABLE
-- =========================================

CREATE TABLE dbo.DimCustomer
(
    CustomerKey INT IDENTITY(1,1) PRIMARY KEY,
    CustomerID INT NOT NULL UNIQUE
);

GO


-- =========================================
-- STEP 2: LOAD DIMCUSTOMER DATA
-- =========================================

INSERT INTO dbo.DimCustomer (CustomerID)
SELECT DISTINCT CustomerID
FROM dbo.OnlineRetail_Staging
WHERE CustomerID IS NOT NULL;

GO


-- =========================================
-- STEP 3: CREATE DIMPRODUCT TABLE
-- =========================================

CREATE TABLE dbo.DimProduct
(
    ProductKey INT IDENTITY(1,1) PRIMARY KEY,
    StockCode NVARCHAR(50) NOT NULL UNIQUE,
    Description NVARCHAR(500) NULL
);

GO


-- =========================================
-- STEP 4: LOAD DIMPRODUCT DATA
-- One row per StockCode
-- =========================================

INSERT INTO dbo.DimProduct
(
    StockCode,
    Description
)
SELECT
    StockCode,
    MAX(Description) AS Description
FROM dbo.OnlineRetail_Staging
WHERE StockCode IS NOT NULL
GROUP BY StockCode;

GO


-- =========================================
-- STEP 5: CREATE DIMDATE TABLE
-- =========================================

CREATE TABLE dbo.DimDate
(
    DateKey INT PRIMARY KEY,
    FullDate DATE NOT NULL UNIQUE,
    [Year] INT NOT NULL,
    [Month] INT NOT NULL,
    MonthName NVARCHAR(20) NOT NULL,
    [Quarter] INT NOT NULL
);

GO


-- =========================================
-- STEP 6: LOAD DIMDATE DATA
-- DateKey format: YYYYMMDD
-- =========================================

INSERT INTO dbo.DimDate
(
    DateKey,
    FullDate,
    [Year],
    [Month],
    MonthName,
    [Quarter]
)
SELECT DISTINCT
    CONVERT(INT, CONVERT(CHAR(8), CAST(InvoiceDate AS DATE), 112)),
    CAST(InvoiceDate AS DATE),
    YEAR(InvoiceDate),
    MONTH(InvoiceDate),
    DATENAME(MONTH, InvoiceDate),
    DATEPART(QUARTER, InvoiceDate)
FROM dbo.OnlineRetail_Staging
WHERE InvoiceDate IS NOT NULL;

GO


-- =========================================
-- STEP 7: CREATE DIMCOUNTRY TABLE
-- =========================================

CREATE TABLE dbo.DimCountry
(
    CountryKey INT IDENTITY(1,1) PRIMARY KEY,
    Country NVARCHAR(100) NOT NULL UNIQUE
);

GO


-- =========================================
-- STEP 8: LOAD DIMCOUNTRY DATA
-- =========================================

INSERT INTO dbo.DimCountry (Country)
SELECT DISTINCT Country
FROM dbo.OnlineRetail_Staging
WHERE Country IS NOT NULL;

GO


-- =========================================
-- STEP 9: CREATE FACTSALES TABLE
-- Central Fact Table
-- Grain: One product line per invoice
-- =========================================

CREATE TABLE dbo.FactSales
(
    SalesKey BIGINT IDENTITY(1,1) PRIMARY KEY,

    InvoiceNo NVARCHAR(50) NOT NULL,

    DateKey INT NOT NULL,
    ProductKey INT NOT NULL,
    CustomerKey INT NULL,
    CountryKey INT NOT NULL,

    Quantity INT NOT NULL,
    UnitPrice DECIMAL(18,2) NOT NULL,
    Revenue DECIMAL(18,2) NOT NULL,

    FOREIGN KEY (DateKey)
        REFERENCES dbo.DimDate(DateKey),

    FOREIGN KEY (ProductKey)
        REFERENCES dbo.DimProduct(ProductKey),

    FOREIGN KEY (CustomerKey)
        REFERENCES dbo.DimCustomer(CustomerKey),

    FOREIGN KEY (CountryKey)
        REFERENCES dbo.DimCountry(CountryKey)
);

GO


-- =========================================
-- STEP 10: LOAD FACTSALES DATA
-- JOIN ALL DIMENSION TABLES
-- =========================================

DECLARE @SourceRows BIGINT;
DECLARE @LoadedRows BIGINT;

SELECT @SourceRows = COUNT_BIG(*)
FROM dbo.OnlineRetail_Staging;

BEGIN TRY

    BEGIN TRANSACTION;

    INSERT INTO dbo.FactSales
    (
        InvoiceNo,
        DateKey,
        ProductKey,
        CustomerKey,
        CountryKey,
        Quantity,
        UnitPrice,
        Revenue
    )
    SELECT
        O.InvoiceNo,
        D.DateKey,
        P.ProductKey,
        C.CustomerKey,
        CO.CountryKey,
        O.Quantity,
        CAST(O.UnitPrice AS DECIMAL(18,2)),
        CAST(O.Quantity * O.UnitPrice AS DECIMAL(18,2))

    FROM dbo.OnlineRetail_Staging O

    INNER JOIN dbo.DimDate D
        ON CAST(O.InvoiceDate AS DATE) = D.FullDate

    INNER JOIN dbo.DimProduct P
        ON O.StockCode = P.StockCode

    LEFT JOIN dbo.DimCustomer C
        ON O.CustomerID = C.CustomerID

    INNER JOIN dbo.DimCountry CO
        ON O.Country = CO.Country;

    SET @LoadedRows = @@ROWCOUNT;

    IF @LoadedRows = @SourceRows
    BEGIN
        COMMIT TRANSACTION;

        SELECT
            'SUCCESS' AS Status,
            @SourceRows AS SourceRows,
            @LoadedRows AS LoadedRows;
    END
    ELSE
    BEGIN
        ROLLBACK TRANSACTION;

        SELECT
            'ROLLED BACK' AS Status,
            @SourceRows AS SourceRows,
            @LoadedRows AS LoadedRows;
    END;

END TRY

BEGIN CATCH

    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    SELECT ERROR_MESSAGE() AS ErrorMessage;

END CATCH;

GO


-- =========================================
-- STEP 11: VERIFY DIMENSION TABLE COUNTS
-- =========================================

SELECT 'DimCustomer' AS TableName,
       COUNT(*) AS TotalRows
FROM dbo.DimCustomer

UNION ALL

SELECT 'DimProduct',
       COUNT(*)
FROM dbo.DimProduct

UNION ALL

SELECT 'DimDate',
       COUNT(*)
FROM dbo.DimDate

UNION ALL

SELECT 'DimCountry',
       COUNT(*)
FROM dbo.DimCountry

UNION ALL

SELECT 'FactSales',
       COUNT(*)
FROM dbo.FactSales;

GO


-- =========================================
-- STEP 12: VERIFY FACTSALES DATA
-- =========================================

SELECT TOP 20 *
FROM dbo.FactSales;

GO


-- =========================================
-- END OF STAR SCHEMA PROJECT
-- =========================================
