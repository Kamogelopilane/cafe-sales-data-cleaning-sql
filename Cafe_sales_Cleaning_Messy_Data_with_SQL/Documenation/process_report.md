
# Café Sales Data Cleaning & Validation — Process Report

## 1. Introduction
The purpose of this project was to clean, standardise, and validate a messy café sales dataset exported from an operational system. The raw data contained several issues, including:

- Inconsistent column names  
- Numeric values stored as text  
- 'NULL' used as a literal string  
- Duplicate Transaction IDs  
- Spelling variations in item names  
- Invalid prices, dates, and quantities  
- Inconsistent payment methods and locations  

To resolve these issues, a structured SQL pipeline consisting of six scripts was created.

---

## 2. Overview of the Six Scripts

### Script 1 — Raw Table Import
Creates `raw_cafe_sales` that matches the CSV structure exactly.  
All columns are stored as **TEXT** to ensure no parsing errors occur on load.

**Purpose:**
- Preserve the raw data exactly as received.
- Defer cleaning to later stages.

---

### Script 2 — Issue Detection
Identifies major data quality problems before cleaning.

**Key checks included:**
- Missing or duplicate Transaction IDs  
- Invalid numbers in Quantity, Price, and Total Spent  
- Wrong item names  
- Wrong or inconsistent payment methods  
- Incorrect date formats  

**Purpose:**  
To map all issues that must be addressed during cleaning.

---

### Script 3 — Standardisation Reference Tables
Creates lookup tables for:

- Categories  
- Items  
- Payment Methods  
- Locations  

**Purpose:**  
To correct messy values using controlled, repeatable reference tables.

---

### Script 4 — Staging + Cleaning Logic
Transforms the raw data into a cleaned staging table using:

- Trimming spaces  
- Converting 'NULL' → NULL  
- Fixing inconsistent casing  
- Standardising items and categories from reference tables  
- Converting numeric fields using CAST  
- Converting dates to real DATE types  
- Audit columns to track issues  

**Purpose:**  
To produce a clean, typed dataset ready for deduplication.

---

### Script 5 — Create Clean Table + Deduplication
Builds the final clean table `clean_cafe_sales`.

**Logic:**
- Use ROW_NUMBER() to rank duplicates  
- Prefer the row with more complete + valid fields  
- Keep the best record  
- Discard others while preserving transparency with audit columns  

**Purpose:**  
Ensure each Transaction ID appears only once and is valid.

---

### Script 6 — Validation Checks
Runs automated quality checks and stores results in `validation_results`.

**Checks include:**
- Row retention rate  
- No NULL primary keys  
- Unique Transaction IDs  
- Valid parsed dates  
- Price reasonableness  
- Item standardisation  
- Quantity within 1–50  

Each check outputs:
- Expected result  
- Actual result  
- PASS / FAIL / WARN  

**Purpose:**  
Provide final quality assurance before analysis.

---

## 3. Cleaning Workflow Summary

A professional ELT workflow was followed:

### Extract
Load raw CSV into `raw_cafe_sales`.

### Load
Identify issues.  
Create reference standardisation tables.

### Transform
- Clean values  
- Convert data types  
- Standardise text fields  
- Correct items, categories, payment methods  
- Deduplicate  
- Produce `clean_cafe_sales`

### Validate
- Run SQL validation suite  
- Ensure dataset is analysis-ready  

This pipeline aligns with real-world analytics engineering standards.

---

## 4. Key Challenges & Solutions

### Challenge 1: All data stored as TEXT  
**Solution:** Used `NULLIF`, `REGEXP_REPLACE`, and `CAST`.

### Challenge 2: Inconsistent item names  
**Solution:** Reference tables with controlled item names.

### Challenge 3: Duplicate Transaction IDs  
**Solution:** Deduplication using `ROW_NUMBER()` and priority rules.

### Challenge 4: Incorrect numeric formats  
**Solution:** Cleaned using regex before converting to numeric types.

### Challenge 5: Literal “NULL” values  
**Solution:** Replaced `'NULL'` with actual NULL using `NULLIF`.

### Challenge 6: Required validation output  
**Solution:** Script 6 produces a complete PASS/FAIL table.

---

## 5. Final Results

After running all six scripts:

-  The dataset is fully cleaned and type-consistent  
-  Items, categories, locations, and payment methods are standardised  
-  Duplicates are removed reliably  
-  All critical validation checks passed  
-  Data is ready for dashboards, reporting, and analysis  


---

## 7. Conclusion

This project successfully transformed messy café sales data into a clean, standardised, validated dataset suitable for business insights.  
Your SQL workflow demonstrates a strong understanding of data-cleaning principles and follows a professional pipeline approach.

