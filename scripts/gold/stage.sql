/*
=======================================================================
Script: scripts/gold/initialize.sql
Purpose: Materialize gold-layer dimensional views (customers, products) and
	 the fact_sales view that power analytics and reporting.
Usage : Run after silver data is refreshed to expose curated star-schema
	entities for BI tooling and downstream SQL notebooks.
Notes : Filters historical product records and harmonizes keys via joins
	on silver transformations.
=======================================================================
*/

CREATE VIEW gold.dim_customers as
SELECT 
	ROW_NUMBER() OVER(ORDER BY ci.cst_id) as customer_key,
	ci.cst_id as customer_id,
	ci.cst_key as customer_number,
	ci.cst_firstname as first_name,
	ci.cst_lastname as last_name,
	CASE WHEN ci.cst_gndr != 'n/a' THEN ci.cst_gndr
		 ELSE COALESCE(ca.gen, 'n/a')
	END AS gender,
	ci.cst_marital_status as marital_status,
	ci.cst_create_date as create_date,
	ca.bdate as birthdate,
	la.cntry as country
FROM silver.crm_cust_info ci
LEFT JOIN silver.erp_cust_az12 ca
ON		  ci.cst_key = ca.cid
LEFT JOIN silver.erp_loc_a101 la
ON		  ci.cst_key = la.cid


-- product view
CREATE OR ALTER VIEW gold.dim_products as
SELECT
ROW_NUMBER() OVER(ORDER BY pn.prd_start_dt, pn.prd_key) as product_key,
pn.prd_id as product_id,
pn.prd_key as product_number,
pn.prd_nm as product_name,
pn.cat_id as category_id,
pc.cat as category,
pc.subcat as subcategory,
pc.maintenance,
pn.prd_cost as product_cost,
pn.prd_line as 'product line',
pn.prd_start_dt as 'product start date'
FROM silver.crm_prd_info pn
LEFT JOIN silver.erp_px_cat_g1v2 pc
ON		  pn.cat_id = pc.id
WHERE prd_end_dt IS NULL -- Filter out all historical data


-- sales table
CREATE OR ALTER VIEW gold.fact_sales AS
SELECT
sd.sls_ord_num as order_number,
pr.product_key,
cu.customer_key,
sd.sls_order_dt as order_date,
sd.sls_ship_dt as shipping_date,
sd.sls_due_dt as due_date,
sd.sls_sales as sales_amount,
sd.sls_quantity as quantity,
sd.sls_price as price
FROM silver.crm_sales_details sd
LEFT JOIN gold.dim_products as pr
ON sd.sls_prd_key = pr.product_number
LEFT JOIN gold.dim_customers as cu
ON sd.sls_cust_id = cu.customer_id