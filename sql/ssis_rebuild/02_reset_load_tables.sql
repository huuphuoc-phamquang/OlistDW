IF DB_NAME() <> N'OlistDW_SSIS_Rebuild'
    THROW 50001, 'Select OlistDW_SSIS_Rebuild in the SSIS connection manager.', 1;

SET XACT_ABORT ON;
BEGIN TRANSACTION;

-- The load phase can write DIM branches in parallel. Validate their relationships after the load.
ALTER TABLE dbo.fact_order_items DROP CONSTRAINT IF EXISTS
    FK_fact_order_items_customer, FK_fact_order_items_seller, FK_fact_order_items_product;
ALTER TABLE dbo.dim_product DROP CONSTRAINT IF EXISTS FK_dim_product_category;
ALTER TABLE dbo.dim_customer DROP CONSTRAINT IF EXISTS FK_dim_customer_location;
ALTER TABLE dbo.dim_seller DROP CONSTRAINT IF EXISTS FK_dim_seller_location;

DELETE FROM dbo.fact_order_items;
DELETE FROM dbo.fact_order_payment;
DELETE FROM dbo.fact_seller_lead;
DELETE FROM dbo.dim_product;
DELETE FROM dbo.dim_product_category;
DELETE FROM dbo.dim_customer;
DELETE FROM dbo.dim_seller;
DELETE FROM dbo.dim_location;
DELETE FROM dbo.dim_review;

DELETE FROM dbo.stg_product_category;
DELETE FROM dbo.stg_category_translation;
DELETE FROM dbo.stg_orders;
DELETE FROM dbo.stg_order_items;
DELETE FROM dbo.stg_leads_qualified;
DELETE FROM dbo.stg_leads_closed;

COMMIT TRANSACTION;
