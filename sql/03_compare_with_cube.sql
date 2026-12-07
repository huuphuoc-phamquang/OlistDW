-- BUOC 4: doi chieu so lieu giua OlistDW va 10 truy van MDX chinh thuc trong ssas/mdx/06_final_10_mdx_queries.mdx
-- (chay sau khi cube [Olist DW] da deploy va process).
USE OlistDW;
GO

-- 0. Tong hop toan cuc (khop ssas/mdx/02_compare_with_sql.mdx):
--    revenue = 13591643.70 | freight = 2251909.54 | items = 112650
SELECT SUM(price) AS revenue, SUM(freight_value) AS freight, COUNT(*) AS items
FROM dbo.fact_order_items;

-- Q1 [Roll-up]: Doanh thu, phi van chuyen va san luong theo nam dat hang
--    2016: 49785.92 / 7397.29 / 370 | 2017: 6155806.98 / 986865.45 / 50864 | 2018: 7386050.80 / 1257646.80 / 61416
SELECT YEAR(order_purchase_timestamp) AS order_year,
       SUM(price) AS revenue,
       SUM(freight_value) AS freight,
       COUNT(*) AS items
FROM dbo.fact_order_items
GROUP BY YEAR(order_purchase_timestamp)
ORDER BY order_year;

-- Q2 [Roll-up]: Top 10 nganh hang (Product Category) theo doanh thu
--    Top 3: beleza_saude 1258681.34 (9670), relogios_presentes 1205005.68 (5991), cama_mesa_banho 1036988.68 (11115)
SELECT TOP 10 p.product_category_name, SUM(f.price) AS revenue, COUNT(*) AS items
FROM dbo.fact_order_items f
LEFT JOIN dbo.dim_product p ON p.product_id = f.product_id
GROUP BY p.product_category_name
ORDER BY revenue DESC;

-- Q5 [Slice]: Nganh beleza_saude, Top 5 bang khach hang
--    SP 462305.22 / 57341.58 / 4204 | MG 157558.30 / 21053.80 / 1086 | RJ 145298.62 / 19340.92 / 1064
SELECT TOP 5 l.geolocation_state,
       SUM(f.price) AS revenue,
       SUM(f.freight_value) AS freight,
       COUNT(*) AS items
FROM dbo.fact_order_items f
JOIN dbo.dim_customer c ON c.customer_id = f.customer_id
JOIN dbo.dim_location l ON l.location_id = c.location_id
JOIN dbo.dim_product  p ON p.product_id  = f.product_id
WHERE p.product_category_name = 'beleza_saude'
GROUP BY l.geolocation_state
ORDER BY revenue DESC;

-- Q6 [Dice]: So sanh credit_card va boleto tai 3 bang SP, RJ, MG
--    SP: credit_card 4625784.80 / boleto 1071968.52 | RJ: 1719332.62 / 326296.49 | MG: 1460905.12 / 338448.17
SELECT l.geolocation_state,
       SUM(CASE WHEN p.payment_type = 'credit_card' THEN p.payment_value ELSE 0 END) AS credit_card,
       SUM(CASE WHEN p.payment_type = 'boleto'      THEN p.payment_value ELSE 0 END) AS boleto
FROM dbo.fact_order_payment p
JOIN (SELECT DISTINCT order_id, customer_id FROM dbo.fact_order_items) o ON o.order_id = p.order_id
JOIN dbo.dim_customer c ON c.customer_id = o.customer_id
JOIN dbo.dim_location l ON l.location_id = c.location_id
WHERE l.geolocation_state IN ('SP', 'RJ', 'MG')
  AND p.payment_type IN ('credit_card', 'boleto')
GROUP BY l.geolocation_state
ORDER BY credit_card DESC;

-- Q7 & Q8 [Pivot & Roll-up]: So lead va won leads theo kenh tiep thi va nam lien he
--    Tong: 8000 leads / 842 won | organic_search: 2296 / 271 (11.80%), paid_search: 1586 / 195 (12.30%)
SELECT origin,
       COUNT(*) AS lead_count,
       SUM(CAST(is_won AS INT)) AS won_leads,
       CAST(SUM(CAST(is_won AS FLOAT)) / NULLIF(COUNT(*), 0) AS DECIMAL(6,4)) AS won_rate
FROM dbo.fact_seller_lead
GROUP BY origin
ORDER BY lead_count DESC;

SELECT YEAR(first_contact_date) AS contact_year, origin, COUNT(*) AS lead_count
FROM dbo.fact_seller_lead
GROUP BY YEAR(first_contact_date), origin
ORDER BY contact_year, lead_count DESC;

-- Q10 [Pareto ABC & Conformed Dimension Dim Location]: Doanh thu, phi ship va thanh toan theo bang
--    SP: Price 5202955.05 | Freight Ratio 13.81% | Payment Value 5922248.07
WITH order_by_state AS (
    SELECT l.geolocation_state,
           SUM(f.price) AS price,
           SUM(f.freight_value) AS freight
    FROM dbo.fact_order_items f
    JOIN dbo.dim_customer c ON c.customer_id = f.customer_id
    JOIN dbo.dim_location l ON l.location_id = c.location_id
    GROUP BY l.geolocation_state
),
pay_by_state AS (
    SELECT l.geolocation_state,
           SUM(p.payment_value) AS payment_value
    FROM dbo.fact_order_payment p
    JOIN (SELECT DISTINCT order_id, customer_id FROM dbo.fact_order_items) o ON o.order_id = p.order_id
    JOIN dbo.dim_customer c ON c.customer_id = o.customer_id
    JOIN dbo.dim_location l ON l.location_id = c.location_id
    GROUP BY l.geolocation_state
)
SELECT o.geolocation_state,
       o.price,
       CAST(o.freight / NULLIF(o.price, 0) AS DECIMAL(6,4)) AS freight_ratio,
       p.payment_value,
       p.payment_value - (o.price + o.freight) AS payment_vs_order_gap
FROM order_by_state o
LEFT JOIN pay_by_state p ON p.geolocation_state = o.geolocation_state
ORDER BY o.price DESC;
GO
