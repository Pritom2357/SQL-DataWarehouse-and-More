/*
=======================================================================
Script: scripts/bronze/bulk insert.sql
Purpose: Load raw CRM and ERP CSV extracts into bronze staging tables using
	 high-throughput BULK INSERT operations.
Usage : Execute to refresh the bronze layer after landing new source files.
Notes : Assumes local file paths for the CSV assets and truncates staging
	tables prior to ingest. Logged duration aids operational monitoring.
=======================================================================
*/

CREATE OR ALTER PROCEDURE bronze.load_bronze AS
BEGIN
	DECLARE @start_time DATETIME, @end_time DATETIME;
	BEGIN TRY
		PRINT('Loading the Bronze Layer')

		SET @start_time = GETDATE();
		TRUNCATE TABLE bronze.crm_cust_info

		BULK INSERT bronze.crm_cust_info
		FROM  'C:\Users\Pritom\OneDrive\文档\SQL Server Management Studio 21\Data Warehouse\datasets\source_crm\cust_info.csv'
		WITH (
			FIRSTROW = 2,
			FIELDTERMINATOR = ',',
			TABLOCK
		);
		


		TRUNCATE TABLE bronze.crm_prd_info

		BULK INSERT bronze.crm_prd_info
		FROM  'C:\Users\Pritom\OneDrive\文档\SQL Server Management Studio 21\Data Warehouse\datasets\source_crm\prd_info.csv'
		WITH (
			FIRSTROW = 2,
			FIELDTERMINATOR = ',',
			TABLOCK
		);


		TRUNCATE TABLE bronze.crm_sales_details

		BULK INSERT bronze.crm_sales_details
		FROM  'C:\Users\Pritom\OneDrive\文档\SQL Server Management Studio 21\Data Warehouse\datasets\source_crm\sales_details.csv'
		WITH (
			FIRSTROW = 2,
			FIELDTERMINATOR = ',',
			TABLOCK
		);



		TRUNCATE TABLE bronze.erp_loc_a101

		BULK INSERT bronze.erp_loc_a101
		FROM  'C:\Users\Pritom\OneDrive\文档\SQL Server Management Studio 21\Data Warehouse\datasets\source_erp\loc_a101.csv'
		WITH (
			FIRSTROW = 2,
			FIELDTERMINATOR = ',',
			TABLOCK
		);


		TRUNCATE TABLE bronze.erp_cust_az12

		BULK INSERT bronze.erp_cust_az12
		FROM  'C:\Users\Pritom\OneDrive\文档\SQL Server Management Studio 21\Data Warehouse\datasets\source_erp\cust_az12.csv'
		WITH (
			FIRSTROW = 2,
			FIELDTERMINATOR = ',',
			TABLOCK
		);



		TRUNCATE  TABLE bronze.erp_px_cat_g1v2

		BULK INSERT bronze.erp_px_cat_g1v2
		FROM  'C:\Users\Pritom\OneDrive\文档\SQL Server Management Studio 21\Data Warehouse\datasets\source_erp\px_cat_g1v2.csv'
		WITH (
			FIRSTROW = 2,
			FIELDTERMINATOR = ',',
			TABLOCK
		);
		SET @end_time = GETDATE();

		PRINT('Load Duration: ' + CAST(DATEDIFF(second, @start_time, @end_time) AS NVARCHAR))
	END TRY
	BEGIN CATCH
		PRINT('================================');
		PRINT('Error occured while loading Bronze Layer: ' + ERROR_MESSAGE());
		PRINT('================================');
	END CATCH
END

EXEC bronze.load_bronze