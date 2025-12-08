-- Issue 1: Missing or Invalid Item Names
SELECT 
    "Item",
    COUNT(*) AS occurrence_count
FROM raw_cafe_sales
WHERE "Item" IS NULL 
   OR TRIM("Item") = '' 
   OR "Item" ILIKE 'ERROR'
   OR "Item" ILIKE 'UNKNOWN'
GROUP BY "Item";

-- Issue 2: Payment Method Variations
SELECT 
    "Payment Method",
    COUNT(*) AS occurrence_count
FROM raw_cafe_sales
GROUP BY "Payment Method";

-- Issue 3: Mixed Transaction Date Formats
SELECT 
    "Transaction Date",
    CASE 
        WHEN "Transaction Date" LIKE '____-__-__' THEN 'YYYY-MM-DD'
        WHEN "Transaction Date" LIKE '__/__/____' THEN 'DD/MM/YYYY'
        WHEN "Transaction Date" LIKE '% % %' THEN 'Mon DD YYYY'
        WHEN "Transaction Date" LIKE '__-__-____' THEN 'MM-DD-YYYY'
        ELSE 'Invalid/Unknown'
    END AS detected_format,
    COUNT(*) AS rows_with_format
FROM raw_cafe_sales
GROUP BY "Transaction Date", detected_format;

-- Issue 4: Non-numeric Quantity or Total Spent
SELECT 
    "Quantity",
    "Total Spent",
    CASE WHEN "Quantity" ~ '^[0-9]+$' THEN 'Valid' ELSE 'Invalid' END AS qty_status,
    CASE WHEN "Total Spent" ~ '^[0-9]+(\.[0-9]+)?$' THEN 'Valid' ELSE 'Invalid' END AS total_status
FROM raw_cafe_sales
WHERE "Quantity" !~ '^[0-9]+$' OR "Total Spent" !~ '^[0-9]+(\.[0-9]+)?$';

-- Issue 5: Duplicate Transaction IDs
SELECT 
    "Transaction ID",
    COUNT(*) AS duplicate_count
FROM raw_cafe_sales
WHERE "Transaction ID" IS NOT NULL AND TRIM("Transaction ID") <> '' AND "Transaction ID" != 'NULL'
GROUP BY "Transaction ID"
HAVING COUNT(*) > 1;

