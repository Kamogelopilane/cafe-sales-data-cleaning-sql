# Validation Report for `cafe_sales_clean`

## Purpose
To ensure the `cafe_sales_clean` table is reliable for analysis by checking:
- Row counts
- Allowed category values
- Non-null keys
- Numeric consistency

---

##  Row Count Threshold
```sql
SELECT 
    (SELECT COUNT(*) FROM cafe_sales_staging) AS staging_count,
    (SELECT COUNT(*) FROM cafe_sales_clean) AS clean_count;

-- Items
SELECT DISTINCT item FROM cafe_sales_clean ORDER BY item;

-- Payment Methods
SELECT DISTINCT payment_method FROM cafe_sales_clean ORDER BY payment_method;

-- Locations
SELECT DISTINCT location FROM cafe_sales_clean ORDER BY location;

SELECT COUNT(*) AS null_transaction_ids
FROM cafe_sales_clean
WHERE transaction_id IS NULL;


SELECT transaction_id, item, quantity, price_per_unit, total_spent
FROM cafe_sales_clean
WHERE total_spent <> (quantity * price_per_unit)
AND total_spent IS NOT NULL
AND quantity IS NOT NULL
AND price_per_unit IS NOT NULL;

