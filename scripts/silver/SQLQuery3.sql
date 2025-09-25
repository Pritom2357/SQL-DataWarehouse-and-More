/*
=======================================================================
Script: scripts/silver/SQLQuery3.sql
Purpose: Quick sanity checks to sample the top records from each bronze
	 staging table after ingestion or transformation routines.
Usage : Run ad-hoc during development to validate that bronze loads
	succeeded and schemas match expectations.
Notes : Tweak TOP filters or add WHERE clauses as needed for debugging.
=======================================================================
*/

SELECT TOP (10) * FROM [DataWarehouse].[bronze].[crm_cust_info]
SELECT TOP (10) * FROM [DataWarehouse].[bronze].[crm_prd_info]
SELECT TOP (10) * FROM [DataWarehouse].[bronze].[crm_sales_details]
SELECT TOP (10) * FROM [DataWarehouse].[bronze].erp_cust_az12
SELECT TOP (10) * FROM [DataWarehouse].[bronze].erp_loc_a101
SELECT TOP (10) * FROM [DataWarehouse].[bronze].erp_px_cat_g1v2