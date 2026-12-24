-- =====================================================================
-- 00_load_data.sql  (MySQL 8 / MySQL Workbench version)
-- Creates a database called olist and loads the 3 CSV files into it.
--
-- BEFORE RUNNING (one time):
-- 1. Run this line on its own to see which folder MySQL can read files from:
--        SHOW VARIABLES LIKE 'secure_file_priv';
--    On Windows it is usually:  C:\ProgramData\MySQL\MySQL Server 8.0\Uploads\
--    (ProgramData is a hidden folder: type the path in the File Explorer bar.)
-- 2. Copy these 3 files from files\data\raw\ into that Uploads folder:
--        olist_orders_dataset.csv
--        olist_order_reviews_dataset.csv
--        olist_customers_dataset.csv
-- 3. If your Uploads path is different, change the 3 paths below.
--    Use forward slashes / in the path, even on Windows.
--
-- Then run the whole script with the lightning bolt button (Ctrl+Shift+Enter).
-- =====================================================================

CREATE DATABASE IF NOT EXISTS olist;
USE olist;

-- ---------------------------------------------------------------------
-- Table 1: orders (one row per order)
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS orders;
CREATE TABLE orders (
    order_id                       VARCHAR(32) PRIMARY KEY,
    customer_id                    VARCHAR(32),
    order_status                   VARCHAR(20),
    order_purchase_timestamp       DATETIME,
    order_approved_at              DATETIME NULL,
    order_delivered_carrier_date   DATETIME NULL,
    order_delivered_customer_date  DATETIME NULL,
    order_estimated_delivery_date  DATETIME NULL
);

-- The file has empty values for missing dates. We read every column into
-- a @variable first, then NULLIF(@x, '') turns empty text into NULL.
LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/olist_orders_dataset.csv'
INTO TABLE orders
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY ''   -- the files use "" for quotes, not backslashes
LINES TERMINATED BY '\n'
IGNORE 1 LINES                                   -- skip the header row
(order_id, customer_id, order_status, @purchase, @approved, @carrier, @delivered, @estimated)
SET order_purchase_timestamp      = NULLIF(@purchase, ''),
    order_approved_at             = NULLIF(@approved, ''),
    order_delivered_carrier_date  = NULLIF(@carrier, ''),
    order_delivered_customer_date = NULLIF(@delivered, ''),
    order_estimated_delivery_date = NULLIF(TRIM(@estimated), '');

-- ---------------------------------------------------------------------
-- Table 2: reviews (some orders have more than one review)
-- This file uses Windows line endings, so the lines end with '\r\n'.
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS order_reviews;
CREATE TABLE order_reviews (
    review_id                VARCHAR(32),
    order_id                 VARCHAR(32),
    review_score             TINYINT,
    review_comment_title     VARCHAR(255) NULL,
    review_comment_message   TEXT NULL,
    review_creation_date     DATETIME,
    review_answer_timestamp  DATETIME
) CHARACTER SET utf8mb4;

LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/olist_order_reviews_dataset.csv'
INTO TABLE order_reviews
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY ''   -- the files use "" for quotes, not backslashes
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES
(review_id, order_id, review_score, @title, @message, review_creation_date, review_answer_timestamp)
SET review_comment_title   = NULLIF(@title, ''),
    review_comment_message = NULLIF(@message, '');

-- ---------------------------------------------------------------------
-- Table 3: customers (gives us the customer's state)
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS customers;
CREATE TABLE customers (
    customer_id               VARCHAR(32) PRIMARY KEY,
    customer_unique_id        VARCHAR(32),
    customer_zip_code_prefix  VARCHAR(10),
    customer_city             VARCHAR(100),
    customer_state            CHAR(2)
) CHARACTER SET utf8mb4;

LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/olist_customers_dataset.csv'
INTO TABLE customers
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY ''   -- the files use "" for quotes, not backslashes
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

-- ---------------------------------------------------------------------
-- Check: you should see 99441 orders, 99224 reviews, 99441 customers
-- ---------------------------------------------------------------------
SELECT 'orders' AS table_name, COUNT(*) AS row_count FROM orders
UNION ALL SELECT 'order_reviews', COUNT(*) FROM order_reviews
UNION ALL SELECT 'customers', COUNT(*) FROM customers;
