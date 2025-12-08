-- Create staging table with type corrections and joins
CREATE TABLE staging_cafe_sales AS
SELECT 
    -- Clean Transaction ID
    CASE 
        WHEN "Transaction ID" IS NULL OR "Transaction ID" = 'NULL' OR TRIM("Transaction ID") = ''
        THEN CONCAT('MISSING_', ROW_NUMBER() OVER ())
        ELSE UPPER(TRIM("Transaction ID"))
    END AS transaction_id_clean,

    -- Standardize Item via reference table
    COALESCE(i.clean_item, 'Unknown') AS item_clean,
    i.category AS item_category,

    -- Clean Quantity
    CASE 
        WHEN "Quantity" ~ '^[0-9]+$' 
        THEN CAST("Quantity" AS INTEGER)
        ELSE NULL
    END AS quantity_clean,

    -- Clean Price Per Unit
    CASE 
        WHEN "Price Per Unit" ~ '^[0-9]+(\.[0-9]+)?$'
        THEN CAST("Price Per Unit" AS DECIMAL(10,2))
        ELSE NULL
    END AS price_per_unit_clean,

    -- Clean Total Spent
    CASE 
        WHEN "Total Spent" ~ '^[0-9]+(\.[0-9]+)?$'
        THEN CAST("Total Spent" AS DECIMAL(10,2))
        ELSE NULL
    END AS total_spent_clean,

    -- Original Total Spent for audit
    "Total Spent" AS total_spent_original,

    -- Standardize Payment Method via reference table
    COALESCE(pm.clean_method, 'Unknown') AS payment_method_clean,
    pm.method_type AS payment_type,

    -- Standardize Location via reference table
    COALESCE(l.clean_location, 'Unknown') AS location_clean,
    l.channel_type AS location_type,

    -- Clean Transaction Date
    CASE
        WHEN "Transaction Date" ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}$'
            THEN TO_DATE("Transaction Date", 'YYYY-MM-DD')
        WHEN "Transaction Date" ~ '^[0-9]{2}/[0-9]{2}/[0-9]{4}$'
            THEN TO_DATE("Transaction Date", 'DD/MM/YYYY')
        WHEN "Transaction Date" ~ '^[0-9]{2}-[0-9]{2}-[0-9]{4}$'
            THEN TO_DATE("Transaction Date", 'MM-DD-YYYY')
        ELSE NULL
    END AS transaction_date_clean,

    -- Audit columns
    CURRENT_TIMESTAMP AS processed_at,
    CASE WHEN "Transaction ID" IS NULL OR "Transaction ID" = 'NULL' THEN TRUE ELSE FALSE END AS had_missing_id,
    CASE WHEN "Item" IS NULL OR "Item" ILIKE 'UNKNOWN' OR "Item" ILIKE 'ERROR' THEN TRUE ELSE FALSE END AS had_invalid_item,
    CASE WHEN "Payment Method" IS NULL OR "Payment Method" ILIKE 'UNKNOWN' OR "Payment Method" ILIKE 'ERROR' THEN TRUE ELSE FALSE END AS had_invalid_payment,
    CASE WHEN "Location" IS NULL OR "Location" ILIKE 'UNKNOWN' OR "Location" ILIKE 'ERROR' THEN TRUE ELSE FALSE END AS had_invalid_location

FROM raw_cafe_sales s
LEFT JOIN ref.items i ON UPPER(TRIM(s."Item")) = UPPER(TRIM(i.raw_item))
LEFT JOIN ref.payment_methods pm ON UPPER(TRIM(s."Payment Method")) = UPPER(TRIM(pm.raw_method))
LEFT JOIN ref.locations l ON UPPER(TRIM(s."Location")) = UPPER(TRIM(l.raw_location));

-- Verify staging table
SELECT 
    COUNT(*) AS staging_row_count,
    COUNT(DISTINCT transaction_id_clean) AS unique_transaction_ids,
    MIN(transaction_date_clean) AS earliest_date,
    MAX(transaction_date_clean) AS latest_date
FROM staging_cafe_sales;

