USE EcommerceDW_2024_2026;
GO

-- Số dòng từng bảng so với số kỳ vọng (đếm từ CSV: số giá trị phân biệt của khóa từng Dim).
SELECT 'Dim_Channel' AS table_name, COUNT_BIG(*) AS actual_rows, 18 AS expected_rows FROM dbo.Dim_Channel
UNION ALL SELECT 'Dim_Customer', COUNT_BIG(*), 1000123 FROM dbo.Dim_Customer
UNION ALL SELECT 'Dim_Geography', COUNT_BIG(*), 50 FROM dbo.Dim_Geography
UNION ALL SELECT 'Dim_Payment', COUNT_BIG(*), 5 FROM dbo.Dim_Payment
UNION ALL SELECT 'Dim_Product', COUNT_BIG(*), 4680 FROM dbo.Dim_Product
UNION ALL SELECT 'Dim_Seller', COUNT_BIG(*), 1953 FROM dbo.Dim_Seller
UNION ALL SELECT 'Dim_Shipping', COUNT_BIG(*), 4 FROM dbo.Dim_Shipping
UNION ALL SELECT 'Dim_Time', COUNT_BIG(*), 731 FROM dbo.Dim_Time
UNION ALL SELECT 'Fact_Sales', COUNT_BIG(*), 1000123 FROM dbo.Fact_Sales;

-- Tổng đối chiếu với CSV (tính độc lập bằng pandas):
-- 1000123 đơn, 2997736 sản phẩm, total_price 403285857.00, discount 37481503.34, cost 242339044.12,
-- profit 160946812.88, tax 30255288.66, shipping 12505985.29, 625568 đơn trễ.
SELECT
    COUNT_BIG(*)                       AS fact_rows,
    COUNT_BIG(DISTINCT Order_ID)       AS distinct_orders,
    SUM(CAST(Quantity AS bigint))      AS total_quantity,
    SUM(Total_Price_USD)               AS total_price_usd,
    SUM(Discount_Amount_USD)           AS discount_amount_usd,
    SUM(Cost_USD)                      AS cost_usd,
    SUM(Profit_USD)                    AS profit_usd,
    SUM(Tax_USD)                       AS tax_usd,
    SUM(Shipping_Cost_USD)             AS shipping_cost_usd,
    SUM(CAST(Is_Late AS int))          AS late_orders
FROM dbo.Fact_Sales;

-- Kỳ vọng: 0 (total_price = unit_price * quantity - discount; profit = total_price - cost, sai số tối đa vài cent do làm tròn).
SELECT
    SUM(CASE WHEN ABS(Total_Price_USD - (Unit_Price_USD * Quantity - Discount_Amount_USD)) > 0.011 THEN 1 ELSE 0 END) AS bad_total_price,
    SUM(CASE WHEN ABS(Profit_USD - (Total_Price_USD - Cost_USD)) > 0.011 THEN 1 ELSE 0 END) AS bad_profit
FROM dbo.Fact_Sales;

-- Kỳ vọng: 0 dòng Fact thiếu Dim.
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
    ON ch.Campaign_Source = f.Campaign_Source
   AND ch.Device_Type = f.Device_Type
WHERE g.Customer_City IS NULL
   OR c.Customer_ID IS NULL
   OR p.Product_ID IS NULL
   OR s.Seller_ID IS NULL
   OR t.Order_Date IS NULL
   OR sh.Shipping_Method IS NULL
   OR pm.Payment_Method IS NULL
   OR ch.Campaign_Source IS NULL;

-- Kỳ vọng: 0 khách hàng có thành phố không nằm trong Dim_Geography.
SELECT COUNT_BIG(*) AS customers_missing_geography
FROM dbo.Dim_Customer AS c
LEFT JOIN dbo.Dim_Geography AS g ON g.Customer_City = c.Customer_City
WHERE g.Customer_City IS NULL;
