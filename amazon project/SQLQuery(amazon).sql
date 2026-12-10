CREATE DATABASE [prime_cart_sessions_cleaned_final1.csv];

USE [prime_cart_sessions_cleaned_final1.csv];
DROP TABLE IF EXISTS dbo.prime_cart_sessions_stage;

CREATE TABLE dbo.prime_cart_sessions_stage (
    Session_ID VARCHAR(50) NULL,
    User_ID VARCHAR(50) NULL,
    Session_Date VARCHAR(50) NULL,
    Prime_Member_Status VARCHAR(50) NULL,
    Device_Type VARCHAR(50) NULL,
    Traffic_Source VARCHAR(50) NULL,
    Session_Duration_Mins VARCHAR(50) NULL,
    Items_in_Cart VARCHAR(50) NULL,
    Total_Cart_Value VARCHAR(50) NULL,
    Drop_off_Stage VARCHAR(50) NULL
);
BULK INSERT dbo.prime_cart_sessions_stage
FROM 'C:\Users\shubh\Downloads\amazon data\final data\prime_cart_sessions_cleaned_final1.csv'
WITH (
    FORMAT = 'CSV',
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '0x0d0a',
    MAXERRORS = 50,
    TABLOCK
);

-- Print total rows in staging
SELECT COUNT(*) AS total_rows
FROM dbo.prime_cart_sessions_stage

-- Print sample rows from staging
SELECT TOP 20 *
FROM dbo.prime_cart_sessions_stage;

-- Insert from staging into final table
INSERT INTO dbo.prime_cart_sessions_stage (
    Session_ID,
    User_ID,
    Session_Date,
    Prime_Member_Status,
    Device_Type,
    Traffic_Source,
    Session_Duration_Mins,
    Items_in_Cart,
    Total_Cart_Value,
    Drop_off_Stage
    )
    SELECT
    LTRIM(RTRIM(Session_ID)),
    LTRIM(RTRIM(User_ID)),
    COALESCE(
        TRY_CONVERT(DATE, LTRIM(RTRIM(Session_Date)), 103),
        TRY_CONVERT(DATE, LTRIM(RTRIM(Session_Date)), 101),
        TRY_CAST(LTRIM(RTRIM(Session_Date)) AS DATE)
    ),
    LTRIM(RTRIM(Prime_Member_Status)),
    LTRIM(RTRIM(Device_Type)),
    LTRIM(RTRIM(Traffic_Source)),
    TRY_CAST(NULLIF(LTRIM(RTRIM(Session_Duration_Mins)), '') AS FLOAT),
    TRY_CAST(NULLIF(LTRIM(RTRIM(Items_in_Cart)), '') AS INT),
    TRY_CAST(NULLIF(LTRIM(RTRIM(Total_Cart_Value)), '') AS FLOAT),
    LTRIM(RTRIM(Drop_off_Stage))
    FROM dbo.prime_cart_sessions_stage;

-- Check final table count and any failed date conversions
SELECT
    COUNT(*) AS final_row_count,
    SUM(CASE WHEN Session_Date IS NULL THEN 1 ELSE 0 END) AS null_dates
FROM dbo.prime_cart_sessions_stage;

-- Print top 15 rows from final table
SELECT TOP 15 *
FROM dbo.prime_cart_sessions_stage;

-- Drop-Off Stage Breakdown & Cart Value at Risk
SELECT
    Drop_off_Stage,
    COUNT(*) AS sessions_count,
    CAST(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER () AS DECIMAL(5, 2)) AS pct_of_sessions,
    CAST(SUM(ISNULL(TRY_CAST(Total_Cart_Value AS FLOAT), 0)) AS DECIMAL(12, 2)) AS total_cart_value,
    CAST(AVG(TRY_CAST(Total_Cart_Value AS FLOAT)) AS DECIMAL(10, 2)) AS avg_cart_value
FROM dbo.prime_cart_sessions_stage
GROUP BY Drop_off_Stage
ORDER BY sessions_count DESC;

-- Prime vs. Non-Prime Comparison
SELECT
    Prime_Member_Status,
    Drop_off_Stage,
    COUNT(*) AS sessions_count,
    CAST(SUM(ISNULL(TRY_CAST(Total_Cart_Value AS FLOAT), 0)) AS DECIMAL(12, 2)) AS total_cart_value,
    CAST(AVG(TRY_CAST(Total_Cart_Value AS FLOAT)) AS DECIMAL(10, 2)) AS avg_cart_value
FROM dbo.prime_cart_sessions_stage
GROUP BY Prime_Member_Status, Drop_off_Stage
ORDER BY Prime_Member_Status, sessions_count DESC;


-- Drop-Off Stage by Device Type & Traffic Source
SELECT
    Device_Type,
    Traffic_Source,
    Drop_off_Stage,
    COUNT(*) AS sessions_count,
    CAST(SUM(ISNULL(TRY_CAST(Total_Cart_Value AS FLOAT), 0)) AS DECIMAL(12, 2)) AS total_cart_value,
    CAST(AVG(TRY_CAST(Total_Cart_Value AS FLOAT)) AS DECIMAL(10, 2)) AS avg_cart_value
FROM dbo.prime_cart_sessions_stage
GROUP BY Device_Type, Traffic_Source, Drop_off_Stage
ORDER BY total_cart_value DESC;

