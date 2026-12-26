/*
===============================================================================
Stored Procedure: bronze.load_bronze
===============================================================================
Purpose:
    Loads raw data from CRM and ERP CSV files into the Bronze layer of the
    data warehouse.

Process:
    - Truncates existing tables before loading fresh source data.
    - Imports CSV data using BULK INSERT.
    - Measures individual table load durations and total batch duration.
    - Returns row counts for basic load verification.
    - Handles runtime errors using TRY...CATCH.

Important:
    TRUNCATE TABLE removes all existing rows from the specified table.
    This procedure does not use an explicit transaction, so a failure may
    leave the Bronze layer partially loaded.

Technical review notes:
    - FIRSTROW = 2: Starts importing from the second row. This commonly bypasses CSV headers, but SQL Server does not explicitly interpret the skipped row as a header. 
    - TABLOCK: Requests table-level locking during the bulk import. It can improve loading performance under suitable conditions, but the benefit is workload-dependent. 
    - File paths: The CSV paths are machine-specific. Other users cloning the repository must update them, and SQL Server must have access to the files.
    - CSV formatting: If the files contain quoted fields with embedded commas, consider FORMAT = 'CSV', supported from SQL Server 2017 onward. The existing approach assumes commas act as field delimiters. 
    - Error handling: The CATCH block reports errors but does not rethrow them. This may matter when integrating the procedure with automated ETL pipelines.
===============================================================================
*/

USE DataWareHouse;
GO

