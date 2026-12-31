
-- CLEAN [bronze].[crm_cust_info] AND LOAD INTO TABLE [silver].[crm_cust_info]
-- Check for Nulls or Duplicates in Primary Key 
-- Expectation: No result 

SELECT cst_id,
COUNT(*)
FROM bronze.crm_cust_info
GROUP BY cst_id
HAVING COUNT(*) > 1 OR cst_id IS NULL;


-- DATA TRANSFORMATIONS AND DATA CLEANSING
SELECT *
FROM(
	SELECT *, 
	ROW_NUMBER() OVER (PARTITION BY cst_id order by cst_create_date DESC) as flag_last
	FROM bronze.crm_cust_info
	WHERE cst_id IS NOT NULL
)T WHERE flag_last = 1

-- Check for unwanted spaces
-- Expectations are for no result 
SELECT cst_firstname 
FROM bronze.crm_cust_info
WHERE cst_firstname != TRIM(cst_firstname);


-- To check data consistency in columns of marital status and gender 
SELECT DISTINCT cst_gndr
FROM bronze.crm_cust_info;

SELECT DISTINCT [cst_marital_status]
FROM bronze.crm_cust_info;

SELECT cst_id
from bronze.crm_cust_info
where cst_marital_status not in ('M', 'S') or 
	cst_gndr not in ('M', 'F');


-- consolidated code 
INSERT INTO silver.crm_cust_info(
cst_id,
cst_key,
cst_firstname,
cst_lastname,
cst_marital_status,
cst_gndr,
cst_create_date)

SELECT 
cst_id,
cst_key,
TRIM(cst_firstname) as cst_firstname,
TRIM(cst_lastname) as cst_lastname,
CASE WHEN UPPER(TRIM(cst_marital_status)) = 'M' THEN 'MARRIED'
	 WHEN UPPER(TRIM(cst_marital_status)) = 'S' THEN 'SINGLE'
	 ELSE 'n/a'
END cst_marital_status,
CASE WHEN UPPER(TRIM(cst_gndr)) = 'F' THEN 'FEMALE'
	 WHEN UPPER(TRIM(cst_gndr)) = 'M' THEN 'MALE'
	 ELSE 'n/a'
END cst_gndr,
cst_create_date
FROM(
	SELECT *, 
	ROW_NUMBER() OVER (PARTITION BY cst_id order by cst_create_date DESC) as flag_last
	FROM bronze.crm_cust_info
	WHERE cst_id IS NOT NULL
)t WHERE flag_last = 1;

-- After insertion of clean data from bronze sheet to silver sheet we can check it in silver 

SELECT cst_id,
COUNT(*)
FROM silver.crm_cust_info
GROUP BY cst_id
HAVING COUNT(*) > 1 OR cst_id IS NULL;

-- Check for unwanted spaces
-- Expectations are for no result 
SELECT cst_firstname 
FROM silver.crm_cust_info
WHERE cst_firstname != TRIM(cst_firstname);


-- To check data consistency in columns of marital status and gender 
SELECT DISTINCT cst_gndr
FROM silver.crm_cust_info;

SELECT DISTINCT cst_marital_status
FROM silver.crm_cust_info;

-- Whole Table 
SELECT * 
FROM silver.crm_cust_info

----------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------

-- CLEAN TABLE [bronze].[crm_prd_info] AND LOAD INTO TABLE [silver].[crm_prd_info]
-- CHECK FOR NULLS OE DUPLICATES IN PK 
SELECT prd_id,
	   COUNT(*)
FROM bronze.crm_prd_info
GROUP BY prd_id
HAVING COUNT(*) > 1 OR prd_id IS NULL;

-- CHECK FOR UNWANTED SPACES 
SELECT prd_nm
FROM bronze.crm_prd_info  
WHERE prd_nm != TRIM(prd_nm)

-- CHECK FOR NULLS OR NEGATIVE NUMBERS IN PRODUCT COST COLUMN 
SELECT prd_cost
FROM bronze.crm_prd_info
WHERE	prd_cost < 0 OR prd_cost IS NULL 

-- CHECK DATA CONSISTENCY IN COLUMN prd_line
SELECT DISTINCT prd_line
FROM bronze.crm_prd_info;
/*
 CHECK FOR INVALID DATE ORDERS 
 END DATE MUST NOT BE EARLIER THAN THE START DATE 
 FOR SUCH COMPLEX TRANFORMATIONS WE CAN NARROW TO FEWER RESULTS AND BRAINSTORM OUR SOLUTION APPROACHS ON THEM
 FOR THIS IF WE CONSIDER THE REAL WORLD SCENARIO WE SHOULD DISCUSS WITH THE SOUCE AND CONFIRM THE LOGIC 
 HERE WE WILL TAKE THE NEXT DAY START DATE AND CONSIDER IT AS THE END DATE FOR THE FISRT DAY
 SOLN LOGIC: END DATE = START DATE OF THE NEXT RECORD WITHIN THE SAME RECORD/ PRODUCT - 1 
*/
SELECT TOP(100) *
FROM bronze.crm_prd_info
WHERE prd_end_dt < prd_start_dt;

SELECT *,
LEAD(prd_start_dt) OVER (PARTITION BY prd_key ORDER BY prd_start_dt ASC) AS prd_end_dt_test
FROM bronze.crm_prd_info
WHERE prd_key IN ('AC-HE-HL-U509-R', 'AC-HE-HL-U509')


