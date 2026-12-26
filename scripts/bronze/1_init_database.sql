/*
================================================
Creating Database 'DataWareHouse' and Schemas
================================================
PURPOSE: 
Purpose is to create a database after checking it it already exists, if it does it droped and recreated. 
Also it creates 3 schemas named: bronze, silver and gold within the database

WARNING:
Running this will drop the entire 'Datawarehouse' database if it exists. The entire data within the database will be deleted. 
Proceed with caution and ensure you have backups before running.

*/

-- Understand with an example the core heirarchy:Think of this relational database like a cabinet

--• Server / Instance: The entire filing cabinet.
--• Database: A single drawer inside that cabinet (e.g., SalesDB or HR_System). It holds physical data files, transaction logs, and security boundaries.
--• Schema: Separate folders inside that drawer (e.g., Sales, HR, dbo). A single database can contain multiple schemas.
--• Database Objects: The actual files inside those folders—such as tables, views, stored procedures, and functions.
USE master;
GO 

-- Dropping and recreating the database DataWareHouse: 
-- Check whether the database exists before attempting to drop it.
/*
    Switch the database to SINGLE_USER mode to allow only one
    user connection at a time.

    WITH ROLLBACK IMMEDIATE disconnects other sessions and rolls
    back incomplete transactions without waiting for them to finish.

    Permanently remove the database if it exists.
*/
IF EXISTS (SELECT * FROM sys.databases where name='DataWareHouse')
BEGIN
    ALTER DATABASE DataWareHouse SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE DataWareHouse;
END;

-- End the current batch in tools that support the GO batch separator.
GO

/*
    Topic: Creating a Data Warehouse and Its Schemas

    Purpose:
    Creates the DataWareHouse database and establishes three schemas
    (bronze, silver and gold) based on the Medallion Architecture.

    Each schema represents a different stage of data processing,
    from raw source data to business-ready information.
*/

-- Create the database that will contain the data warehouse.
CREATE DATABASE DataWareHouse;
GO

-- Switch the current database context to DataWareHouse.
USE DataWareHouse;
Go

/*
    Bronze Layer (Raw Data):
    Stores data ingested from source systems in its original
    or minimally modified form.
*/
CREATE SCHEMA bronze;
GO

/*
    Silver Layer (Refined Data):
    Stores cleaned, validated and transformed data to improve
    data quality and consistency.
*/
CREATE SCHEMA silver;
GO

/*
    Gold Layer (Business-Ready Data):
    Stores curated and aggregated data designed for reporting,
    business intelligence and analytical purposes.
*/
CREATE SCHEMA gold;
GO
