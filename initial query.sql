-- initial query.sql
-- This script sets up the 'DataWarehouse' database in SQL Server.
-- It drops the database if it exists, recreates it, and creates three schemas: bronze, silver, and gold.
-- Use this script to initialize the database for a data warehousing environment.

-- Warning: Running this script if the database is already exists, the whole database will vaninsh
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