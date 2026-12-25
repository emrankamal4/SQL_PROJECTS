-- DATA QUALITY ASSESSMENT AND VALIDATION
-- SECTION 1: DATE STANDARDIZATION AND VALIDATION

-- Business Problem:
-- Customer signup dates may be stored in different formats
-- or contain missing and invalid values.
-- The goal is to standardize valid dates and identify
-- records that require further investigation.

-- Approach:
-- 1. Identify missing signup dates.
-- 2. Detect dates stored in different formats.
-- 3. Convert recognized date formats into a standard date format.
-- 4. Identify invalid dates that cannot be converted.
-- 5. Classify records as MISSING, INVALID, or VALID.

-- Concepts Demonstrated:
-- CASE WHEN
-- STR_TO_DATE()
-- TRIM()
-- LIKE pattern matching
-- NULL handling
-- Data standardization
-- Conditional data validation

SELECT
  customer_id, customer_name, signup_date, 
  CASE 
  WHEN signup_date LIKE '%/%' THEN STR_TO_DATE(TRIM(signup_date), '%d/%m/%Y')
  WHEN signup_date LIKE '____-__-__' THEN STR_TO_DATE(TRIM(signup_date), '%Y-%m-%d') 
  ELSE NULL
  END AS clean_date,
  CASE
  WHEN signup_date IS NULL OR TRIM(signup_date) = '' THEN 'MISSING'
  WHEN signup_date LIKE '%/%' AND STR_TO_DATE(TRIM(signup_date), '%d/%m/%Y') IS NULL
  THEN 'INVALID'
  WHEN signup_date LIKE '____-__-__' AND STR_TO_DATE(TRIM(signup_date), '%Y-%m-%d') 
  IS NULL THEN 'INVALID'
  WHEN signup_date LIKE '%/%' THEN 'VALID'
  WHEN signup_date LIKE '____-__-__' THEN 'VALID'
  ELSE 'INVALID'
  END AS date_issue
  FROM customer
  ORDER BY customer_id ASC;
-- =====================================================
-- SECTION 2: NUMERICAL DATA VALIDATION

-- Business Problem:
-- Product quantities and unit prices may contain missing,
-- non-numeric, or invalid values.
-- The goal is to identify records that could affect
-- the accuracy of sales calculations.

-- Approach:
-- 1. Check for missing quantity and unit-price values.
-- 2. Use REGEXP to identify non-numeric values.
-- 3. Convert valid numeric strings using CAST().
-- 4. Identify invalid quantities and unit prices.
-- 5. Classify records as MISSING, INVALID, or VALID.

-- Concepts Demonstrated:
-- CASE WHEN
-- REGEXP
-- CAST()
-- TRIM()
-- NULL handling
-- Conditional validation
-- Data quality classification

SELECT
   order_item_id, product_name, quantity, unit_price,
     CASE 
        WHEN TRIM(quantity) IS NULL OR TRIM(quantity) = '' THEN 'MISSING'
          WHEN TRIM(unit_price) IS NULL OR TRIM(unit_price) = '' THEN 'MISSING'
         WHEN TRIM(quantity) NOT REGEXP '^[0-9]+(\\.[0-9]+)?$' THEN 'INVALID'
        WHEN TRIM(unit_price) NOT REGEXP '^[0-9]+(\\.[0-9]+)?$' THEN 'INVALID'
	   WHEN  CAST(TRIM(quantity) AS DECIMAL(10,2)) <= 0 THEN 'INVALID'
      WHEN CAST(TRIM(unit_price) AS DECIMAL(10,2)) < 0 THEN 'INVALID'
     ELSE 'VALID'
END AS data_issue
FROM order_item
ORDER BY order_item_id ASC;     
