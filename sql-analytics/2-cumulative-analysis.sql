/*
===============================================================================
Cumulative Analysis
===============================================================================
Purpose:
    - Aggregate data progressively over time.
	- Helps to understand whther our business is growing or declinig.
	
	TOTAL[Cumulative Measure] BY [Date Dimension]
	
Samples:
	- Running Total Sales By Year
	- Moving Average of Sales By Month

Functions:
	- For this type analysis we use in SQL the Aggregate Window Functions in order to 
	find out cumulative values.
===============================================================================
*/

-- SAMPLE 1:
---- Calculate the total sales per month
---- and the total of sales over time

-- Here we get total sales by first day of every month and year
SELECT 
DATE_TRUNC('month', order_date) AS order_date,
SUM(sales_amount) AS total_sales
FROM gold.fact_sales
WHERE order_date IS NOT NULL
GROUP BY DATE_TRUNC('month', order_date) 
ORDER BY DATE_TRUNC('month', order_date);

-- Adding Window Function part:
SELECT 
order_date,
total_sales,
SUM(total_sales) OVER (ORDER BY order_date) AS running_total_sales
FROM 
	(SELECT 
	DATE_TRUNC('month', order_date) AS order_date,
	SUM(sales_amount) AS total_sales
	FROM gold.fact_sales
	WHERE order_date IS NOT NULL
	GROUP BY DATE_TRUNC('month', order_date) 
	);
-- NOTE: Adding each row's value to the sum of all the previous row's values.

-- SAMPLE 2:
---- Calculate the total sales per month
---- and the total of sales over time and partition it by year
-- (Yukarıdakinin partition eklenmiş hali)
SELECT 
    month_start,
    total_sales,
    SUM(total_sales) OVER (PARTITION BY EXTRACT(YEAR FROM month_start) ORDER BY month_start) AS running_total_sales
FROM 
(
    SELECT 
        DATE_TRUNC('month', order_date) AS month_start,
        SUM(sales_amount) AS total_sales
    FROM gold.fact_sales
    WHERE order_date IS NOT NULL
    GROUP BY DATE_TRUNC('month', order_date)
) t
ORDER BY month_start;

-- SAMPLE 3:
---- Change granularity of data to year
SELECT 
order_date,
total_sales,
SUM(total_sales) OVER (ORDER BY order_date) AS running_total_sales
FROM 
	(SELECT 
	DATE_TRUNC('year', order_date) AS order_date,
	SUM(sales_amount) AS total_sales
	FROM gold.fact_sales
	WHERE order_date IS NOT NULL
	GROUP BY DATE_TRUNC('year', order_date) 
	);

-- SAMPLE 4:
---- Instead of finding running total find moving average of price
SELECT 
order_date,
total_sales,
SUM(total_sales) OVER (ORDER BY order_date) AS running_total_sales,
ROUND(AVG(avg_price) OVER (ORDER BY order_date),2) AS running_avg_price
FROM 
	(SELECT 
	DATE_TRUNC('year', order_date) AS order_date,
	SUM(sales_amount) AS total_sales,
	AVG(price) AS avg_price
	FROM gold.fact_sales
	WHERE order_date IS NOT NULL
	GROUP BY DATE_TRUNC('year', order_date) 
	);	

-- NOT: What is difference between using normal aggregation and cumulative aggregation?
-- We usually use normal aggregations in order to check the perfornace of each individual row. Like
-- if I want to see how each year is performing 
-- but if we want to see its progression and we want to understand how our business is growing we have to use
-- cumulative aggregation. Because we can see easily here the progress of our business over the year.