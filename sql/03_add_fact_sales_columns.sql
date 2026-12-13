USE EcommerceDW_2026;
GO

SET XACT_ABORT ON;

BEGIN TRANSACTION;

IF COL_LENGTH(N'dbo.Fact_Sales', N'Order_Status') IS NULL
    ALTER TABLE dbo.Fact_Sales ADD Order_Status nvarchar(100) NULL;

IF COL_LENGTH(N'dbo.Fact_Sales', N'Payment_Status') IS NULL
    ALTER TABLE dbo.Fact_Sales ADD Payment_Status nvarchar(100) NULL;

IF COL_LENGTH(N'dbo.Fact_Sales', N'Return_Status') IS NULL
    ALTER TABLE dbo.Fact_Sales ADD Return_Status nvarchar(100) NULL;

IF COL_LENGTH(N'dbo.Fact_Sales', N'Return_Reason') IS NULL
    ALTER TABLE dbo.Fact_Sales ADD Return_Reason nvarchar(100) NULL;

IF COL_LENGTH(N'dbo.Fact_Sales', N'Coupon_Code') IS NULL
    ALTER TABLE dbo.Fact_Sales ADD Coupon_Code nvarchar(100) NULL;

IF COL_LENGTH(N'dbo.Fact_Sales', N'Review_Sentiment') IS NULL
    ALTER TABLE dbo.Fact_Sales ADD Review_Sentiment nvarchar(100) NULL;

IF COL_LENGTH(N'dbo.Fact_Sales', N'Unit_Price_USD') IS NULL
    ALTER TABLE dbo.Fact_Sales ADD Unit_Price_USD decimal(18,2) NULL;

COMMIT TRANSACTION;
