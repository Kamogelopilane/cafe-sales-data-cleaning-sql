-- ==========================================================
-- Café Sales Project: Staging Table Script
-- ==========================================================

-- 1. Create schema (optional, if you want a dedicated schema)
CREATE SCHEMA IF NOT EXISTS cafe_sales;

-- 2. Create staging table
--    All columns are defined as TEXT to allow messy raw data
--    from CSV to be imported safely.
CREATE TABLE IF NOT EXISTS cafe_sales.cafe_sales_staging (
    transaction_id   TEXT,
    item             TEXT,
    quantity         TEXT,
    price_per_unit   TEXT,
    total_spent      TEXT,
    payment_method   TEXT,
    location         TEXT,
    transaction_date TEXT
);

-- 3. Import CSV file into staging table
--    Adjust the file path and delimiter as needed.
--    Example using COPY (requires correct permissions):
-- COPY cafe_sales.cafe_sales_staging
-- FROM '/path/to/cafe_sales.csv'
-- DELIMITER ','
-- CSV HEADER;

-- 4. Verify import: preview first 10 rows
SELECT * 
FROM cafe_sales.cafe_sales_staging
LIMIT 10;

-- 5. Verify row count
SELECT COUNT(*) AS staging_row_count
FROM cafe_sales.cafe_sales_staging;
