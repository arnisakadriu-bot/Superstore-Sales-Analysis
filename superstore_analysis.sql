/*
Project: Sample Superstore Analysis
Database: Portfolio
Table: dbo.superstore_cleaned
*/

USE Portfolio;
GO

/* 
1. DATA INSPECTION
*/

-- Preview records
SELECT TOP (10) *
FROM dbo.superstore_cleaned;
GO

-- Number of rows and columns are easiest to inspect separately.
SELECT COUNT(*) AS Total_Rows
FROM dbo.superstore_cleaned;
GO

-- Check the table structure
EXEC sp_help 'dbo.superstore_cleaned';
GO


/* 2. MISSING VALUES */

SELECT
    SUM(CASE WHEN Order_Date IS NULL THEN 1 ELSE 0 END) AS Missing_Order_Date,
    SUM(CASE WHEN Region IS NULL THEN 1 ELSE 0 END) AS Missing_Region,
    SUM(CASE WHEN State IS NULL THEN 1 ELSE 0 END) AS Missing_State,
    SUM(CASE WHEN Category IS NULL THEN 1 ELSE 0 END) AS Missing_Category,
    SUM(CASE WHEN Sub_Category IS NULL THEN 1 ELSE 0 END) AS Missing_Sub_Category,
    SUM(CASE WHEN Segment IS NULL THEN 1 ELSE 0 END) AS Missing_Segment,
    SUM(CASE WHEN Sales IS NULL THEN 1 ELSE 0 END) AS Missing_Sales,
    SUM(CASE WHEN Profit IS NULL THEN 1 ELSE 0 END) AS Missing_Profit,
    SUM(CASE WHEN Quantity IS NULL THEN 1 ELSE 0 END) AS Missing_Quantity
FROM dbo.superstore_cleaned;
GO


/* 3. DUPLICATE CHECK */

-- Count repeated rows (extra occurrences beyond the first)
WITH DuplicateGroups AS
(
    SELECT
        Order_Date, Region, State, Category, Sub_Category,
        Segment, Sales, Profit, Quantity,
        COUNT(*) AS Occurrences
    FROM dbo.superstore_cleaned
    GROUP BY
        Order_Date, Region, State, Category, Sub_Category,
        Segment, Sales, Profit, Quantity
    HAVING COUNT(*) > 1
)
SELECT COALESCE(SUM(Occurrences - 1), 0) AS Duplicate_Rows
FROM DuplicateGroups;
GO

-- Show duplicate groups, if any
SELECT
    Order_Date, Region, State, Category, Sub_Category,
    Segment, Sales, Profit, Quantity,
    COUNT(*) AS Occurrences
FROM dbo.superstore_cleaned
GROUP BY
    Order_Date, Region, State, Category, Sub_Category,
    Segment, Sales, Profit, Quantity
HAVING COUNT(*) > 1
ORDER BY Occurrences DESC;
GO


/* 4. DATE VALIDATION */

SELECT
    MIN(Order_Date) AS First_Order_Date,
    MAX(Order_Date) AS Last_Order_Date,
    COUNT(*) AS Total_Records,
    SUM(CASE WHEN Order_Date IS NULL THEN 1 ELSE 0 END) AS Missing_Dates
FROM dbo.superstore_cleaned;
GO


/* 5. KEY PERFORMANCE INDICATORS (KPIs) */

SELECT
    SUM(Sales) AS Total_Sales,
    SUM(Profit) AS Total_Profit,
    SUM(Quantity) AS Total_Quantity,
    AVG(Sales) AS Average_Sales,
    AVG(Profit) AS Average_Profit
FROM dbo.superstore_cleaned;
GO


/* 6. ANALYSIS BY CATEGORY */

SELECT
    Category,
    SUM(Sales) AS Total_Sales,
    SUM(Profit) AS Total_Profit,
    SUM(Quantity) AS Total_Quantity
FROM dbo.superstore_cleaned
GROUP BY Category
ORDER BY Total_Sales DESC;
GO


/* 7. ANALYSIS BY SUB-CATEGORY */

SELECT
    Sub_Category,
    SUM(Sales) AS Total_Sales,
    SUM(Profit) AS Total_Profit,
    SUM(Quantity) AS Total_Quantity
FROM dbo.superstore_cleaned
GROUP BY Sub_Category
ORDER BY Total_Profit DESC;
GO


/* 8. ANALYSIS BY REGION */

SELECT
    Region,
    SUM(Sales) AS Total_Sales,
    SUM(Profit) AS Total_Profit,
    SUM(Quantity) AS Total_Quantity
