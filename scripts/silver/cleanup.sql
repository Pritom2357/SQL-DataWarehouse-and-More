/*
=======================================================================
Script: scripts/silver/cleanup.sql
Purpose: Profile bronze customer data to diagnose quality issues and
	 prototype cleansing logic prior to silver layer promotion.
Usage : Run ad-hoc during data wrangling to inspect duplicates, whitespace,
	and standardization rules before codifying them in stored procs.
Notes : Complements the productionized transformations in entry.sql by
	surfacing investigative queries and reference patterns.
=======================================================================
*/

-- See if the primary key has duplicates

SELECT 
cst_id,
COUNT(*)
FROM bronze.crm_cust_info
GROUP BY cst_id
HAVING COUNT(*) > 1 OR cst_id IS NULL;


-- Inspect the column with problems

-- Take the best (latest for this) data
SELECT
*,
ROW_NUMBER() OVER (PARTITION BY cst_id ORDER BY cst_create_date DESC) as flag_last
FROM bronze.crm_cust_info
WHERE cst_id = 29466

-- Check for unwanted spaces
SELECT
cst_firstname
FROM bronze.crm_cust_info
WHERE cst_firstname != TRIM(cst_firstname)

-- fix unwanted spaces
SELECT 
cst_id,
TRIM(cst_firstname),
TRIM(cst_lastname)
FROM
(
SELECT
cst_id,
cst_firstname,
cst_lastname
FROM bronze.crm_cust_info
WHERE cst_firstname != TRIM(cst_firstname) OR cst_lastname != TRIM(cst_lastname)
) t

-- final cleanup
SELECT 
cst_id,
cst_key,
TRIM(cst_firstname),
TRIM(cst_lastname),
CASE WHEN UPPER(TRIM(cst_gndr))='F' THEN 'Female' -- Data Standarization & consistency
	 WHEN UPPER(TRIM(cst_gndr))='M' THEN 'Male'
	 ELSE 'n/a'
END cst_gndr,
CASE WHEN UPPER(TRIM(cst_marital_status))='S' THEN 'Single' -- Data Standarization & consistency
	 WHEN UPPER(TRIM(cst_marital_status))='M' THEN 'Married'
	 ELSE 'n/a'
END cst_marital_status,
cst_create_date
FROM
(
SELECT
*,
ROW_NUMBER() OVER (PARTITION BY cst_id ORDER BY cst_create_date DESC) as flag_last
FROM bronze.crm_cust_info
WHERE cst_id IS NOT NULL
) t WHERE flag_last = 1