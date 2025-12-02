# Café Sales Data Cleaning Project

##  Overview
This project cleans and validates messy café sales data downloaded from Kaggle.  
The goal is to transform raw CSV data into a structured, analysis‑ready table (`cafe_sales_clean`) with correct types, consistent categories, and deduplicated rows.

---

##  Project Workflow

### 1. Staging
- Installed PostgreSQL and pgAdmin.
- Downloaded CSV files from Kaggle.
- Created a staging table (`cafe_sales_staging`) with all columns as `TEXT` to safely import messy data.
- Imported the CSV file into the staging table.

### 2. Issue Register
- Identified at least five issues:
  - Invalid categories (`ERROR`, `UNKNOWN`)
  - Inconsistent naming (e.g., `Coffe`, `cofee`)
  - Malformed dates
  - Duplicate rows
  - Type mismatches (numbers stored as text)
- Documented detection queries in `docs/issue_register.md`.

### 3. Reference Tables
- Built lookup tables for:
  - Products (`product_lookup`)
  - Payment methods (`payment_lookup`)
  - Locations (`location_lookup`)
- Used joins instead of long conditional logic for safe, future‑proof standardisation.

### 4. Clean Analysis Table
- Created `cafe_sales_clean` with:
  - Correct data types (`INTEGER`, `NUMERIC`, `DATE`)
  - Standardised categories via lookup tables
  - Invalid values replaced with `NULL` or `"Unclassified"`
  - Deduplicated rows using `SELECT DISTINCT`

### 5. Validation
- Added automated checks in `docs/validation_report.md`:
  - Row count thresholds
  - Allowed values for categories
  - Non‑null transaction IDs
  - Numeric consistency (`total_spent = quantity × price_per_unit`)
- Produced a short validation report with results.

### 6. Process Report
- Wrote `docs/process_report.md` in plain language:
  - Key issues
  - Fixes applied
  - Residual risks (e.g., mismatched totals, future messy codes)

### 7. Reflection Log
- Completed a one‑page Prompt Reflection Log (`docs/reflection_log.md`).
---

## ▶️ How to Run

1. **Create staging table**  
   Run `sql/staging_tables.sql` to create `cafe_sales_staging` and import CSV data.

2. **Create reference tables**  
   Run `sql/reference_tables.sql` to build lookup tables.

3. **Create clean table**  
   Run `sql/clean_table.sql` to generate `cafe_sales_clean`.

4. **Validate**  
   Review `docs/validation_report.md` for automated checks and results.

---

