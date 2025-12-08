# Café Sales Data Cleaning Project

## Overview
This project cleans and validates messy café sales data from Kaggle.  
The goal is to transform raw CSV data into a structured, analysis‑ready table (`clean_cafe_sales`) with:

- Correct data types  
- Standardized categories  
- Deduplicated rows  
- Validation checks for accuracy  

---

## Project Workflow

### 1. Raw Table
- Script: `1.creating_raw_table.sql`  
- Creates `raw_cafe_sales` with all columns as `TEXT` for safe import.  
- Initial exploration and issue summary (duplicates, invalid IDs, payment variations, bad dates, numeric issues, item inconsistencies).

### 2. Issue Detection
- Script: `2.issue_detection.sql`  
- Detailed queries to detect:  
  - Missing/invalid items  
  - Payment method variations  
  - Mixed date formats  
  - Non‑numeric quantities/totals  
  - Duplicate transaction IDs  

### 3. Reference Tables
- Script: `3.reference_tables.sql`  
- Creates lookup tables in schema `ref`:  
  - `items`  
  - `payment_methods`  
  - `locations`  
  - `transaction_status`  
  - `discounts`  

### 4. Staging Table
- Script: `4.staging_table.sql`  
- Builds `staging_cafe_sales` with:  
  - Cleaned IDs, items, payments, locations  
  - Numeric conversions for quantity, price, totals  
  - Multi‑format date handling  
  - Audit flags for invalid values  

### 5. Clean Table
- Script: `5.clean_cafe_sales.sql`  
- Creates `clean_cafe_sales` with:  
  - Deduplication using `ROW_NUMBER()`  
  - Validation rules (quantity, price, totals, dates)  
  - Audit columns and indexes  
- Generates summary stats (row retention, average spend, popular items, payment distribution).

### 6. Validation Checks
- Script: `6.validation_checks.sql`  
- Inserts results into `validation_results` table:  
  - Row retention rate  
  - Primary key integrity  
  - Unique transaction IDs  
  - Valid dates  
  - Price consistency  
  - Item standardization  
  - Quantity validation  
- Outputs results with ✅ / ❌ / ⚠️ icons.

---

## How to Run

1. **Create raw table**  
   Run `1.creating_raw_table.sql` and import CSV data.  

2. **Detect issues**  
   Run `2.issue_detection.sql` to explore data problems.  

3. **Create reference tables**  
   Run `3.reference_tables.sql` to build lookup tables.  

4. **Build staging table**  
   Run `4.staging_table.sql` to standardize and clean data.  

5. **Create clean table**  
   Run `5.clean_cafe_sales.sql` to generate `clean_cafe_sales`.  

6. **Validate results**  
   Run `6.validation_checks.sql` and review `validation_results`.  