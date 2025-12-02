# Process Report

## Problems Found
- Invalid values such as `UNKNOWN`, `ERROR`, and `NULL` appeared in item, payment method, location, and date fields.  
- Categories (items, payment methods, locations) were inconsistent or missing.  
- Some totals did not match `quantity × price_per_unit`.  
- Dates and numbers were stored as text, which caused type conversion issues.  

## Fixes Made
- Replaced invalid values (`ERROR`, `UNKNOWN`, `NULL`) with `NULL` so they don’t break conversions.  
- Converted columns to correct types:  
  - `quantity` → INTEGER  
  - `price_per_unit` and `total_spent` → NUMERIC(12,2)  
  - `transaction_date` → DATE  
- Standardised categories using lookup tables. Used `"Unclassified"` for unmatched values.  
- Removed duplicate rows with `SELECT DISTINCT`.  

## Remaining Issues
- Some totals don’t match `quantity × price_per_unit` (likely human entry errors).  
- Future messy codes may need new cleaning rules.  
- Deduplication only removes exact duplicates; near-duplicates may remain.  

## Final Result
The cleaned table `cafe_sales_clean` now has:  
- Correct data types  
- Consistent categories  
- No invalid codes  

It is safe to use for analysis, with minor risks documented for monitoring.  

---

# Appendix: Before and After Examples (Real Data)

### Example 1: Invalid Payment Method and Location
**Before:**  


transaction_id | item | quantity | price_per_unit | total_spent | payment_method | location | transaction_date

TXN_7034554 | Salad | 2 | 5.0 | 10.0 | UNKNOWN | UNKNOWN | 2023-04-27


**After:**  

 
transaction_id | item | quantity | price_per_unit | total_spent | payment_method | location | transaction_date

TXN_7034554 | Salad | 2 | 5.00 | 10.00 | Unclassified | Unclassified | 2023-04-27


---

### Example 2: Invalid Item and Payment Method
**Before:**  

transaction_id | item | quantity | price_per_unit | total_spent | payment_method | location | transaction_date

TXN_4433211 | UNKNOWN | 3 | 3.0 | 9.0 | ERROR | Takeaway | 2023-10-06



**After:**  

transaction_id | item | quantity | price_per_unit | total_spent | payment_method | location | transaction_date

TXN_4433211 | Unclassified | 3 | 3.00 | 9.00 | Unclassified | Takeaway | 2023-10-06



---

### Example 3: Missing Values
**Before:**  

transaction_id | item | quantity | price_per_unit | total_spent | payment_method | location | transaction_date

TXN_4717867 | NULL | 5 | 3.0 | 15.0 | NULL | Takeaway | 2023-07-28



**After:**  

transaction_id | item | quantity | price_per_unit | total_spent | payment_method | location | transaction_date

TXN_4717867 | Unclassified | 5 | 3.00 | 15.00 | Unclassified | Takeaway | 2023-07-28



---

### Example 4: Invalid Date
**Before:**  


transaction_id | item | quantity | price_per_unit | total_spent | payment_method | location | transaction_date

TXN_3051279 | Sandwich | 2 | 4.0 | 8.0 | Credit Card | Takeaway | ERROR



**After:**  


transaction_id | item | quantity | price_per_unit | total_spent | payment_method | location | transaction_date

TXN_3051279 | Sandwich | 2 | 4.00 | 8.00 | Credit Card | Takeaway | NULL