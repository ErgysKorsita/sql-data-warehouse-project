/* 

===============================================================================
Qualty check
===============================================================================
Script Purpose:
  This script performs various quality checks for data consistency, accuracy, 
  and standardization across the 'silver' schema. It includes checks for: 
    - Null or duplicate primary key. 
    - Unwanted spaces in string fields. 
    - Data standardization and consistency. 
    - Invalid date ranges and orders. 
    - Data consistency between related fields. 

Usage notes: 
    - Run these checks after data loading Silver layer.
    - Investigate and resolve any discrepencies found during the checks.

===============================================================================
*/

-- Rank Duplicates by their Creation Date
SELECT * 
FROM(
	SELECT *,
	ROW_NUMBER() OVER (PARTITION BY cst_id ORDER BY cst_create_date DESC) AS flag_last
	FROM bronze.crm_cust_info
) WHERE flag_last = 1 AND cst_id = 29483;


-- Check For Nulls or Duplicates in Primary Key
-- Expectation: No Result

SELECT cst_id, 
COUNT(*)
FROM silver.crm_cust_info
GROUP BY cst_id
HAVING COUNT(*) > 1 OR cst_id IS NULL;

-- Check for unwatned spaces 
-- Expectation : No Result

SELECT cst_last_name
FROM silver.crm_cust_info
WHERE cst_last_name <> TRIM(cst_last_name);

-- Data Standardization & Consistency 
SELECT DISTINCT cst_gndr
FROM silver.crm_cust_info;

SELECT * FROM silver.crm_cust_info;


-- Check for invalid dates 
SELECT sls_order_dt

-- Check For Nulls or Duplicates in Primary Key
-- Expectation: No Result

SELECT prd_id, 
COUNT(*)
FROM bronze.crm_prd_info
GROUP BY prd_id
HAVING COUNT(*) > 1 OR prd_id IS NULL;

-- Check for unwatned spaces 
-- Expectation : No Result

SELECT prd_nm
FROM bronze.crm_prd_info
WHERE prd_nm <> TRIM(prd_nm);

-- Check for NULL
