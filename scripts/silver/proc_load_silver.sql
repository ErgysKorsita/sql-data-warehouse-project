/*
==================================================================================================
Stored Procedure: Load Silver Layer (Bronze ---> Silver)
==================================================================================================

    This stored procedure perfroms the ETL (Extract, Transform. Load) process to 
    populate the 'silver' schema tables from the 'bornze' schema.
  Actions performed:
    - Truncates Silver tables.
    - Inserts transformed and cleasned data from Bronze into Silver tables.

  Parameters:
    None.
    This stored procedure does not accept any parameters or return any values. 

  Usage Example:
    CALL silver.load_silver()

==================================================================================================
*/ 

CREATE OR REPLACE PROCEDURE silver.load_silver() 
LANGUAGE plpgsql
AS $$
DECLARE 
	err_msg TEXT; 
	err_code TEXT;
	start_time TIMESTAMP;
	end_time TIMESTAMP;
	loading_silver_layer_start TIMESTAMP; 
	loading_silver_layer_end TIMESTAMP;
	

BEGIN
	loading_silver_layer_start := CURRENT_TIMESTAMP;


	RAISE NOTICE '-----------------------------------------------------------';
	RAISE NOTICE 'LOADING ERP TABLES';
	RAISE NOTICE '-----------------------------------------------------------';

	start_time := CURRENT_TIMESTAMP;
	RAISE NOTICE '============================================================';
	RAISE NOTICE '>> Truncating Table: silver.crm_cust_info';
	RAISE NOTICE '============================================================';
	TRUNCATE TABLE silver.crm_cust_info;

	RAISE NOTICE '============================================================';
	RAISE NOTICE '>> Inserting Data Into: silver.crm_cust_info';
	RAISE NOTICE '============================================================';
	INSERT INTO silver.crm_cust_info(
		cst_id, 
		cst_key,
		cst_first_name, 
		cst_last_name, 
		cst_merital_status, 
		cst_gndr, 
		cst_create_date
	)
	SELECT 
		cst_id, 
		cst_key, 
		TRIM(cst_first_name) AS cst_first_name,
		TRIM(cst_last_name) AS cst_last_name, 
		CASE 
			WHEN UPPER(TRIM(cst_merital_status)) = 'S' THEN 'Single'
			WHEN UPPER(TRIM(cst_merital_status)) = 'M' THEN 'Married'
			ELSE 'N/A'
		END AS cst_merital_status, 
		CASE
			WHEN UPPER(TRIM(cst_gndr)) = 'F' THEN 'Female'
			WHEN UPPER(TRIM(cst_gndr)) = 'M' THEN 'Male'
			ELSE 'N/A'
		END AS cst_gndr, 
		cst_create_date
	FROM (
		SELECT *, 
		ROW_NUMBER() OVER (PARTITION BY cst_id ORDER BY cst_create_date DESC) AS flag_last
		FROM bronze.crm_cust_info
		WHERE cst_id IS NOT NULL
	)
	WHERE flag_last = 1;
	end_time := CURRENT_TIMESTAMP;
	RAISE NOTICE '>> Load Duration: %', end_time - start_time;
	RAISE NOTICE '------------------------------------------------------------';


	start_time := CURRENT_TIMESTAMP;
	RAISE NOTICE '============================================================';
	RAISE NOTICE '>> Truncating Table: silver.crm_prd_info ';
	RAISE NOTICE '============================================================';
	TRUNCATE TABLE silver.crm_prd_info;

	RAISE NOTICE '============================================================';
	RAISE NOTICE '>> Inserting Data Into: silver.crm_prd_info';
	RAISE NOTICE '============================================================';
	
	INSERT INTO silver.crm_prd_info(
		prd_id, 
		cat_id, 
		prd_key, 
		prd_nm, 
		prd_cost, 
		prd_line, 
		prd_start_dt, 
		prd_end_dt
	)
	SELECT 
		prd_id, 
		REPLACE(SUBSTRING(prd_key, 1, 5), '-', '_') AS cat_id,
		SUBSTRING(prd_key, 7, LENGTH(prd_key)) AS prd_key,
		prd_nm,
		COALESCE(prd_cost, 0) AS prd_cost, -- If the value is null, replace it with 0
		CASE UPPER(TRIM(prd_line))
			WHEN 'M' THEN 'Mountain'
			WHEN 'R' THEN 'Road'
			WHEN 'S' THEN 'Other Sales'
			WHEN 'T' THEN 'Touring'
			ELSE 'N/A'
		END AS prd_line,
		CAST (prd_start_dt AS DATE) AS prd_start_dt, 
		CAST (LEAD(prd_start_dt) OVER (PARTITION BY prd_key ORDER BY prd_start_dt) - INTERVAL '1 day' AS DATE) AS prd_end_dt
	FROM bronze.crm_prd_info;
	end_time := CURRENT_TIMESTAMP;
	RAISE NOTICE '>> Load Duration: %', end_time - start_time;
	RAISE NOTICE '------------------------------------------------------------';
	

	start_time := CURRENT_TIMESTAMP;
	RAISE NOTICE '============================================================';
	RAISE NOTICE '>> Truncating Table: silver.crm_sales_details';
	RAISE NOTICE '============================================================';
	TRUNCATE TABLE silver.crm_sales_details;

	RAISE NOTICE '============================================================';
	RAISE NOTICE '>> Inserting Data Into: silver.crm_sales_details';
	RAISE NOTICE '============================================================';
	
	INSERT INTO silver.crm_sales_details(
		sls_ord_num, 
		sls_prd_key, 
		sls_cust_id, 
		sls_order_dt, 
		sls_ship_dt, 
		sls_due_dt, 
		sls_sales, 
		sls_quantity, 
		sls_price
	)
	
	SELECT 
		sls_ord_num, 
		sls_prd_key, 
		sls_cust_id, 
		CASE 
			WHEN sls_order_dt = 0 OR LENGTH(sls_order_dt::text) <> 8 THEN NULL
			ELSE CAST(CAST(sls_order_dt AS VARCHAR) AS DATE)
		END AS sls_order_dt,
		
		CASE 
			WHEN sls_ship_dt = 0 OR LENGTH(sls_ship_dt::text) <> 8 THEN NULL
			ELSE CAST(CAST(sls_ship_dt AS VARCHAR) AS DATE)
		END AS sls_ship_dt,
	
		CASE 
			WHEN sls_due_dt = 0 OR LENGTH(sls_due_dt::text) <> 8 THEN NULL
			ELSE CAST(CAST(sls_due_dt AS VARCHAR) AS DATE)
		END AS sls_due_dt,
		CASE 
			WHEN sls_sales IS NULL OR sls_sales <= 0 OR sls_sales <> sls_quantity * ABS(sls_price) THEN sls_quantity * ABS(sls_price)
			ELSE sls_sales
		END AS sls_sales,
		sls_quantity, 
		CASE 
			WHEN sls_price IS NULL OR sls_price <= 0 THEN sls_sales / NULLIF(sls_quantity,0)
			ELSE sls_price
		END AS sls_price
	FROM bronze.crm_sales_details;
	end_time := CURRENT_TIMESTAMP;
	RAISE NOTICE '>> Load Duration: %', end_time - start_time;
	RAISE NOTICE '------------------------------------------------------------';
	

	RAISE NOTICE '-----------------------------------------------------------';
	RAISE NOTICE 'LOADING ERP TABLES';
	RAISE NOTICE '-----------------------------------------------------------';

	
	start_time := CURRENT_TIMESTAMP;
	RAISE NOTICE '============================================================';
	RAISE NOTICE '>> Truncating Table: silver.erp_cust_az12';
	RAISE NOTICE '============================================================';
	TRUNCATE TABLE silver.erp_cust_az12;

	RAISE NOTICE '============================================================';
	RAISE NOTICE '>> Inserting Data Into: silver.erp_cust_az12';
	RAISE NOTICE '============================================================';
	
	INSERT INTO silver.erp_cust_az12 (
		cid, 
		bdate, 
		gen
	)
	
	SELECT 
		CASE 
			WHEN cid like 'NAS%' THEN SUBSTRING(cid, 4, LENGTH(cid))
			ELSE cid
		END AS cid,
		
		CASE 
			WHEN bdate > CURRENT_TIMESTAMP THEN NULL
			ELSE bdate
		END AS bdate,
	
		CASE 
			WHEN UPPER(TRIM(gen)) IN ('F', 'FEMALE') THEN 'Female'
			WHEN UPPER(TRIM(gen)) IN ('M', 'MALE') THEN 'Male'
			ELSE 'N/A'
		END AS gen
		
	FROM bronze.erp_cust_az12;
	end_time := CURRENT_TIMESTAMP;
	RAISE NOTICE '>> Load Duration: %', end_time - start_time;
	RAISE NOTICE '------------------------------------------------------------';
	

	start_time := CURRENT_TIMESTAMP;
	RAISE NOTICE '============================================================';
	RAISE NOTICE '>> Truncating Table: silver.erp_loc_a101';
	RAISE NOTICE '============================================================';
	TRUNCATE TABLE silver.erp_loc_a101;

	RAISE NOTICE '============================================================';
	RAISE NOTICE '>> Inserting Data Into: silver.erp_loc_a101';
	RAISE NOTICE '============================================================';
	
	INSERT INTO silver.erp_loc_a101(
		cid, 
		cntry
	)
	SELECT 
		REPLACE(cid, '-', '' ) cid,
		CASE 
			WHEN TRIM(cntry) = 'DE' THEN 'Germany'
			WHEN TRIM(cntry) IN ('US', 'USA') THEN 'United States'
			WHEN TRIM(cntry) = '' OR cntry IS NULL THEN 'N/A'
			ELSE TRIM(cntry)
		END AS cntry
	FROM bronze.erp_loc_a101;
	end_time := CURRENT_TIMESTAMP;
	RAISE NOTICE '>> Load Duration: %', end_time - start_time;
	RAISE NOTICE '------------------------------------------------------------';

	
	start_time := CURRENT_TIMESTAMP;
	RAISE NOTICE '============================================================';
	RAISE NOTICE '>> Truncating Table: silver.erp_px_cat_g1v2';
	RAISE NOTICE '============================================================';
	TRUNCATE TABLE silver.erp_px_cat_g1v2;

	RAISE NOTICE '============================================================';
	RAISE NOTICE '>> Inserting Data Into: silver.erp_px_cat_g1v2';
	RAISE NOTICE '============================================================';
	
	INSERT INTO silver.erp_px_cat_g1v2(
		id,
		cat, 
		subcat, 
		maintenance
	)
	SELECT 
		id, 
		cat, 
		subcat, 
		maintenance
	FROM bronze.erp_px_cat_g1v2;
	end_time := CURRENT_TIMESTAMP;
	RAISE NOTICE '>> Load Duration: %', end_time - start_time;
	RAISE NOTICE '------------------------------------------------------------';



	loading_silver_layer_end := CURRENT_TIMESTAMP;
	RAISE NOTICE '================================================';
	RAISE NOTICE 'Silver Layer load duration: %', loading_silver_layer_end - loading_silver_layer_start;
	RAISE NOTICE '================================================';

	EXCEPTION 
		WHEN OTHERS THEN
		GET STACKED DIAGNOSTICS 
			err_msg = MESSAGE_TEXT, 
			err_code = RETURNED_SQLSTATE;
		
			RAISE NOTICE '================================================';
			RAISE NOTICE 'ERROR OCURRED DURING LOADING BRONZE LAYER';
			RAISE NOTICE 'ERROR MESSAGE: %', err_msg;
			RAISE NOTICE 'ERROR CODE: %', err_code;
			RAISE NOTICE '================================================';

END
$$


