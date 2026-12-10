IF DB_NAME() <> N'OlistDW_SSIS_Rebuild'
    THROW 50001, 'Select OlistDW_SSIS_Rebuild in the SSIS connection manager.', 1;

SET XACT_ABORT ON;
BEGIN TRANSACTION;

IF OBJECT_ID(N'dbo.FK_dim_product_category', N'F') IS NULL
    ALTER TABLE dbo.dim_product WITH CHECK ADD CONSTRAINT FK_dim_product_category
        FOREIGN KEY (product_category_name) REFERENCES dbo.dim_product_category(product_category_name);
IF OBJECT_ID(N'dbo.FK_dim_customer_location', N'F') IS NULL
    ALTER TABLE dbo.dim_customer WITH CHECK ADD CONSTRAINT FK_dim_customer_location
        FOREIGN KEY (location_id) REFERENCES dbo.dim_location(location_id);
IF OBJECT_ID(N'dbo.FK_dim_seller_location', N'F') IS NULL
    ALTER TABLE dbo.dim_seller WITH CHECK ADD CONSTRAINT FK_dim_seller_location
        FOREIGN KEY (location_id) REFERENCES dbo.dim_location(location_id);
IF OBJECT_ID(N'dbo.FK_fact_order_items_customer', N'F') IS NULL
    ALTER TABLE dbo.fact_order_items WITH CHECK ADD CONSTRAINT FK_fact_order_items_customer
        FOREIGN KEY (customer_id) REFERENCES dbo.dim_customer(customer_id);
IF OBJECT_ID(N'dbo.FK_fact_order_items_seller', N'F') IS NULL
    ALTER TABLE dbo.fact_order_items WITH CHECK ADD CONSTRAINT FK_fact_order_items_seller
        FOREIGN KEY (seller_id) REFERENCES dbo.dim_seller(seller_id);
IF OBJECT_ID(N'dbo.FK_fact_order_items_product', N'F') IS NULL
    ALTER TABLE dbo.fact_order_items WITH CHECK ADD CONSTRAINT FK_fact_order_items_product
        FOREIGN KEY (product_id) REFERENCES dbo.dim_product(product_id);

COMMIT TRANSACTION;
