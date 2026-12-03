create database consumer_complaints_db;
USE consumer_complaints_db;
SELECT COUNT(*)
FROM consumer_complaints;
Describe consumer_complaints;
SELECT `Date submitted`, `Date received`
FROM consumer_complaints
LIMIT 10;
ALTER TABLE consumer_complaints
MODIFY COLUMN `Date submitted` DATE,
MODIFY COLUMN `Date received` DATE;
SELECT 
COUNT(*) AS Total_Records,
COUNT(DISTINCT `Complaint ID`) AS Unique_Complaints
From consumer_complaints;
SELECT COUNT(*) AS Total_Complaints
From consumer_complaints;
SELECT
    Year,
    COUNT(*) AS Total_Complaints
FROM consumer_complaints
GROUP BY Year
ORDER BY Year;
#months with highest complaints
SELECT
    Month,
    COUNT(*) AS Total_Complaints
FROM consumer_complaints
GROUP BY `Month Number`, Month
ORDER BY `Month Number`;
#####which financial products generate the most complaints.
SELECT
    Product,
    COUNT(*) AS Total_Complaints
FROM consumer_complaints
GROUP BY Product
ORDER BY Total_Complaints DESC;
##issues customers complain about most often
SELECT
    Issue,
    COUNT(*) AS Total_Complaints
FROM consumer_complaints
GROUP BY Issue
ORDER BY Total_Complaints DESC
LIMIT 10;
##which specific sub-products generate the most complaints.
SELECT
    `Sub-product`,
    COUNT(*) AS Total_Complaints
FROM consumer_complaints
WHERE `Sub-product` IS NOT NULL
  AND `Sub-product` <> ''
GROUP BY `Sub-product`
ORDER BY Total_Complaints DESC
LIMIT 10;
###Complaints by sub-issue
SELECT
    `Sub-issue`,
    COUNT(*) AS Total_Complaints
FROM consumer_complaints
WHERE `Sub-issue` IS NOT NULL
  AND `Sub-issue` <> ''
GROUP BY `Sub-issue`
ORDER BY Total_Complaints DESC
LIMIT 10;
###Percentage contribution of each product
SELECT
    Product,
    COUNT(*) AS Total_Complaints,
    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM consumer_complaints),
        2
    ) AS Percentage_Contribution
FROM consumer_complaints
GROUP BY Product
ORDER BY Total_Complaints DESC;
###Company response category distribution
SELECT
    `Company response to consumer`,
    COUNT(*) AS Total_Complaints
FROM consumer_complaints
GROUP BY `Company response to consumer`
ORDER BY Total_Complaints DESC;
###Percentage of complaints marked as timely
SELECT
    `Timely response?`,
    COUNT(*) AS Total_Complaints,
    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*)
         FROM consumer_complaints
         WHERE `Timely response?` IN ('Yes', 'No')),
        2
    ) AS Percentage
FROM consumer_complaints
WHERE `Timely response?` IN ('Yes', 'No')
GROUP BY `Timely response?`;
###Number of complaints still in progress
SELECT
    COUNT(*) AS In_Progress_Complaints
FROM consumer_complaints
WHERE `Company response to consumer` = 'In progress';
###Average and median forwarding interval
SELECT
    ROUND(AVG(`Forwarding Interval (Days)`), 2) AS Average_Days,
    MIN(`Forwarding Interval (Days)`) AS Minimum_Days,
    MAX(`Forwarding Interval (Days)`) AS Maximum_Days
FROM consumer_complaints;
WITH RankedIntervals AS (
    SELECT
        `Forwarding Interval (Days)`,
        ROW_NUMBER() OVER (
            ORDER BY `Forwarding Interval (Days)`
        ) AS RowNum,
        COUNT(*) OVER () AS TotalRows
    FROM consumer_complaints
)
SELECT
    AVG(`Forwarding Interval (Days)`) AS Median_Days
FROM RankedIntervals
WHERE RowNum IN (
    FLOOR((TotalRows + 1) / 2),
    FLOOR((TotalRows + 2) / 2)
);
WITH YearlyComplaints AS (
    SELECT
        Year,
        COUNT(*) AS Total_Complaints
    FROM consumer_complaints
    GROUP BY Year
)
SELECT
    Year,
    Total_Complaints,
    LAG(Total_Complaints) OVER (ORDER BY Year) AS Previous_Year,
    ROUND(
        (Total_Complaints - LAG(Total_Complaints) OVER (ORDER BY Year))
        * 100.0 /
        LAG(Total_Complaints) OVER (ORDER BY Year),
        2
    ) AS YoY_Change_Percentage
FROM YearlyComplaints
ORDER BY Year;
SELECT
    COUNT(*) AS Missing_Timely_Response
FROM consumer_complaints
WHERE `Timely response?` IS NULL
   OR `Timely response?` = '';