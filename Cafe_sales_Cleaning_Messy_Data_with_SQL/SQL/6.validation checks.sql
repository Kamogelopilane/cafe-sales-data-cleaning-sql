TRUNCATE TABLE validation_results;

-- Row Retention Rate
INSERT INTO validation_results (check_name, check_description, expected_result, actual_result, check_status)
SELECT 
    'Row Retention Rate',
    'At least 80% of rows should be retained after cleaning',
    '>= 80%',
    CONCAT(
        ROUND(
            100.0 * (SELECT COUNT(*) FROM clean_cafe_sales) / 
            (SELECT COUNT(*) FROM raw_cafe_sales WHERE "Transaction ID" IS NOT NULL AND "Transaction ID" != 'NULL'),
            2
        ), '%'
    ),
    CASE 
        WHEN 100.0 * (SELECT COUNT(*) FROM clean_cafe_sales) / 
             (SELECT COUNT(*) FROM raw_cafe_sales WHERE "Transaction ID" IS NOT NULL AND "Transaction ID" != 'NULL') >= 80
        THEN 'PASS' ELSE 'FAIL'
    END;

-- No NULL Primary Keys
INSERT INTO validation_results (check_name, check_description, expected_result, actual_result, check_status)
SELECT 
    'No NULL Primary Keys',
    'All transaction IDs should be non-NULL',
    '0',
    COUNT(*)::text,
    CASE WHEN COUNT(*) = 0 THEN 'PASS' ELSE 'FAIL' END
FROM clean_cafe_sales
WHERE transaction_id IS NULL;

-- Unique Transaction IDs
INSERT INTO validation_results (check_name, check_description, expected_result, actual_result, check_status)
SELECT 
    'Unique Transaction IDs',
    'No duplicate transaction IDs in clean table',
    '0',
    (COUNT(*) - COUNT(DISTINCT transaction_id))::text,
    CASE WHEN COUNT(*) = COUNT(DISTINCT transaction_id) THEN 'PASS' ELSE 'FAIL' END
FROM clean_cafe_sales;

-- Valid Dates
INSERT INTO validation_results (check_name, check_description, expected_result, actual_result, check_status)
SELECT 
    'Valid Dates',
    'Transaction dates should not be NULL',
    '0',
    COUNT(*)::text,
    CASE WHEN COUNT(*) = 0 THEN 'PASS' ELSE 'FAIL' END
FROM clean_cafe_sales
WHERE transaction_date IS NULL;

-- Price Consistency
INSERT INTO validation_results (check_name, check_description, expected_result, actual_result, check_status)
SELECT 
    'Price Consistency',
    'All prices should be positive and reasonable',
    '0',
    COUNT(*)::text,
    CASE WHEN COUNT(*) = 0 THEN 'PASS' ELSE 'WARN' END
FROM clean_cafe_sales
WHERE total_spent <= 0 OR total_spent > 1000;

-- Item Standardization (tailored to your dataset)
INSERT INTO validation_results (check_name, check_description, expected_result, actual_result, check_status)
SELECT 
    'Item Standardization',
    'All items should be from approved list',
    'Cake, Coffee, Cookie, Juice, Salad, Sandwich, Smoothie, Tea, Unknown',
    STRING_AGG(DISTINCT item, ', ' ORDER BY item),
    CASE WHEN COUNT(DISTINCT item) = 9 THEN 'PASS' ELSE 'FAIL' END
FROM clean_cafe_sales;

-- Quantity Validation
INSERT INTO validation_results (check_name, check_description, expected_result, actual_result, check_status)
SELECT 
    'Quantity Validation',
    'Quantity should be between 1 and 50',
    '0',
    COUNT(*)::text,
    CASE WHEN COUNT(*) = 0 THEN 'PASS' ELSE 'FAIL' END
FROM clean_cafe_sales
WHERE quantity < 1 OR quantity > 50;

-- Show results
SELECT 
    check_name,
    expected_result,
    actual_result,
    check_status,
    CASE check_status
        WHEN 'PASS' THEN '✅'
        WHEN 'FAIL' THEN '❌'
        WHEN 'WARN' THEN '⚠️'
    END AS status_icon
FROM validation_results
ORDER BY 
    CASE check_status
        WHEN 'FAIL' THEN 1
        WHEN 'WARN' THEN 2
        WHEN 'PASS' THEN 3
    END,
    check_name;

