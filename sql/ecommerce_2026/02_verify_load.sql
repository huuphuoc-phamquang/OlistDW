USE EcommerceDW_2026;
GO

SELECT 'Dim_Channel' AS table_name, COUNT_BIG(*) AS actual_rows, 30 AS expected_rows FROM dbo.Dim_Channel
UNION ALL SELECT 'Dim_Customer', COUNT_BIG(*), 69728 FROM dbo.Dim_Customer
UNION ALL SELECT 'Dim_Geography', COUNT_BIG(*), 208 FROM dbo.Dim_Geography
UNION ALL SELECT 'Dim_Payment', COUNT_BIG(*), 8 FROM dbo.Dim_Payment
UNION ALL SELECT 'Dim_Product', COUNT_BIG(*), 10000 FROM dbo.Dim_Product
UNION ALL SELECT 'Dim_Seller', COUNT_BIG(*), 1917 FROM dbo.Dim_Seller
UNION ALL SELECT 'Dim_Shipping', COUNT_BIG(*), 5 FROM dbo.Dim_Shipping
UNION ALL SELECT 'Dim_Time', COUNT_BIG(*), 352 FROM dbo.Dim_Time
UNION ALL SELECT 'Fact_Sales', COUNT_BIG(*), 200000 FROM dbo.Fact_Sales;

-- CSV totals: 200000 orders, 419942 units, 105739089.34 USD.
SELECT
    COUNT_BIG(*) AS fact_rows,
    COUNT_BIG(DISTINCT Order_ID) AS distinct_orders,
    SUM(CAST(Quantity AS bigint)) AS total_quantity,
    SUM(Net_Sales_USD) AS net_sales_usd
FROM dbo.Fact_Sales;

-- Expected result: 0.
SELECT COUNT_BIG(*) AS fact_rows_missing_dimension
FROM dbo.Fact_Sales AS f
LEFT JOIN dbo.Dim_Geography AS g ON g.Customer_City = f.Customer_City
LEFT JOIN dbo.Dim_Customer AS c ON c.Customer_ID = f.Customer_ID
LEFT JOIN dbo.Dim_Product AS p ON p.Product_ID = f.Product_ID
LEFT JOIN dbo.Dim_Seller AS s ON s.Seller_ID = f.Seller_ID
LEFT JOIN dbo.Dim_Time AS t ON t.Order_Date = f.Order_Date
LEFT JOIN dbo.Dim_Shipping AS sh ON sh.Shipping_Method = f.Shipping_Method
LEFT JOIN dbo.Dim_Payment AS pm ON pm.Payment_Method = f.Payment_Method
LEFT JOIN dbo.Dim_Channel AS ch
    ON ch.Marketing_Channel = f.Marketing_Channel
   AND ch.Device_Type = f.Device_Type
WHERE g.Customer_City IS NULL
   OR c.Customer_ID IS NULL
   OR p.Product_ID IS NULL
   OR s.Seller_ID IS NULL
   OR t.Order_Date IS NULL
   OR sh.Shipping_Method IS NULL
   OR pm.Payment_Method IS NULL
   OR ch.Marketing_Channel IS NULL;
