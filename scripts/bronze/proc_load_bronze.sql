/*

=================================================================================================
Stored Procedure: Load Bronze Layer ( Source --> Layer) 
=================================================================================================

Script Purpose: 
  This stored procedure loads data into the 'bronze' schema from external CSV files. 
  It performs the following actions: 
    - Truncates the bronze tables before loading data. 
    - Uses the COPY command to load data from csv Files to bronze tables. 

Parameters: 
  None
  This stored procedure does not accept any parameters or return any values. 

Usage example: 
  CALL bronze.load_bronze();

=================================================================================================
*/


CREATE OR REPLACE PROCEDURE bronze.load_bronze()
LANGUAGE plpgsql
AS $$
DECLARE 
	err_msg TEXT;
	err_code TEXT;
	start_time TIMESTAMP; 
	end_time TIMESTAMP;
	loading_bronze_layer_start TIMESTAMP;
	loading_bronze_layer_end TIMESTAMP;
	
	
BEGIN
	loading_bronze_layer_start := CURRENT_TIMESTAMP;
	start_time := CURRENT_TIMESTAMP;
	RAISE NOTICE '===========================================================';
	RAISE NOTICE 'LOADING BRONZE LAYER';
	RAISE NOTICE '===========================================================';

	RAISE NOTICE '-----------------------------------------------------------';
	RAISE NOTICE 'LOADING CRM TABLES';
	RAISE NOTICE '-----------------------------------------------------------';

	start_time := CURRENT_TIMESTAMP;
	RAISE NOTICE ' >> Truncating Table : bronze.crm_cust_info ';
	TRUNCATE TABLE bronze.crm_cust_info;
	
	COPY bronze.crm_cust_info
	FROM 'C:\Users\ergys\OneDrive\Desktop\Data_Engineering_Bootcamp\sql-data-warehouse-project\sql-data-warehouse-project\datasets\source_crm\cust_info.csv'
	WITH (
		FORMAT csv, 
		HEADER TRUE
	);
	end_time := CURRENT_TIMESTAMP;
	RAISE NOTICE ' >> Load duration: %', end_time - start_time;
	RAISE NOTICE '-----------------------------------------------------------';

	
	start_time := CURRENT_TIMESTAMP;
	RAISE NOTICE ' >> Truncating Table : bronze.crm_prd_info';
	TRUNCATE TABLE bronze.crm_prd_info;
	
	COPY bronze.crm_prd_info
	FROM 'C:\Users\ergys\OneDrive\Desktop\Data_Engineering_Bootcamp\sql-data-warehouse-project\sql-data-warehouse-project\datasets\source_crm\prd_info.csv'
	WITH (
		FORMAT csv, 
		HEADER TRUE
	);
	end_time := CURRENT_TIMESTAMP;
	RAISE NOTICE ' >> Load duration: %', end_time - start_time;
	RAISE NOTICE '-----------------------------------------------------------';

	
	start_time := CURRENT_TIMESTAMP;
	RAISE NOTICE ' >> Truncating Table : bronze.crm_sales_details';
	TRUNCATE TABLE bronze.crm_sales_details;
	
	COPY bronze.crm_sales_details
	FROM 'C:\Users\ergys\OneDrive\Desktop\Data_Engineering_Bootcamp\sql-data-warehouse-project\sql-data-warehouse-project\datasets\source_crm\sales_details.csv'
	WITH (
		FORMAT csv, 
		HEADER TRUE
	);
	end_time := CURRENT_TIMESTAMP;
	RAISE NOTICE ' >> Load duration: %', end_time - start_time;
	RAISE NOTICE '-----------------------------------------------------------';

	

	RAISE NOTICE '-----------------------------------------------------------';
	RAISE NOTICE 'LOADING ERP TABLES';
	RAISE NOTICE '-----------------------------------------------------------';

	
	start_time := CURRENT_TIMESTAMP;
	RAISE NOTICE ' >> Truncating Table : bronze.erp_cust_az12 ';
	TRUNCATE TABLE bronze.erp_cust_az12;
	
	COPY bronze.erp_cust_az12
	FROM 'C:\Users\ergys\OneDrive\Desktop\Data_Engineering_Bootcamp\sql-data-warehouse-project\sql-data-warehouse-project\datasets\source_erp\CUST_AZ12.csv'
	WITH (
		FORMAT csv, 
		HEADER TRUE
	);
	end_time := CURRENT_TIMESTAMP;
	RAISE NOTICE ' >> Load duration: %', end_time - start_time;
	RAISE NOTICE '-----------------------------------------------------------';

	
	start_time := CURRENT_TIMESTAMP;
	RAISE NOTICE ' >> Truncating Table : bronze.erp_loc_a101';
	TRUNCATE TABLE bronze.erp_loc_a101;
	
	COPY bronze.erp_loc_a101
	FROM 'C:\Users\ergys\OneDrive\Desktop\Data_Engineering_Bootcamp\sql-data-warehouse-project\sql-data-warehouse-project\datasets\source_erp\LOC_A101.csv'
	WITH (
		FORMAT csv, 
		HEADER TRUE
	);
	end_time := CURRENT_TIMESTAMP;
	RAISE NOTICE ' >> Load duration: %', end_time - start_time;
	RAISE NOTICE '-----------------------------------------------------------';
	
	start_time := CURRENT_TIMESTAMP;
	RAISE NOTICE ' >> Truncating Table : bronze.erp_px_cat_g1v2';
	TRUNCATE TABLE bronze.erp_px_cat_g1v2;
	
	COPY bronze.erp_px_cat_g1v2
	FROM 'C:\Users\ergys\OneDrive\Desktop\Data_Engineering_Bootcamp\sql-data-warehouse-project\sql-data-warehouse-project\datasets\source_erp\PX_CAT_G1V2.csv'
	WITH (
		FORMAT csv, 
		HEADER TRUE
	);
	end_time := CURRENT_TIMESTAMP;
	RAISE NOTICE ' >> Load duration: %', end_time - start_time;
	RAISE NOTICE '-----------------------------------------------------------';



	loading_bronze_layer_end := CURRENT_TIMESTAMP;
	RAISE NOTICE '================================================';
	RAISE NOTICE 'Bronze Layer load duration: %', loading_bronze_layer_end - loading_bronze_layer_start;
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

END;
$$;
