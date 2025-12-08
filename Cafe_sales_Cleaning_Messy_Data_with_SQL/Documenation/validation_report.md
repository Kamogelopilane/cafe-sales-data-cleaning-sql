\# Café Sales Data Validation Report



\## Overview

This report documents the validation checks performed on the cleaned café sales data. The purpose is to ensure data quality and readiness for analysis.



---



\## Validation SQL Script



```sql

TRUNCATE TABLE validation\_results;



-- Row Retention Rate

INSERT INTO validation\_results (check\_name, check\_description, expected\_result, actual\_result, check\_status)

SELECT 

&nbsp;   'Row Retention Rate',

&nbsp;   'At least 80% of rows should be retained after cleaning',

&nbsp;   '>= 80%',

&nbsp;   CONCAT(

&nbsp;       ROUND(

&nbsp;           100.0 \* (SELECT COUNT(\*) FROM clean\_cafe\_sales) / 

&nbsp;           (SELECT COUNT(\*) FROM raw\_cafe\_sales WHERE "Transaction ID" IS NOT NULL AND "Transaction ID" != 'NULL'),

&nbsp;           2

&nbsp;       ), '%'

&nbsp;   ),

&nbsp;   CASE 

&nbsp;       WHEN 100.0 \* (SELECT COUNT(\*) FROM clean\_cafe\_sales) / 

&nbsp;            (SELECT COUNT(\*) FROM raw\_cafe\_sales WHERE "Transaction ID" IS NOT NULL AND "Transaction ID" != 'NULL') >= 80

&nbsp;       THEN 'PASS' ELSE 'FAIL'

&nbsp;   END;



-- No NULL Primary Keys

INSERT INTO validation\_results (check\_name, check\_description, expected\_result, actual\_result, check\_status)

SELECT 

&nbsp;   'No NULL Primary Keys',

&nbsp;   'All transaction IDs should be non-NULL',

&nbsp;   '0',

&nbsp;   COUNT(\*)::text,

&nbsp;   CASE WHEN COUNT(\*) = 0 THEN 'PASS' ELSE 'FAIL' END

FROM clean\_cafe\_sales

WHERE transaction\_id IS NULL;



-- Unique Transaction IDs

INSERT INTO validation\_results (check\_name, check\_description, expected\_result, actual\_result, check\_status)

SELECT 

&nbsp;   'Unique Transaction IDs',

&nbsp;   'No duplicate transaction IDs in clean table',

&nbsp;   '0',

&nbsp;   (COUNT(\*) - COUNT(DISTINCT transaction\_id))::text,

&nbsp;   CASE WHEN COUNT(\*) = COUNT(DISTINCT transaction\_id) THEN 'PASS' ELSE 'FAIL' END

FROM clean\_cafe\_sales;



-- Valid Dates

INSERT INTO validation\_results (check\_name, check\_description, expected\_result, actual\_result, check\_status)

SELECT 

&nbsp;   'Valid Dates',

&nbsp;   'Transaction dates should not be NULL',

&nbsp;   '0',

&nbsp;   COUNT(\*)::text,

&nbsp;   CASE WHEN COUNT(\*) = 0 THEN 'PASS' ELSE 'FAIL' END

FROM clean\_cafe\_sales

WHERE transaction\_date IS NULL;



-- Price Consistency

INSERT INTO validation\_results (check\_name, check\_description, expected\_result, actual\_result, check\_status)

SELECT 

&nbsp;   'Price Consistency',

&nbsp;   'All prices should be positive and reasonable',

&nbsp;   '0',

&nbsp;   COUNT(\*)::text,

&nbsp;   CASE WHEN COUNT(\*) = 0 THEN 'PASS' ELSE 'WARN' END

FROM clean\_cafe\_sales

WHERE total\_spent <= 0 OR total\_spent > 1000;



-- Item Standardization (tailored to your dataset)

INSERT INTO validation\_results (check\_name, check\_description, expected\_result, actual\_result, check\_status)

SELECT 

&nbsp;   'Item Standardization',

&nbsp;   'All items should be from approved list',

&nbsp;   'Cake, Coffee, Cookie, Juice, Salad, Sandwich, Smoothie, Tea, Unknown',

&nbsp;   STRING\_AGG(DISTINCT item, ', ' ORDER BY item),

&nbsp;   CASE WHEN COUNT(DISTINCT item) = 9 THEN 'PASS' ELSE 'FAIL' END

FROM clean\_cafe\_sales;



-- Quantity Validation

INSERT INTO validation\_results (check\_name, check\_description, expected\_result, actual\_result, check\_status)

SELECT 

&nbsp;   'Quantity Validation',

&nbsp;   'Quantity should be between 1 and 50',

&nbsp;   '0',

&nbsp;   COUNT(\*)::text,

&nbsp;   CASE WHEN COUNT(\*) = 0 THEN 'PASS' ELSE 'FAIL' END

FROM clean\_cafe\_sales

WHERE quantity < 1 OR quantity > 50;



-- Show results

SELECT 

&nbsp;   check\_name,

&nbsp;   expected\_result,

&nbsp;   actual\_result,

&nbsp;   check\_status,

&nbsp;   CASE check\_status

&nbsp;       WHEN 'PASS' THEN '✅'

&nbsp;       WHEN 'FAIL' THEN '❌'

&nbsp;       WHEN 'WARN' THEN '⚠️'

&nbsp;   END AS status\_icon

FROM validation\_results

ORDER BY 

&nbsp;   CASE check\_status

&nbsp;       WHEN 'FAIL' THEN 1

&nbsp;       WHEN 'WARN' THEN 2

&nbsp;       WHEN 'PASS' THEN 3

&nbsp;   END,

&nbsp;   check\_name;



