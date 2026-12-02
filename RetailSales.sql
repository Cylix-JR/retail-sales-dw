CREATE DATABASE RetailSalesDW;
GO

USE RetailSalesDW;
GO

CREATE TABLE DimDate (
	DateKey INT IDENTITY(1,1) PRIMARY KEY,
	Date nvarchar(100),
	Month nvarchar(100),
	Quarter nvarchar(100),
	Year nvarchar(100)
);

ALTER TABLE DimDate
ADD MonthNumber INT;

UPDATE DimDate
SET MonthNumber = MONTH(CAST(Date AS DATE));

CREATE TABLE DimCustomer (
	CustomerKey INT IDENTITY(1,1) PRIMARY KEY,
	CustomerID nvarchar(100),
	CustomerName nvarchar(100),
	Gender nvarchar(100),
	AgeGroup nvarchar(100),
	City nvarchar(100),
	Country nvarchar(100)
);

CREATE TABLE DimProduct (
	ProductKey INT IDENTITY(1,1) PRIMARY KEY,
	ProductID nvarchar(100),
	ProductName nvarchar(100),
	Category nvarchar(100),
	Brand nvarchar(100)
);

CREATE TABLE DimStore (
	StoreKey INT IDENTITY(1,1) PRIMARY KEY,
	StoreID nvarchar(100),
	StoreName nvarchar(100),
	StoreCity nvarchar(100),
	Region nvarchar(100)
);

CREATE TABLE FactSales (
	SalesID INT PRIMARY KEY,
	DateKey INT,
	CustomerKey INT,
	ProductKey INT,
	StoreKey INT,
	Quantity INT,
	UnitPrice INT,
	SalesAmount INT,
	Discount INT,
	FOREIGN KEY (DateKey) REFERENCES DimDate(DateKey),
	FOREIGN KEY (CustomerKey) REFERENCES DimCustomer(CustomerKey),
	FOREIGN KEY (ProductKey) REFERENCES DimProduct(ProductKey),
	FOREIGN KEY (StoreKey) REFERENCES DimStore(StoreKey)
);

SELECT TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_TYPE = 'BASE TABLE';

SELECT TOP 5 * FROM DimDate;
SELECT TOP 5 *  FROM DimCustomer;
SELECT TOP 5 *  FROM DimProduct;
SELECT TOP 5 *  FROM DimStore;
SELECT TOP 10 *  FROM FactSales;

ALTER TABLE DimDate
DROP COLUMN Date;

EXEC sp_rename 'DimDate.CleanDate','Date','COLUMN';

UPDATE DimDate
SET CleanDate = CONVERT(nvarchar(100), CAST(Date AS DATE), 23);

-- Delete FactSales first (it references the dimension tables)
DELETE FROM FactSales;

-- Now delete all dimension tables
DELETE FROM DimCustomer;
DELETE FROM DimProduct;
DELETE FROM DimStore;
DELETE FROM DimDate;

DBCC CHECKIDENT ('DimDate', RESEED, 0);
DBCC CHECKIDENT ('DimCustomer', RESEED, 0);
DBCC CHECKIDENT ('DimProduct', RESEED, 0);
DBCC CHECKIDENT ('DimStore', RESEED, 0);

SELECT COUNT(*) FROM DimDate;
SELECT COUNT(*) FROM DimCustomer;
SELECT COUNT(*) FROM DimProduct;
SELECT COUNT(*) FROM DimStore;
SELECT COUNT(*) FROM FactSales;

SELECT
	SUM(CASE WHEN SalesID IS NULL THEN 1 ELSE 0 END) AS NullSalesID,
	SUM(CASE WHEN DateKey IS NULL THEN 1 ELSE 0 END) AS NullDateKey,
	SUM(CASE WHEN CustomerKey IS NULL THEN 1 ELSE 0 END) AS NullCustomerKey,
	SUM(CASE WHEN ProductKey IS NULL THEN 1 ELSE 0 END) AS NullProductKey,
	SUM(CASE WHEN StoreKey IS NULL THEN 1 ELSE 0 END) AS NullStoreKey,
	SUM(CASE WHEN Quantity IS NULL THEN 1 ELSE 0 END) AS NullQuantity,
	SUM(CASE WHEN UnitPrice IS NULL THEN 1 ELSE 0 END) AS NullUnitPrice,
	SUM(CASE WHEN SalesAmount IS NULL THEN 1 ELSE 0 END) AS NullSalesAmount,
	SUM(CASE WHEN Discount IS NULL THEN 1 ELSE 0 END) AS NullDiscount
FROM FactSales;

SELECT SalesID, COUNT(*) AS Count
FROM FactSales
GROUP BY SalesID
HAVING COUNT(*) > 1;

SELECT COUNT(*) AS OrphanedDateKeys
FROM FactSales f
LEFT JOIN DimDate d ON f.DateKey = d.DateKey
WHERE d.DateKey IS NULL;

SELECT COUNT(*) AS OrphanedCustomerKeys
FROM FactSales f
LEFT JOIN DimCustomer c ON f.CustomerKey = c.CustomerKey
WHERE c.CustomerKey IS NULL;

SELECT COUNT(*) AS OrphanedProductKeys
FROM FactSales f
LEFT JOIN DimProduct p ON f.ProductKey = p.ProductKey
WHERE p.ProductKey IS NULL;

SELECT COUNT(*) AS OrphanedStoreKeys
FROM FactSales f
LEFT JOIN DimStore s ON f.StoreKey = s.StoreKey
WHERE s.StoreKey IS NULL;

SELECT
	SUM(CASE WHEN Quantity < 0 THEN 1 ELSE 0 END) AS NegativeQuantity,
	SUM(CASE WHEN UnitPrice < 0 THEN 1 ELSE 0 END) AS NegativeUnitPrice,
	SUM(CASE WHEN SalesAmount < 0 THEN 1 ELSE 0 END) AS NegativeSalesAmount,
	SUM(CASE WHEN Discount < 0 THEN 1 ELSE 0 END) AS NegativeDiscount
FROM FactSales;

SELECT
  MIN(Date) AS EarliestDate,
  MAX(Date) AS LatestDate
FROM DimDate;


