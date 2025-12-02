-- ==========================================================
-- Café Sales Project: Clean Analysis Table Script
-- ==========================================================
-- The SQL script creates a new cleaned analysis table called cafe_sales_clean 
-- from the raw staging table cafe_sales_staging. 
-- It transforms messy, inconsistent data into a structured, analysis‑ready format by:
--   • Casting values into correct data types (integers, numerics, dates).
--   • Standardising categories using lookup tables (product_lookup, location_lookup, payment_lookup).
--   • Handling invalid or messy values (ERROR, UNKNOWN, blanks) by converting them to NULL or "Unclassified".
--   • Removing duplicate rows with SELECT DISTINCT.

CREATE TABLE cafe_sales_clean AS
SELECT DISTINCT
    s.transaction_id,
    COALESCE(pl.standard_item, 'Unclassified') AS item,

    -- Numeric fields: blanks/error codes become NULL, then cast
    NULLIF(NULLIF(NULLIF(s.quantity,'ERROR'),'UNKNOWN'),'')::INTEGER AS quantity,
    NULLIF(NULLIF(NULLIF(s.price_per_unit,'ERROR'),'UNKNOWN'),'')::NUMERIC(12,2) AS price_per_unit,
    NULLIF(NULLIF(NULLIF(s.total_spent,'ERROR'),'UNKNOWN'),'')::NUMERIC(12,2) AS total_spent,

    -- Categories: lookup + COALESCE for Unclassified
    COALESCE(pay.standard_payment, 'Unclassified') AS payment_method,
    COALESCE(ll.standard_location, 'Unclassified') AS location,

    -- Dates: blanks/error codes become NULL, valid ones cast to DATE
    NULLIF(NULLIF(NULLIF(s.transaction_date,'ERROR'),'UNKNOWN'),'')::DATE AS transaction_date
FROM cafe_sales_staging s
LEFT JOIN product_lookup pl ON s.item = pl.source_item
LEFT JOIN location_lookup ll ON s.location = ll.source_location
LEFT JOIN payment_lookup pay ON s.payment_method = pay.source_payment;
