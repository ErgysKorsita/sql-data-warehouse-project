/*
===============================================================================
Performance Analysis (Year-over-Year, Month-over-Month)
===============================================================================
Purpose:
    - To measure the performance of products, customers, or regions over time.
    - For benchmarking and identifying high-performing entities.
    - To track yearly trends and growth.
===============================================================================
*/

WITH yearly_product_sales AS(
	SELECT 
		EXTRACT( YEAR FROM f.order_date) AS order_year, 
		p.product_name, 
		SUM(f.sales_amount) AS current_sales
	FROM gold.fact_sales f 
	LEFT JOIN gold.dim_products p 
	ON f.product_number = p.product_number
	WHERE f.order_date IS NOT NULL
	GROUP BY order_year, p.product_name
)

SELECT 
	order_year, 
	product_name, 
	current_sales,
	AVG(current_sales) OVER (PARTITION BY product_name) AS average_sales,
	current_sales - AVG(current_sales) OVER (PARTITION BY product_name) AS diff_avg,
	CASE WHEN current_sales - AVG(current_sales) OVER (PARTITION BY product_name) > 0 THEN 'Above Avg'
		 WHEN current_sales - AVG(current_sales) OVER (PARTITION BY product_name) < 0 THEN 'Below Avg'
		 ELSE 'Avg'
	END avg_change,
	LAG(current_sales) OVER (PARTITION BY product_name ORDER BY order_year) AS previous_year_sales,
	current_sales - LAG(current_sales) OVER (PARTITION BY product_name ORDER BY order_year) AS diff_previous_year,
	CASE WHEN current_sales - LAG(current_sales) OVER (PARTITION BY product_name) > 0 THEN 'Increase'
		 WHEN current_sales - LAG(current_sales) OVER (PARTITION BY product_name) < 0 THEN 'Decrease'
		 ELSE 'No change'
	END previous_year_change,
FROM yearly_product_sales
ORDER BY product_name, order_year
