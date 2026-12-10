USE OlistDW_SSIS_Rebuild;
GO

SELECT 'dim_location' AS table_name, COUNT_BIG(*) AS loaded_rows, 1000325 AS expected_rows FROM dbo.dim_location UNION ALL
SELECT 'dim_product_category', COUNT_BIG(*), 74 FROM dbo.dim_product_category UNION ALL
SELECT 'dim_product', COUNT_BIG(*), 32951 FROM dbo.dim_product UNION ALL
SELECT 'dim_customer', COUNT_BIG(*), 99441 FROM dbo.dim_customer UNION ALL
SELECT 'dim_seller', COUNT_BIG(*), 3095 FROM dbo.dim_seller UNION ALL
SELECT 'dim_review', COUNT_BIG(*), 98410 FROM dbo.dim_review UNION ALL
SELECT 'fact_order_items', COUNT_BIG(*), 112650 FROM dbo.fact_order_items UNION ALL
SELECT 'fact_order_payment', COUNT_BIG(*), 103886 FROM dbo.fact_order_payment UNION ALL
SELECT 'fact_seller_lead', COUNT_BIG(*), 8000 FROM dbo.fact_seller_lead;

SELECT SUM(price) AS total_price, SUM(freight_value) AS total_freight FROM dbo.fact_order_items;

SELECT is_won, COUNT_BIG(*) AS lead_rows FROM dbo.fact_seller_lead GROUP BY is_won;

SELECT fk.name AS foreign_key, OBJECT_NAME(fk.parent_object_id) AS child_table,
       OBJECT_NAME(fk.referenced_object_id) AS parent_table, fk.is_disabled, fk.is_not_trusted
FROM sys.foreign_keys AS fk
ORDER BY child_table, foreign_key;