CREATE OR ALTER PROCEDURE bronze.load_bronze AS
BEGIN
    -- Store the start and end times for individual table loads and the batch.
    DECLARE @start_time DATETIME, @end_time DATETIME, @batch_start_time DATETIME, @batch_end_time DATETIME;

    BEGIN TRY
        -- Record the start time of the entire Bronze layer load.
        SET @batch_start_time = GETDATE();

        PRINT'====================================';
        PRINT'Loading Bronze Layer';
        PRINT'====================================';

        PRINT'------------------------------------';
        PRINT'Loading CRM Tables';
        PRINT'------------------------------------';

        -- Start timing the customer table load.
        -- NOCOUNT suppresses affected-row messages without affecting SELECT results.
        SET @start_time = GETDATE();
        SET NOCOUNT ON;

        -- Remove existing records before importing the latest source data.
        PRINT'<< Truncating table - bronze.crm_cust_info >>';
        TRUNCATE TABLE bronze.crm_cust_info;

        -- Import the customer CSV file, skipping the header row.
        -- FIELDTERMINATOR specifies comma-separated fields.
        -- TABLOCK requests a table-level lock during the bulk import.
        PRINT'<< Inserting table/data - bronze.crm_cust_info >>';
        BULK INSERT bronze.crm_cust_info
        FROM 'C:\Users\NP2022\OneDrive\Desktop\TS - Technical skills\SQL\sql-data-warehouse-project\datasets\source_crm\cust_info.csv'
        WITH (
            FIRSTROW = 2,
            FIELDTERMINATOR = ',',
            TABLOCK
        );

        -- Calculate and display the elapsed load time in seconds.
        SET @end_time = GETDATE();
        PRINT 'LOAD DURATION: ' + CAST(DATEDIFF(second, @start_time, @end_time) AS NVARCHAR) + 'sec'

        -- Return the total number of records loaded into the table.
        SELECT COUNT(*) AS crm_cust_info
        FROM bronze.crm_cust_info;
        PRINT '>>--------------------------------------------------------<<';


        -- Reload the CRM product information table from its source CSV.
        SET @start_time = GETDATE();
        PRINT'<< Truncating table - bronze.crm_prd_info >>';
        TRUNCATE TABLE bronze.crm_prd_info;
        PRINT'<< Inserting table/data - bronze.crm_prd_info >>';
        BULK INSERT bronze.crm_prd_info
        FROM 'C:\Users\NP2022\OneDrive\Desktop\TS - Technical skills\SQL\sql-data-warehouse-project\datasets\source_crm\prd_info.csv'
        WITH (
            FIRSTROW = 2,
            FIELDTERMINATOR = ',',
            TABLOCK
        );

        -- Report the product table load duration and resulting row count.
        SET @end_time = GETDATE();
        PRINT 'LOAD DURATION: ' + CAST(DATEDIFF(second, @start_time, @end_time) AS NVARCHAR) + 'sec'

        SELECT COUNT(*) AS crm_prd_info
        FROM bronze.crm_prd_info;
        PRINT '>>--------------------------------------------------------<<';


        -- Reload the CRM sales information table from its source CSV.
        SET @start_time = GETDATE();
        PRINT'<< Truncating table - bronze.crm_sls_info >>';
        TRUNCATE TABLE bronze.crm_sls_info;
        PRINT'<< Inserting table/data - bronze.crm_sls_info >>';
        BULK INSERT bronze.crm_sls_info
        FROM 'C:\Users\NP2022\OneDrive\Desktop\TS - Technical skills\SQL\sql-data-warehouse-project\datasets\source_crm\sales_details.csv'
        WITH (
            FIRSTROW = 2,
            FIELDTERMINATOR = ',',
            TABLOCK
        );

        -- Report the sales table load duration and resulting row count.
        SET @end_time = GETDATE();
        PRINT 'LOAD DURATION: ' + CAST(DATEDIFF(second, @start_time, @end_time) AS NVARCHAR) + 'sec'

        SELECT COUNT(*) AS crm_sls_info
        FROM bronze.crm_sls_info;
        PRINT '>>--------------------------------------------------------<<';


        -- Begin loading the ERP source tables.
        PRINT'------------------------------------'
        PRINT'Loading ERP Tables'
        PRINT'------------------------------------'

        -- Reload the ERP customer table from its source CSV.
        SET @start_time = GETDATE();
        PRINT'<< Truncating table - bronze.erp_cust_az12 >>';
        TRUNCATE TABLE bronze.erp_cust_az12;
        PRINT'<< Inserting table/data - bronze.erp_cust_az12 >>';
        BULK INSERT bronze.erp_cust_az12
        FROM 'C:\Users\NP2022\OneDrive\Desktop\TS - Technical skills\SQL\sql-data-warehouse-project\datasets\source_erp\CUST_AZ12.csv'
        WITH (
            FIRSTROW = 2,
            FIELDTERMINATOR = ',',
            TABLOCK
        );

        -- Report the ERP customer table load duration and resulting row count.
        SET @end_time = GETDATE();
        PRINT 'LOAD DURATION: ' + CAST(DATEDIFF(second, @start_time, @end_time) AS NVARCHAR) + 'sec'

        SELECT COUNT(*) AS erp_cust_az12
        FROM bronze.erp_cust_az12;
        PRINT '>>--------------------------------------------------------<<';

        -- Reload the ERP location table from its source CSV.
        SET @start_time = GETDATE();
        PRINT'<< Truncating table - bronze.erp_loc_a101 >>';
        TRUNCATE TABLE bronze.erp_loc_a101
        PRINT'<< Inserting table/data - bronze.erp_loc_a101 >>';
        BULK INSERT bronze.erp_loc_a101
        FROM 'C:\Users\NP2022\OneDrive\Desktop\TS - Technical skills\SQL\sql-data-warehouse-project\datasets\source_erp\LOC_A101.csv'
        WITH (
            FIRSTROW = 2,
            FIELDTERMINATOR = ',',
            TABLOCK
        );

        -- Report the location table load duration and resulting row count.
        SET @end_time = GETDATE();
        PRINT 'LOAD DURATION: ' + CAST(DATEDIFF(second, @start_time, @end_time) AS NVARCHAR) + 'sec'

        SELECT COUNT(*) AS erp_loc_a101
        FROM bronze.erp_loc_a101;
        PRINT '>>--------------------------------------------------------<<';

        -- Reload the ERP product category table from its source CSV.
        SET @start_time = GETDATE();
        PRINT'<< Truncating table - bronze.erp_px_cat_g1v2 >>';
        TRUNCATE TABLE bronze.erp_px_cat_g1v2;
        PRINT'<< Inserting table/data - bronze.erp_px_cat_g1v2 >>';
        BULK INSERT bronze.erp_px_cat_g1v2
        FROM 'C:\Users\NP2022\OneDrive\Desktop\TS - Technical skills\SQL\sql-data-warehouse-project\datasets\source_erp\PX_CAT_G1V2.csv'
        WITH (
            FIRSTROW = 2,
            FIELDTERMINATOR = ',',
            TABLOCK
        );

        -- Report the product category table load duration and resulting row count.
        SET @end_time = GETDATE();
        PRINT 'LOAD DURATION: ' + CAST(DATEDIFF(second, @start_time, @end_time) AS NVARCHAR) + 'sec'

        SELECT COUNT(*) AS erp_px_cat_g1v2
        FROM bronze.erp_px_cat_g1v2;
        PRINT '>>--------------------------------------------------------<<';

        -- Calculate the total elapsed time for the Bronze layer load.
        SET @batch_end_time = GETDATE();
        PRINT'BRONZE LAYER LOAD COMPLETED'
        PRINT'TOTAL BATCH DURATION:' + CAST(DATEDIFF(second, @batch_start_time, @batch_end_time) as NVARCHAR) + 'sec';
        PRINT'TO CLARIFY THE NUMBER OF ROWS IN EACH TABLE CHECK RESULTS';
    END TRY

    -- Display error details if a catchable error occurs during the load.
    BEGIN CATCH
        PRINT'ERROR OCCURED WHILE LOADING BRONZE LAYER';
        PRINT'ERROR MESSAGE:' + ERROR_MESSAGE();
        PRINT'ERROR NO:' + CAST (ERROR_NUMBER() AS NVARCHAR);
        PRINT'ERROR STATE:' + CAST (ERROR_STATE() AS NVARCHAR);

        /*
        Alternative Approach:
        Add THROW; here if the calling application or orchestration pipeline
        must receive the original error and detect the procedure failure.
        The current CATCH block prints the error but does not rethrow it.
        */
    END CATCH

END
GO

-- Execute the stored procedure to initiate the Bronze layer load.
EXEC bronze.load_bronze
GO
