IF DB_ID(N'OlistDW_SSIS_Rebuild') IS NULL
    CREATE DATABASE OlistDW_SSIS_Rebuild;
GO
USE OlistDW_SSIS_Rebuild;
GO

IF OBJECT_ID(N'dbo.dim_location', N'U') IS NOT NULL
    THROW 50000, 'The rebuild tables already exist. Use the SSIS reset task to reload them.', 1;

SET XACT_ABORT ON;
BEGIN TRANSACTION;

CREATE TABLE dbo.dim_location (
    location_id INT NOT NULL CONSTRAINT PK_dim_location PRIMARY KEY,
    geolocation_zip_code_prefix NVARCHAR(255), geolocation_lat NVARCHAR(255),
    geolocation_lng NVARCHAR(255), geolocation_city NVARCHAR(255), geolocation_state NVARCHAR(255));
CREATE TABLE dbo.dim_product_category (
    product_category_name NVARCHAR(255) NOT NULL PRIMARY KEY,
    product_category_name_english NVARCHAR(255));
CREATE TABLE dbo.dim_product (
    product_id NVARCHAR(255) NOT NULL PRIMARY KEY, product_category_name NVARCHAR(255),
    product_name_lenght INT, product_description_lenght INT, product_photos_qty INT,
    product_weight_g FLOAT, product_length_cm FLOAT, product_height_cm FLOAT, product_width_cm FLOAT);
CREATE TABLE dbo.dim_customer (
    customer_id NVARCHAR(255) NOT NULL PRIMARY KEY, customer_unique_id NVARCHAR(255), location_id INT);
CREATE TABLE dbo.dim_seller (
    seller_id NVARCHAR(255) NOT NULL PRIMARY KEY, location_id INT);
CREATE TABLE dbo.dim_review (
    review_id NVARCHAR(255) NOT NULL PRIMARY KEY, order_id NVARCHAR(255), review_score INT,
    review_comment_title NVARCHAR(255), review_comment_message NVARCHAR(1000),
    review_creation_date DATETIME, review_answer_timestamp DATETIME);
CREATE TABLE dbo.fact_order_items (
    order_id NVARCHAR(255) NOT NULL, order_item_id INT NOT NULL, customer_id NVARCHAR(255),
    seller_id NVARCHAR(255), product_id NVARCHAR(255), price MONEY, freight_value MONEY,
    order_status NVARCHAR(50), order_purchase_timestamp DATETIME,
    order_delivered_customer_date DATETIME, order_estimated_delivery_date DATETIME,
    CONSTRAINT PK_fact_order_items PRIMARY KEY (order_id, order_item_id));
CREATE TABLE dbo.fact_order_payment (
    order_id NVARCHAR(255) NOT NULL, payment_sequential INT NOT NULL, payment_type NVARCHAR(50),
    payment_installments INT, payment_value MONEY,
    CONSTRAINT PK_fact_order_payment PRIMARY KEY (order_id, payment_sequential));
CREATE TABLE dbo.fact_seller_lead (
    mql_id NVARCHAR(255) NOT NULL, first_contact_date DATETIME, landing_page_id NVARCHAR(255),
    origin NVARCHAR(255), seller_id NVARCHAR(255), sdr_id NVARCHAR(255), sr_id NVARCHAR(255),
    won_date DATETIME, business_segment NVARCHAR(250), lead_type NVARCHAR(250),
    lead_behaviour_profile NVARCHAR(250), has_company NVARCHAR(250), has_gtin NVARCHAR(250),
    average_stock NVARCHAR(20), business_type NVARCHAR(255),
    declared_product_catalog_size FLOAT, declared_monthly_revenue FLOAT, is_won BIT,
    CONSTRAINT PK_fact_seller_lead PRIMARY KEY (mql_id));

CREATE TABLE dbo.stg_product_category (
    product_category_name NVARCHAR(255) NOT NULL PRIMARY KEY);
CREATE TABLE dbo.stg_category_translation (
    product_category_name NVARCHAR(255) NOT NULL PRIMARY KEY,
    product_category_name_english NVARCHAR(255));
CREATE TABLE dbo.stg_orders (
    order_id NVARCHAR(32) NOT NULL PRIMARY KEY, customer_id NVARCHAR(32),
    order_status NVARCHAR(50), order_purchase_timestamp DATETIME,
    order_delivered_customer_date DATETIME, order_estimated_delivery_date DATETIME);
CREATE TABLE dbo.stg_order_items (
    order_id NVARCHAR(32) NOT NULL, order_item_id INT NOT NULL, product_id NVARCHAR(32),
    seller_id NVARCHAR(32), price MONEY, freight_value MONEY,
    CONSTRAINT PK_stg_order_items PRIMARY KEY (order_id, order_item_id));
CREATE TABLE dbo.stg_leads_qualified (
    mql_id NVARCHAR(32) NOT NULL PRIMARY KEY, first_contact_date DATETIME,
    landing_page_id NVARCHAR(32), origin NVARCHAR(255));
CREATE TABLE dbo.stg_leads_closed (
    mql_id NVARCHAR(32) NOT NULL PRIMARY KEY, seller_id NVARCHAR(32), sdr_id NVARCHAR(32),
    sr_id NVARCHAR(32), won_date DATETIME, business_segment NVARCHAR(250), lead_type NVARCHAR(250),
    lead_behaviour_profile NVARCHAR(250), has_company NVARCHAR(250), has_gtin NVARCHAR(250),
    average_stock NVARCHAR(20), business_type NVARCHAR(255),
    declared_product_catalog_size FLOAT, declared_monthly_revenue FLOAT);

COMMIT TRANSACTION;
