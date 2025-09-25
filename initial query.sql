/*
=======================================================================
Script: initial query.sql
Purpose: Recreate the 'DataWarehouse' database and bootstrap the Medallion
	 schemas (bronze, silver, gold) for downstream processing layers.
Usage : Run in the master database context when you need a clean rebuild of
	the warehouse environment.
Caution: This script force-drops the existing 'DataWarehouse' database and
	 will permanently remove all objects and data within it.
=======================================================================
*/
USE master;
GO

IF EXISTS (SELECT 1 FROM sys.databases WHERE name = 'DataWarehouse')
BEGIN
	ALTER DATABASE DataWarehouse SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
	DROP DATABASE DataWarehouse
END;
GO

CREATE DATABASE DataWarehouse;
GO

USE DataWarehouse;
GO

CREATE SCHEMA bronze;
GO
CREATE SCHEMA silver;
GO
CREATE SCHEMA gold;
GO