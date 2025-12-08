-- Create schema for reference tables
CREATE SCHEMA IF NOT EXISTS ref;

------------------------------------------------------------
-- 1. Product Items Reference Table
------------------------------------------------------------
CREATE TABLE IF NOT EXISTS ref.items (
    raw_item VARCHAR(100) PRIMARY KEY,
    clean_item VARCHAR(50) NOT NULL,
    category VARCHAR(30) DEFAULT 'General'
);

INSERT INTO ref.items (raw_item, clean_item, category) VALUES
    ('Coffee', 'Coffee', 'Beverage'),
    ('COFFEE', 'Coffee', 'Beverage'),
    ('Cake', 'Cake', 'Dessert'),
    ('Cookie', 'Cookie', 'Snack'),
    ('Sandwich', 'Sandwich', 'Food'),
    ('Salad', 'Salad', 'Food'),
    ('Smoothie', 'Smoothie', 'Beverage'),
    ('Juice', 'Juice', 'Beverage'),
    ('Tea', 'Tea', 'Beverage'),
    ('UNKNOWN', 'Unknown', 'Other'),
    ('ERROR', 'Unknown', 'Other')
ON CONFLICT (raw_item) DO NOTHING;

------------------------------------------------------------
-- 2. Payment Methods Reference Table
------------------------------------------------------------
CREATE TABLE IF NOT EXISTS ref.payment_methods (
    raw_method VARCHAR(100) PRIMARY KEY,
    clean_method VARCHAR(50) NOT NULL,
    method_type VARCHAR(20) DEFAULT 'Card'
);

INSERT INTO ref.payment_methods (raw_method, clean_method, method_type) VALUES
    ('Credit Card', 'Credit Card', 'Card'),
    ('Cash', 'Cash', 'Cash'),
    ('Digital Wallet', 'Digital Wallet', 'Digital'),
    ('ERROR', 'Unknown', 'Other'),
    ('UNKNOWN', 'Unknown', 'Other')
ON CONFLICT (raw_method) DO NOTHING;

------------------------------------------------------------
-- 3. Locations Reference Table
------------------------------------------------------------
CREATE TABLE IF NOT EXISTS ref.locations (
    raw_location VARCHAR(100) PRIMARY KEY,
    clean_location VARCHAR(50) NOT NULL,
    channel_type VARCHAR(30) DEFAULT 'Retail'
);

INSERT INTO ref.locations (raw_location, clean_location, channel_type) VALUES
    ('In-store', 'In-store', 'Retail'),
    ('Takeaway', 'Takeaway', 'Retail'),
    ('ERROR', 'Unknown', 'Other'),
    ('UNKNOWN', 'Unknown', 'Other')
ON CONFLICT (raw_location) DO NOTHING;

------------------------------------------------------------
-- 4. Transaction Status Reference Table
------------------------------------------------------------
CREATE TABLE IF NOT EXISTS ref.transaction_status (
    raw_status VARCHAR(50) PRIMARY KEY,
    clean_status VARCHAR(30) NOT NULL,
    description TEXT
);

INSERT INTO ref.transaction_status (raw_status, clean_status, description) VALUES
    ('SUCCESS', 'Success', 'Transaction completed successfully'),
    ('FAILED', 'Failed', 'Transaction failed'),
    ('PENDING', 'Pending', 'Transaction awaiting confirmation'),
    ('ERROR', 'Unknown', 'System error recorded'),
    ('UNKNOWN', 'Unknown', 'Unclassified status')
ON CONFLICT (raw_status) DO NOTHING;

------------------------------------------------------------
-- 5. Discounts Reference Table
------------------------------------------------------------
CREATE TABLE IF NOT EXISTS ref.discounts (
    raw_discount VARCHAR(50) PRIMARY KEY,
    clean_discount VARCHAR(30) NOT NULL,
    discount_type VARCHAR(30)
);

INSERT INTO ref.discounts (raw_discount, clean_discount, discount_type) VALUES
    ('10%', '10%', 'Percentage'),
    ('0.1', '10%', 'Percentage'),
    ('R5 off', '5 Rand Off', 'Fixed Amount'),
    ('NONE', 'No Discount', 'None'),
    ('UNKNOWN', 'Unknown', 'Other'),
    ('ERROR', 'Unknown', 'Other')
ON CONFLICT (raw_discount) DO NOTHING;

------------------------------------------------------------
-- Verification: Count rows in each reference table
------------------------------------------------------------
SELECT 'Items' AS table_name, COUNT(*) AS row_count FROM ref.items
UNION ALL
SELECT 'Payment Methods', COUNT(*) FROM ref.payment_methods
UNION ALL
SELECT 'Locations', COUNT(*) FROM ref.locations
UNION ALL
SELECT 'Transaction Status', COUNT(*) FROM ref.transaction_status
UNION ALL
SELECT 'Discounts', COUNT(*) FROM ref.discounts;