FROM dbo.superstore_cleaned
GROUP BY Region
ORDER BY Total_Sales DESC;
GO


/* 9. ANALYSIS BY CUSTOMER SEGMENT */

SELECT
    Segment,
    SUM(Sales) AS Total_Sales,
    SUM(Profit) AS Total_Profit,
    SUM(Quantity) AS Total_Quantity
FROM dbo.superstore_cleaned
GROUP BY Segment
ORDER BY Total_Sales DESC;
GO


/*10. ANALYSIS BY STATE */

SELECT
    State,
    SUM(Sales) AS Total_Sales,
    SUM(Profit) AS Total_Profit,
    SUM(Quantity) AS Total_Quantity
FROM dbo.superstore_cleaned
GROUP BY State
ORDER BY Total_Sales DESC;
GO


/* 11. YEARLY ANALYSIS */

SELECT
    YEAR(Order_Date) AS [Year],
    SUM(Sales) AS Total_Sales,
    SUM(Profit) AS Total_Profit,
    SUM(Quantity) AS Total_Quantity
FROM dbo.superstore_cleaned
WHERE Order_Date IS NOT NULL
GROUP BY YEAR(Order_Date)
ORDER BY [Year];
GO


/* 12. MONTHLY ANALYSIS */

SELECT
    YEAR(Order_Date) AS [Year],
    MONTH(Order_Date) AS [Month_Number],
    DATENAME(MONTH, Order_Date) AS [Month_Name],
    SUM(Sales) AS Total_Sales,
    SUM(Profit) AS Total_Profit,
    SUM(Quantity) AS Total_Quantity
FROM dbo.superstore_cleaned
WHERE Order_Date IS NOT NULL
GROUP BY
    YEAR(Order_Date),
    MONTH(Order_Date),
    DATENAME(MONTH, Order_Date)
ORDER BY [Year], [Month_Number];
GO


/*13. SALES AND PROFIT DISTRIBUTION (DESCRIPTIVE STATISTICS) */

SELECT
    MIN(Sales) AS Minimum_Sales,
    MAX(Sales) AS Maximum_Sales,
    AVG(Sales) AS Average_Sales,
    STDEV(Sales) AS Sales_Standard_Deviation,
    MIN(Profit) AS Minimum_Profit,
    MAX(Profit) AS Maximum_Profit,
    AVG(Profit) AS Average_Profit,
    STDEV(Profit) AS Profit_Standard_Deviation
FROM dbo.superstore_cleaned;
GO


/* 14. CORRELATION BETWEEN SALES, PROFIT AND QUANTITY
   Pearson correlation coefficients. */

WITH Averages AS
(
    SELECT
        AVG(CAST(Sales AS FLOAT)) AS Avg_Sales,
        AVG(CAST(Profit AS FLOAT)) AS Avg_Profit,
        AVG(CAST(Quantity AS FLOAT)) AS Avg_Quantity
    FROM dbo.superstore_cleaned
    WHERE Sales IS NOT NULL
      AND Profit IS NOT NULL
      AND Quantity IS NOT NULL
),
Deviations AS
(
    SELECT
        CAST(s.Sales AS FLOAT) - a.Avg_Sales AS Sales_Dev,
        CAST(s.Profit AS FLOAT) - a.Avg_Profit AS Profit_Dev,
        CAST(s.Quantity AS FLOAT) - a.Avg_Quantity AS Quantity_Dev
    FROM dbo.superstore_cleaned AS s
    CROSS JOIN Averages AS a
    WHERE s.Sales IS NOT NULL
      AND s.Profit IS NOT NULL
      AND s.Quantity IS NOT NULL
)
SELECT
    SUM(Sales_Dev * Profit_Dev) /
        NULLIF(SQRT(SUM(Sales_Dev * Sales_Dev) *
                    SUM(Profit_Dev * Profit_Dev)), 0) AS Sales_Profit_Correlation,
    SUM(Sales_Dev * Quantity_Dev) /
        NULLIF(SQRT(SUM(Sales_Dev * Sales_Dev) *
                    SUM(Quantity_Dev * Quantity_Dev)), 0) AS Sales_Quantity_Correlation,
    SUM(Profit_Dev * Quantity_Dev) /
        NULLIF(SQRT(SUM(Profit_Dev * Profit_Dev) *
                    SUM(Quantity_Dev * Quantity_Dev)), 0) AS Profit_Quantity_Correlation
FROM Deviations;
GO

