# Café Sales Data Issue Register

This register documents the issues detected in the imported café sales dataset (`cafe_sales_staging`), along with the SQL queries used, findings, impacts, and action plans.

---

## Issue #1: Duplicate Transaction IDs

**Detection Query:**
```sql
SELECT transaction_id, COUNT(*) AS cnt
FROM cafe_sales_staging
GROUP BY transaction_id
HAVING COUNT(*) > 1;
Findings:

No rows returned. All Transaction IDs are unique.

Impact:

No risk of inflated revenue or transaction counts.

Action Plan:

No fix required. Keep this check in the validation suite for future datasets.

Issue #2: Inconsistent Item Names
Detection Query:

sql
SELECT item, COUNT(*) AS occurrences
FROM cafe_sales_staging
GROUP BY item
ORDER BY occurrences DESC;
Findings:

Juice: 1171

Coffee: 1165

Salad: 1148

Cake: 1139

Sandwich: 1131

Smoothie: 1096

Cookie: 1092

Tea: 1089

UNKNOWN: 344

NULL: 333

ERROR: 292

Impact:

Presence of UNKNOWN, NULL, and ERROR indicates missing or corrupted product data.

Distorts product-level sales insights and prevents reliable grouping.

Action Plan:

Create a product_reference table to standardise valid items.

Map or exclude UNKNOWN, NULL, and ERROR.

Replace inconsistent entries via join to the reference table.

Issue #3: Inconsistent Location Names
Detection Query:

sql
SELECT location, COUNT(*) AS occurrences
FROM cafe_sales_staging
GROUP BY location
ORDER BY occurrences DESC;
Findings:

NULL: 3,265

Takeaway: 3,022

In-store: 3,017

ERROR: 358

UNKNOWN: 338

Impact:

Over 3,900 rows have missing or corrupted location data.

Prevents accurate breakdowns of sales by location type.

Action Plan:

Create a location_reference table to standardise valid location types.

Map or exclude NULL, ERROR, and UNKNOWN.

Replace inconsistent entries via join to the reference table.

Issue #4: Malformed Transaction Dates
Detection Query:

sql
SELECT transaction_date,
       COUNT(*) AS occurrences
FROM cafe_sales_staging
WHERE transaction_date IN ('ERROR', 'UNKNOWN')
GROUP BY transaction_date;
Findings:

UNKNOWN: 159

ERROR: 142

Impact:

These rows cannot be used in time-series analysis.

Breaks date casting when building the clean table.

Action Plan:

Replace ERROR and UNKNOWN with NULL.

Cast valid dates to DATE type.

Exclude or group invalid dates under “Unclassified Date”.

Issue #5: Type Mismatches in Numeric Fields
Detection Query:

sql
SELECT
  COUNT(*) FILTER (WHERE quantity IS NULL OR TRIM(quantity) = '') AS qty_blank,
  COUNT(*) FILTER (WHERE quantity IS NOT NULL AND TRIM(quantity) <> '' 
                   AND NOT (quantity ~ '^[0-9]+$')) AS qty_invalid,

  COUNT(*) FILTER (WHERE price_per_unit IS NULL OR TRIM(price_per_unit) = '') AS price_blank,
  COUNT(*) FILTER (WHERE price_per_unit IS NOT NULL AND TRIM(price_per_unit) <> '' 
                   AND NOT (price_per_unit ~ '^[0-9]+(\.[0-9]{1,2})?$')) AS price_invalid,

  COUNT(*) FILTER (WHERE total_spent IS NULL OR TRIM(total_spent) = '') AS total_blank,
  COUNT(*) FILTER (WHERE total_spent IS NOT NULL AND TRIM(total_spent) <> '' 
                   AND NOT (total_spent ~ '^[0-9]+(\.[0-9]{1,2})?$')) AS total_invalid
FROM cafe_sales_staging;
Findings:

Quantity: 138 blanks, 341 invalid values

Price Per Unit: 179 blanks, 354 invalid values

Total Spent: 173 blanks, 329 invalid values

Impact:

Prevents aggregation and calculations.

Invalid values will fail when casting to numeric types.

Totals may be misreported or missing.

Action Plan:

Replace blanks with NULL.

Exclude or correct invalid entries.

Cast valid values to INTEGER (Quantity) and NUMERIC(12,2) (Price, Total).

Add validation check: Quantity × Price Per Unit ≈ Total Spent.

Summary
We identified five key issues:

Duplicate Transaction IDs (none found, but check documented).

Inconsistent Item Names.

Inconsistent Location Names.

Malformed Transaction Dates.

Type Mismatches in Numeric Fields.