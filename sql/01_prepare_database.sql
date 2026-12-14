IF DB_ID(N'EcommerceDW_2024_2026') IS NULL
    CREATE DATABASE EcommerceDW_2024_2026;
GO

USE EcommerceDW_2024_2026;
GO

-- Dim_Geography: thành phố của khách hàng, kèm quốc gia (bộ dữ liệu không có cột châu lục hay vùng).
CREATE TABLE dbo.Dim_Geography (
    Customer_City    nvarchar(100) NOT NULL PRIMARY KEY,
    Customer_Country nvarchar(100) NOT NULL
);

CREATE TABLE dbo.Dim_Customer (
    Customer_ID      nvarchar(100) NOT NULL PRIMARY KEY,
    Customer_Name    nvarchar(100) NOT NULL,
    Customer_Age     int           NOT NULL,
    Customer_Gender  nvarchar(100) NOT NULL,
    Customer_Segment nvarchar(100) NOT NULL,
    Customer_City    nvarchar(100) NOT NULL
);

-- Dim_Product không có giá: unit_price_usd thay đổi theo từng đơn nên nằm ở Fact_Sales.
CREATE TABLE dbo.Dim_Product (
    Product_ID          nvarchar(100) NOT NULL PRIMARY KEY,
    Product_Name        nvarchar(100) NOT NULL,
    Product_Category    nvarchar(100) NOT NULL,
    Product_Subcategory nvarchar(100) NOT NULL,
    Brand               nvarchar(100) NOT NULL
);

-- Dữ liệu seller là mô phỏng (xem README, mục Nguồn dữ liệu).
CREATE TABLE dbo.Dim_Seller (
    Seller_ID      nvarchar(100) NOT NULL PRIMARY KEY,
    Seller_City    nvarchar(100) NOT NULL,
    Seller_Country nvarchar(100) NOT NULL
);

-- Năm, quý, tháng và hai cột tên hiển thị được SQL Server tính từ Order_Date.
CREATE TABLE dbo.Dim_Time (
    Order_Date         date NOT NULL PRIMARY KEY,
    Order_Year         AS DATEPART(year, Order_Date),
    Order_Quarter      AS DATEPART(quarter, Order_Date),
    Order_Month        AS DATEPART(month, Order_Date),
    Order_Quarter_Name AS (CONVERT(nvarchar(4), DATEPART(year, Order_Date)) + N' Q' + CONVERT(nvarchar(1), DATEPART(quarter, Order_Date))),
    Order_Month_Name   AS CONVERT(nvarchar(7), Order_Date, 126)
);

CREATE TABLE dbo.Dim_Shipping (
    Shipping_Method        nvarchar(100) NOT NULL PRIMARY KEY,
    Promised_Delivery_Days int           NOT NULL
);

CREATE TABLE dbo.Dim_Payment (
    Payment_Method nvarchar(100) NOT NULL PRIMARY KEY
);

CREATE TABLE dbo.Dim_Channel (
    Campaign_Source nvarchar(100) NOT NULL,
    Device_Type     nvarchar(100) NOT NULL,
    CONSTRAINT PK_Dim_Channel PRIMARY KEY (Campaign_Source, Device_Type)
);

CREATE TABLE dbo.Fact_Sales (
    Order_ID                 nvarchar(100) NOT NULL PRIMARY KEY,
    Order_Date               date          NOT NULL,
    Order_Time               time(0)       NOT NULL,
    Customer_ID              nvarchar(100) NOT NULL,
    Customer_City            nvarchar(100) NOT NULL,
    Product_ID               nvarchar(100) NOT NULL,
    Seller_ID                nvarchar(100) NOT NULL,
    Shipping_Method          nvarchar(100) NOT NULL,
    Payment_Method           nvarchar(100) NOT NULL,
    Campaign_Source          nvarchar(100) NOT NULL,
    Device_Type              nvarchar(100) NOT NULL,
    -- Thuộc tính suy biến (degenerate)
    Order_Status             nvarchar(100) NOT NULL,
    Payment_Status           nvarchar(100) NOT NULL,
    Delivery_Status          nvarchar(100) NOT NULL,
    Return_Reason            nvarchar(100) NOT NULL,
    Review_Sentiment         nvarchar(100) NOT NULL,
    Order_Priority           nvarchar(100) NOT NULL,
    Traffic_Source           nvarchar(100) NOT NULL,
    Warehouse_Location       nvarchar(100) NOT NULL,
    Coupon_Used              nvarchar(100) NOT NULL,
    Installment_Plan         nvarchar(100) NOT NULL,
    Is_Weekend               nvarchar(100) NOT NULL,
    Abandoned_Cart_Before    nvarchar(100) NOT NULL,
    Support_Ticket_Created   nvarchar(100) NOT NULL,
    -- Độ đo
    Quantity                 int           NOT NULL,
    Unit_Price_USD           decimal(18,2) NOT NULL,
    Discount_Percent         decimal(18,2) NOT NULL,
    Discount_Amount_USD      decimal(18,2) NOT NULL,
    Total_Price_USD          decimal(18,2) NOT NULL,
    Cost_USD                 decimal(18,2) NOT NULL,
    Profit_USD               decimal(18,2) NOT NULL,
    Tax_USD                  decimal(18,2) NOT NULL,
    Shipping_Cost_USD        decimal(18,2) NOT NULL,
    Profit_Margin_Percent    decimal(18,2) NOT NULL,
    Delivery_Days            int           NOT NULL,
    Rating                   decimal(18,2) NOT NULL,
    Is_Late                  bit           NOT NULL,
    Ship_Distance_KM         decimal(18,2) NOT NULL,
    Session_Duration_Minutes decimal(18,2) NOT NULL,
    Pages_Visited            int           NOT NULL,
    Fraud_Risk_Score         decimal(18,2) NOT NULL
);
