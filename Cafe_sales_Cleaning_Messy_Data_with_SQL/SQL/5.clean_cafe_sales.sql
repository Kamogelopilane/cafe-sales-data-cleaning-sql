-- Create clean table for cafe sales
CREATE TABLE clean_cafe_sales AS
WITH ranked_sales AS (
    SELECT *,
        ROW_NUMBER() OVER (
            PARTITION BY transaction_id_clean
            ORDER BY 
                transaction_date_clean DESC NULLS LAST,
                total_spent_clean DESC NULLS LAST,
                item_clean DESC NULLS LAST
        ) AS duplicate_rank,
        COUNT(*) OVER (PARTITION BY transaction_id_clean) AS total_duplicates
    FROM staging_cafe_sales
    WHERE transaction_id_clean NOT LIKE 'MISSING_%'
),
valid_sales AS (
    SELECT *,
        -- Quantity must be between 1 and 50
        CASE WHEN quantity_clean BETWEEN 1 AND 50 THEN TRUE ELSE FALSE END AS valid_quantity,
        -- Price per unit must be reasonable
        CASE WHEN price_per_unit_clean BETWEEN 0.5 AND 100 THEN TRUE ELSE FALSE END AS valid_unit_price,
        -- Total spent must be consistent
        CASE WHEN total_spent_clean BETWEEN 1 AND 1000 THEN TRUE ELSE FALSE END AS valid_total,
        -- Date must be valid
        CASE WHEN transaction_date_clean IS NOT NULL THEN TRUE ELSE FALSE END AS valid_date
    FROM ranked_sales
    WHERE duplicate_rank = 1
)
SELECT 
    transaction_id_clean AS transaction_id,
    item_clean AS item,
    item_category,
    quantity_clean AS quantity,
    price_per_unit_clean AS price_per_unit,
    total_spent_clean AS total_spent,
    payment_method_clean AS payment_method,
    payment_type,
    location_clean AS location,
    location_type,
    transaction_date_clean AS transaction_date,
    processed_at,
    valid_quantity AND valid_unit_price AND valid_total AND valid_date AS passed_all_checks,
    had_missing_id,
    had_invalid_item,
    had_invalid_payment,
    had_invalid_location,
    total_duplicates,
    duplicate_rank
FROM valid_sales
WHERE valid_quantity AND valid_unit_price AND valid_total AND valid_date;

-- Add primary key and indexes
ALTER TABLE clean_cafe_sales ADD PRIMARY KEY (transaction_id);
CREATE INDEX idx_transaction_date ON clean_cafe_sales(transaction_date);
CREATE INDEX idx_item ON clean_cafe_sales(item);
CREATE INDEX idx_payment_method ON clean_cafe_sales(payment_method);

-- Summary statistics
SELECT *
FROM (
    SELECT 
        'Clean Table Summary' AS metric,
        COUNT(*)::text AS value
    FROM clean_cafe_sales

    UNION ALL

    SELECT 
        'Rows retained from raw',
        ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM raw_cafe_sales), 2)::text
    FROM clean_cafe_sales

    UNION ALL

    SELECT 
        'Average spend per transaction',
        ROUND(AVG(total_spent), 2)::text
    FROM clean_cafe_sales

    UNION ALL

    SELECT 
        'Most popular item',
        item::text
    FROM (
        SELECT item, COUNT(*) AS cnt
        FROM clean_cafe_sales
        GROUP BY item
        ORDER BY cnt DESC
        LIMIT 1
    ) t

    UNION ALL

    SELECT 
        'Payment distribution',
        payment_method || ': ' || COUNT(*)::text
    FROM clean_cafe_sales
    GROUP BY payment_method
) AS summary
ORDER BY metric;

-- Verify clean table
SELECT 
    COUNT(*) AS clean_row_count,
    COUNT(DISTINCT transaction_id) AS unique_transaction_ids,
    MIN(transaction_date) AS earliest_date,
    MAX(transaction_date) AS latest_date
FROM clean_cafe_sales;