-- CONSOLIDATED CODE 
INSERT INTO silver.crm_prd_info(
prd_id,
cat_id,
prd_key,
prd_nm,
prd_cost,
prd_line,
prd_start_dt,
prd_end_dt
)
SELECT 
	prd_id,
	REPLACE(SUBSTRING(prd_key, 1, 5), '-', '_') as cat_id,
	SUBSTRING(prd_key, 7, LEN(prd_key)) as prd_key,
	prd_nm,
	ISNULL(prd_cost, 0) AS prd_cost,
	-- THIS QUICK FORM CAN BE USED WHILE MAPPING 
	CASE UPPER(TRIM(prd_line))
		 WHEN 'M' THEN 'Mountain'
		 WHEN 'R' THEN 'Road'
		 WHEN 'S' THEN 'Other Sales'
		 WHEN 'T' THEN 'Touring'
	ELSE 'n/a'
	END AS prd_line,
	CAST(prd_start_dt AS DATE) AS prd_start_dt,
	CAST(LEAD(prd_start_dt) OVER (PARTITION BY prd_key ORDER BY prd_start_dt ASC) - 1 AS DATE) AS prd_end_dt
FROM bronze.crm_prd_info

-- After insertion of clean data from bronze sheet to silver sheet we can check it in silver 

SELECT prd_id,
COUNT(*)
FROM silver.crm_prd_info
GROUP BY prd_id
HAVING COUNT(*) > 1 OR prd_id IS NULL;

-- CLARIFICATIONS: Check for unwanted spaces
-- CLARIFICATIONS: Expectations are for no result 
SELECT prd_nm 
FROM silver.crm_prd_info
WHERE prd_nm != TRIM(prd_nm);


-- CLARIFICATIONS: To check NULLS or NEGATIVE values  
SELECT prd_cost
FROM silver.crm_prd_info
WHERE prd_cost < 0 or prd_cost IS NULL;

-- CLARIFICATIONS: CONSISTENCY 
SELECT DISTINCT prd_line
FROM silver.crm_prd_info;

-- CLARIFICATIONS: Whole Table 
SELECT * 
FROM silver.crm_prd_info

----------------------------------------------------------------------------------------
----------------------------------------------------------------------------------------

-- CLEAN TABLE [bronze].[crm_sls_info] AND LOAD INTO TABLE [silver].[crm_sls_info]

-- Check for Invalid Dates and also in this scenario the length of the date must be 8
-- We can also check the range acc to our buisness scenarios
-- Note: We cannot be casting INT as date so we have to convert INT to VARCHAR first then convert to DATE 
SELECT 
NULLIF(sls_order_dt, 0) sls_order_dt
FROM bronze.crm_sls_info
WHERE sls_order_dt <= 0 OR LEN(sls_order_dt) != 8
-- Checking invalid date orders 
-- Preferably No Results
SELECT *
FROM bronze.crm_sls_info
WHERE sls_order_dt > sls_ship_dt OR 
	  sls_order_dt > sls_due_dt

-- The Buisness Rules also needs to be checked for better results
-- If sales is -ve, 0, or null derive it using qty and price
SELECT DISTINCT
sls_sales as old_sls_sales,
sls_quantity,
sls_price as old_sls_price,
CASE WHEN sls_sales IS NULL OR sls_sales <= 0 OR sls_sales != sls_quantity * ABS(sls_price)
		  THEN sls_quantity * ABS(sls_price)
	 ELSE sls_sales
END AS sls_sales,

CASE WHEN sls_price IS NULL OR sls_price <= 0 
		  THEN sls_sales / NULLIF(sls_quantity, 0)
	 ELSE sls_price
END AS sls_price
FROM bronze.crm_sls_info
WHERE sls_sales != sls_quantity * sls_price
OR sls_sales IS NULL OR sls_price IS NULL OR sls_price IS NULL 
OR sls_sales <= 0 OR sls_quantity <= 0 OR sls_price <= 0
ORDER BY sls_sales, sls_quantity, sls_price




-- Consolidated Code
INSERT TABLE silver.crm_sales_info(
	sls_ord_num NVARCHAR(50),
	sls_prd_key NVARCHAR(50),
	sls_cust_dt INT, 
	sls_order_dt INT, 
	sls_ship_dt INT, 
	sls_due_dt INT, 
	sls_sales INT, 
	sls_quantity INT, 
	sls_price INT,
	dwh_create_date DATETIME2 DEFAULT GETDATE()
);
SELECT 
sls_ord_num,
sls_prd_key,
sls_cust_id, 
sls_order_dt,
CASE WHEN sls_order_dt = 0 OR LEN(sls_order_dt) != 8 THEN NULL
	 ELSE CAST(CAST(sls_order_dt AS VARCHAR) AS DATE) 
END sls_order_dt,
sls_ship_dt,
sls_due_dt,
CASE WHEN sls_sales IS NULL OR sls_sales <= 0 OR sls_sales != sls_quantity * ABS(sls_price)
		  THEN sls_quantity * ABS(sls_price)
	 ELSE sls_sales
END AS sls_sales,
sls_quantity,
CASE WHEN sls_price IS NULL OR sls_price <= 0 
		  THEN sls_sales / NULLIF(sls_quantity, 0)
	 ELSE sls_price
END AS sls_price
FROM bronze.crm_sls_info
-- Check 
-- WHERE sls_ord_num != TRIM(sls_ord_num)
-- WHERE sls_prd_key NOT IN (SELECT prd_key FROM silver.crm_prd_info)
