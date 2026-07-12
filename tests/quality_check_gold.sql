/*
============================================================================
Quality Checks
============================================================================
Script Purpose: 
    This script performs quality checks to validate the integrioty, consistency, 
    and accuracy of the Gold Layer. These checks ensure: 
    - Uniqueness of surrogate keys in dimension tables. 
    - Referential integiry between fact and dimensions tables. 
    - Validation of relationships in the data model for analytical purposes. 

Usage Notes: 
    - Run these checks after data loading Silver layer. 
    - Investigate and resolve any discrepancies found during the checks. 
============================================================================
*/

-- ============================================================================
-- Here we also check if we have any duplicates
-- ============================================================================
SELECT cst_id, COUNT(*) FROM (
	SELECT
		ci.cst_id, 
		ci.cst_key, 
		ci.cst_first_name, 
		ci.cst_last_name, 
		ci.cst_merital_status, 
		ci.cst_gndr, 
		ci.cst_create_date, 
		ca.bdate,
		ca.gen, 
		la.cntry
	FROM silver.crm_cust_info ci
	LEFT JOIN silver.erp_cust_az12 ca
	ON        ci.cst_key = ca.cid
	LEFT JOIN silver.erp_loc_a101 la 
	ON        ci.cst_key = la.cid
) GROUP BY cst_id
HAVING COUNT(*) > 1

-- ============================================================================
-- Quality check on genders
-- ============================================================================
SELECT DISTINCT gender FROM gold.dim_customers

-- ============================================================================
-- Duplicate check 
-- ============================================================================
  
SELECT prd_key, COUNT(*) FROM (
SELECT 
	pn.prd_id, 
	pn.cat_id, 
	pn.prd_key, 
	pn.prd_nm, 
	pn.prd_cost, 
	pn.prd_line, 
	pn.prd_start_dt, 
	pc.cat, 
	pc.subcat, 
	pc.maintenance
FROM silver.crm_prd_info pn
LEFT JOIN silver.erp_px_cat_g1v2 pc
ON        pn.cat_id = pc.id
WHERE prd_end_dt is NULL -- Filter out all historical data
)GROUP BY prd_key
HAVING COUNT(*) > 1;

-- ============================================================================
-- quality check 
-- ============================================================================

SELECT * FROM gold.dim_products

SELECT * FROM gold.fact_sales

-- ============================================================================
-- Foreign Key Integrity (Dimensions)
-- ============================================================================
  
SELECT * 
FROM gold.fact_sales f
LEFT JOIN gold.dim_customers c
ON c.customer_key = f.customer_id
WHERE c.customer_key IS NULL


SELECT * 
FROM gold.fact_sales f
LEFT JOIN gold.dim_customers c
ON c.customer_key = f.customer_id
LEFT JOIN gold.dim_products p
ON p.product_key = f.product_key
WHERE p.product_key IS NULL



