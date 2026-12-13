IF DB_ID(N'EcommerceDW_2026') IS NULL
    CREATE DATABASE EcommerceDW_2026;
GO

USE EcommerceDW_2026;
GO

CREATE TABLE dbo.Dim_Geography (
    Customer_City      nvarchar(100) NOT NULL PRIMARY KEY,
    Customer_Region    nvarchar(100) NOT NULL,
    Customer_Country   nvarchar(100) NOT NULL,
    Customer_Continent nvarchar(100) NOT NULL
);

CREATE TABLE dbo.Dim_Customer (
    Customer_ID      nvarchar(100) NOT NULL PRIMARY KEY,
    Customer_Name    nvarchar(100) NOT NULL,
    Customer_Age     int           NOT NULL,
    Customer_Gender  nvarchar(100) NOT NULL,
    Customer_Segment nvarchar(100) NOT NULL,
    Customer_City    nvarchar(100) NOT NULL
);

CREATE TABLE dbo.Dim_Product (
    Product_ID          nvarchar(100) NOT NULL PRIMARY KEY,
    SKU                 nvarchar(100) NOT NULL,
    Product_Name        nvarchar(100) NOT NULL,
    Product_Category    nvarchar(100) NOT NULL,
    Product_Subcategory nvarchar(100) NOT NULL,
    Brand               nvarchar(100) NOT NULL,
    Unit_Price_USD      decimal(18,2) NOT NULL
);

CREATE TABLE dbo.Dim_Seller (
    Seller_ID      nvarchar(100) NOT NULL PRIMARY KEY,
    Seller_City    nvarchar(100) NOT NULL,
    Seller_Country nvarchar(100) NOT NULL
);

CREATE TABLE dbo.Dim_Time (
    Order_Date    date NOT NULL PRIMARY KEY,
    Order_Year    AS DATEPART(year, Order_Date),
    Order_Quarter AS DATEPART(quarter, Order_Date),
    Order_Month   AS DATEPART(month, Order_Date)
);

CREATE TABLE dbo.Dim_Shipping (
    Shipping_Method        nvarchar(100) NOT NULL PRIMARY KEY,
    Promised_Delivery_Days int           NOT NULL
);

CREATE TABLE dbo.Dim_Payment (
    Payment_Method nvarchar(100) NOT NULL PRIMARY KEY
);

CREATE TABLE dbo.Dim_Channel (
    Marketing_Channel nvarchar(100) NOT NULL,
    Device_Type       nvarchar(100) NOT NULL,
    CONSTRAINT PK_Dim_Channel PRIMARY KEY (Marketing_Channel, Device_Type)
);

CREATE TABLE dbo.Fact_Sales (
    Order_ID                nvarchar(100) NOT NULL PRIMARY KEY,
    Order_Date              date          NOT NULL,
    Order_Time              time(0)       NOT NULL,
    Customer_ID             nvarchar(100) NOT NULL,
    Customer_City           nvarchar(100) NOT NULL,
    Product_ID              nvarchar(100) NOT NULL,
    Seller_ID               nvarchar(100) NOT NULL,
    Shipping_Method         nvarchar(100) NOT NULL,
    Payment_Method          nvarchar(100) NOT NULL,
    Marketing_Channel       nvarchar(100) NOT NULL,
    Device_Type             nvarchar(100) NOT NULL,
    Quantity                int           NOT NULL,
    Gross_Sales_USD         decimal(18,2) NOT NULL,
    Discount_Percentage     decimal(18,2) NOT NULL,
    Discount_Amount_USD     decimal(18,2) NOT NULL,
    Net_Sales_USD           decimal(18,2) NOT NULL,
    Tax_Rate_Percentage     decimal(18,2) NOT NULL,
    Tax_USD                 decimal(18,2) NOT NULL,
    Shipping_Cost_USD       decimal(18,2) NOT NULL,
    Total_Order_Value_USD   decimal(18,2) NOT NULL,
    Order_Profit_USD        decimal(18,2) NOT NULL,
    Profit_Margin_Percentage decimal(18,2) NOT NULL,
    Delivery_Days           int           NOT NULL,
    Is_Late                 bit           NOT NULL,
    Ship_Distance_KM        decimal(18,2) NOT NULL,
    Customer_Rating         decimal(18,2) NOT NULL,
    Order_Status             nvarchar(100) NULL,
    Payment_Status           nvarchar(100) NULL,
    Return_Status            nvarchar(100) NULL,
    Return_Reason            nvarchar(100) NULL,
    Coupon_Code              nvarchar(100) NULL,
    Review_Sentiment         nvarchar(100) NULL,
    Unit_Price_USD           decimal(18,2) NULL
);