-- Cart Size & Session Duration by Drop-Off Stage
SELECT
    Drop_off_Stage,
    COUNT(*) AS sessions_count,
    CAST(AVG(TRY_CAST(NULLIF(LTRIM(RTRIM(CAST(Session_Duration_Mins AS VARCHAR(50)))), '') AS FLOAT)) AS DECIMAL(10, 2)) AS avg_duration_mins,
    CAST(AVG(TRY_CAST(NULLIF(LTRIM(RTRIM(CAST(Items_in_Cart AS VARCHAR(50)))), '') AS FLOAT)) AS DECIMAL(10, 2)) AS avg_items_in_cart,
    CAST(AVG(TRY_CAST(NULLIF(REPLACE(LTRIM(RTRIM(CAST(Total_Cart_Value AS VARCHAR(50)))), ',', ''), '') AS FLOAT)) AS DECIMAL(10, 2)) AS avg_cart_value
FROM dbo.prime_cart_sessions_stage
GROUP BY Drop_off_Stage
ORDER BY avg_cart_value DESC;

-- Monthly Abandonment & Cart Value Trend
SELECT
    FORMAT(TRY_CONVERT(DATE, Session_Date), 'yyyy-MM') AS session_month,
    COUNT(*) AS sessions_count,
    CAST(SUM(ISNULL(TRY_CAST(NULLIF(REPLACE(LTRIM(RTRIM(CAST(Total_Cart_Value AS VARCHAR(50)))), ',', ''), '') AS FLOAT), 0)) AS DECIMAL(12, 2)) AS total_cart_value,
    CAST(AVG(TRY_CAST(NULLIF(REPLACE(LTRIM(RTRIM(CAST(Total_Cart_Value AS VARCHAR(50)))), ',', ''), '') AS FLOAT)) AS DECIMAL(10, 2)) AS avg_cart_value
FROM dbo.prime_cart_sessions_stage
GROUP BY FORMAT(TRY_CONVERT(DATE, Session_Date), 'yyyy-MM')
ORDER BY session_month;

-- Top Drop-Off Stages by Total Cart Value at Risk
SELECT
    Drop_off_Stage,
    COUNT(*) AS sessions_count,
    CAST(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER () AS DECIMAL(5, 2)) AS session_share_pct,
    CAST(SUM(ISNULL(TRY_CAST(NULLIF(REPLACE(LTRIM(RTRIM(CAST(Total_Cart_Value AS VARCHAR(50)))), ',', ''), '') AS FLOAT), 0)) AS DECIMAL(12, 2)) AS total_cart_value,
    CAST(AVG(TRY_CAST(NULLIF(REPLACE(LTRIM(RTRIM(CAST(Total_Cart_Value AS VARCHAR(50)))), ',', ''), '') AS FLOAT)) AS DECIMAL(10, 2)) AS avg_cart_value
FROM dbo.prime_cart_sessions_stage
GROUP BY Drop_off_Stage
ORDER BY total_cart_value DESC;

--High-Value Outlier Sessions
SELECT TOP 10
    Session_ID,
    User_ID,
    Session_Date,
    Prime_Member_Status,
    Device_Type,
    Traffic_Source,
    Session_Duration_Mins,
    Items_in_Cart,
    Total_Cart_Value,
    Drop_off_Stage
FROM dbo.prime_cart_sessions_stage
ORDER BY TRY_CAST(NULLIF(REPLACE(LTRIM(RTRIM(CAST(Total_Cart_Value AS VARCHAR(50)))), ',', ''), '') AS FLOAT) DESC;

-- Repeat User Behavior (User_ID)
SELECT
    User_ID,
    COUNT(*) AS user_sessions,
    CAST(SUM(ISNULL(TRY_CAST(NULLIF(REPLACE(LTRIM(RTRIM(CAST(Total_Cart_Value AS VARCHAR(50)))), ',', ''), '') AS FLOAT), 0)) AS DECIMAL(12, 2)) AS user_total_cart_value
FROM dbo.prime_cart_sessions_stage
GROUP BY User_ID
HAVING COUNT(*) > 1
ORDER BY user_total_cart_value DESC;




SELECT
    LTRIM(RTRIM(Session_ID)) AS Session_ID,
    LTRIM(RTRIM(User_ID)) AS User_ID,
    COALESCE(
        TRY_CONVERT(DATE, LTRIM(RTRIM(CAST(Session_Date AS VARCHAR(50)))), 103),
        TRY_CONVERT(DATE, LTRIM(RTRIM(CAST(Session_Date AS VARCHAR(50)))), 101),
        TRY_CAST(Session_Date AS DATE)
    ) AS Session_Date,
    LTRIM(RTRIM(Prime_Member_Status)) AS Prime_Member_Status,
    LTRIM(RTRIM(Device_Type)) AS Device_Type,
    LTRIM(RTRIM(Traffic_Source)) AS Traffic_Source,
    TRY_CAST(NULLIF(LTRIM(RTRIM(CAST(Session_Duration_Mins AS VARCHAR(50)))), '') AS FLOAT) AS Session_Duration_Mins,
    TRY_CAST(NULLIF(LTRIM(RTRIM(CAST(Items_in_Cart AS VARCHAR(50)))), '') AS INT) AS Items_in_Cart,
    TRY_CAST(NULLIF(REPLACE(LTRIM(RTRIM(CAST(Total_Cart_Value AS VARCHAR(50)))), ',', ''), '') AS FLOAT) AS Total_Cart_Value,
    LTRIM(RTRIM(Drop_off_Stage)) AS Drop_off_Stage
    FROM dbo.prime_cart_sessions_stage;