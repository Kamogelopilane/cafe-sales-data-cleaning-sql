-- 1.Create raw table matching CSV structure

CREATE TABLE raw_cafe_sales (
    "Transaction ID"  text   PRIMARY KEY,
    "Item"             text,
    "Quantity"         text,
    "Price Per Unit"   text,
    "Total Spent"      text,
    "Payment Method"   text,
    "Location"         text,
    "Transaction Date" Text
);


-- 2.csv imported via import option on postgres had an issue importing the file due to empty cells or incorrect data types so I changed the table data types to text so I can import the file successfully 


-- 3.checking if all the data has been imported successfully 

SELECT COUNT(*) as total_rows FROM raw_cafe_sales;
-- Expected: 10000 rows

--4.Data exploration

-- Show first 20 rows with all issues visible
SELECT * FROM raw_cafe_sales LIMIT 20;




-- Data Quality Summary for raw_cafe_sales
SELECT 
    'Data Quality Issues Summary' AS category,
    COUNT(*) AS issue_count,
    'See details below' AS notes
FROM raw_cafe_sales

UNION ALL

-- Issue #1: Duplicate Transaction IDs
SELECT 
    'Duplicate Transaction IDs' AS category,
    COUNT(*) - COUNT(DISTINCT "Transaction ID") AS issue_count,
    CONCAT('Duplicates: ', STRING_AGG(DISTINCT "Transaction ID", ', ')) AS notes
FROM raw_cafe_sales
WHERE "Transaction ID" IS NOT NULL AND TRIM("Transaction ID") <> '' AND "Transaction ID" != 'NULL'

UNION ALL

-- Issue #2: Invalid or missing Transaction IDs
SELECT 
    'Invalid/missing Transaction ID' AS category,
    COUNT(*) AS issue_count,
    'Rows without valid identifier' AS notes
FROM raw_cafe_sales
WHERE "Transaction ID" IS NULL OR TRIM("Transaction ID") = '' OR "Transaction ID" = 'NULL'

UNION ALL

-- Issue #3: Multiple Payment Method variations
SELECT 
    'Payment Method variations' AS category,
    COUNT(DISTINCT "Payment Method") AS issue_count,
    CONCAT(COUNT(DISTINCT "Payment Method"), ' unique values found') AS notes
FROM raw_cafe_sales

UNION ALL

-- Issue #4: Invalid Transaction Dates (text-based check)
SELECT 
    'Invalid Transaction Dates' AS category,
    COUNT(*) AS issue_count,
    'Rows with NULL, empty, ERROR, or UNKNOWN dates' AS notes
FROM raw_cafe_sales
WHERE "Transaction Date" IS NULL 
   OR TRIM("Transaction Date") = '' 
   OR "Transaction Date" ILIKE 'ERROR' 
   OR "Transaction Date" ILIKE 'UNKNOWN'

UNION ALL

-- Issue #5: Numeric field issues (text validation)
SELECT 
    'Numeric field issues' AS category,
    qty_blank + qty_invalid + price_blank + price_invalid + total_blank + total_invalid AS issue_count,
    CONCAT(
        'Qty blank: ', qty_blank, ', Qty invalid: ', qty_invalid, '; ',
        'Price blank: ', price_blank, ', Price invalid: ', price_invalid, '; ',
        'Total blank: ', total_blank, ', Total invalid: ', total_invalid
    ) AS notes
FROM (
    SELECT  
        COUNT(*) FILTER (WHERE "Quantity" IS NULL OR TRIM("Quantity") = '') AS qty_blank,
        COUNT(*) FILTER (WHERE "Quantity" IS NOT NULL AND "Quantity" !~ '^[0-9]+$') AS qty_invalid,

        COUNT(*) FILTER (WHERE "Price Per Unit" IS NULL OR TRIM("Price Per Unit") = '') AS price_blank,
        COUNT(*) FILTER (WHERE "Price Per Unit" IS NOT NULL AND "Price Per Unit" !~ '^[0-9]+(\.[0-9]+)?$') AS price_invalid,

        COUNT(*) FILTER (WHERE "Total Spent" IS NULL OR TRIM("Total Spent") = '') AS total_blank,
        COUNT(*) FILTER (WHERE "Total Spent" IS NOT NULL AND "Total Spent" !~ '^[0-9]+(\.[0-9]+)?$') AS total_invalid
    FROM raw_cafe_sales
) AS numeric_issues

UNION ALL

-- Issue #6: Missing/Invalid Item Names
SELECT 
    'Missing/Invalid Item Names' AS category,
    COUNT(*) AS issue_count,
    'Rows with NULL, empty, ERROR, or UNKNOWN item names' AS notes
FROM raw_cafe_sales
WHERE "Item" IS NULL 
   OR TRIM("Item") = '' 
   OR "Item" ILIKE 'ERROR' 
   OR "Item" ILIKE 'UNKNOWN'

UNION ALL

-- Issue #7: Item casing inconsistencies
SELECT 
    'Item casing inconsistencies' AS category,
    COUNT(*) AS issue_count,
    'Same item appears with different casing (e.g., Sandwich vs sandwich)' AS notes
FROM (
    SELECT LOWER("Item") AS item_lower, COUNT(DISTINCT "Item") AS variations
    FROM raw_cafe_sales
    WHERE "Item" IS NOT NULL AND TRIM("Item") <> ''
    GROUP BY LOWER("Item")
    HAVING COUNT(DISTINCT "Item") > 1
) AS item_variations;

