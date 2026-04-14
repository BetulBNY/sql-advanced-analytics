/*
===============================================================================
CHANGE OVER TIME ANALYSIS (TRENDS)
===============================================================================
Purpose:
	-- Analyze a how measure evolves over time.
	-- Helps track trends and identify seasonality in your data.
	-- TOTAL[Measure] BY [Date Dimension]
Samples:
	-- Total Sales By Year
	-- Average Cost By Month
Note: 
	-- In order to do this kind of analysis we usually target fac table
===============================================================================
*/

---- Analyze sales performance over time (by day):
-- Granularity of our data is the day.
SELECT 
order_date,
SUM(sales_amount) as total_sales
FROM gold.fact_sales
WHERE order_date IS NOT NULL
GROUP BY order_date
ORDER BY order_date;

---- Analyze sales performance over time (by year):
SELECT 
	DATE_PART('year',order_date) AS year,
	SUM(sales_amount) as total_sales
FROM gold.fact_sales
WHERE order_date IS NOT NULL
GROUP BY DATE_PART('year',order_date)
ORDER BY DATE_PART('year',order_date);
-- Changes Over Year: A high-level insights that helps with strategic decision-making.

---- Add customer number and quantity column:
SELECT 
	DATE_PART('year',order_date) AS year,
	SUM(sales_amount) as total_sales,
	COUNT(DISTINCT customer_key) AS total_customers,
	SUM(quantity) AS total_quantity
FROM gold.fact_sales
WHERE order_date IS NOT NULL
GROUP BY DATE_PART('year',order_date)
ORDER BY DATE_PART('year',order_date);

---- Analyze sales performance over time (by month):
SELECT 
	DATE_PART('month',order_date) AS month,
	SUM(sales_amount) as total_sales,
	COUNT(DISTINCT customer_key) AS total_customers,
	SUM(quantity) AS total_quantity
FROM gold.fact_sales
WHERE order_date IS NOT NULL
GROUP BY DATE_PART('month',order_date)
ORDER BY DATE_PART('month',order_date);
-- Changes Over Months: Detailed insight to discover seasonality in your data.

---- Analyze sales performance over time (by month and by year):
SELECT 
	DATE_PART('year',order_date) AS year,
	DATE_PART('month',order_date) AS month,
	SUM(sales_amount) as total_sales,
	COUNT(DISTINCT customer_key) AS total_customers,
	SUM(quantity) AS total_quantity
FROM gold.fact_sales
WHERE order_date IS NOT NULL
GROUP BY DATE_PART('month',order_date), DATE_PART('year',order_date)
ORDER BY DATE_PART('month',order_date), DATE_PART('year',order_date);

/*
DATE_TRUNC(): Rounds a date or timestamp to a specified date part.
Ne işe yarar?
Bir tarihi belli bir zaman birimine yuvarlamak için kullanılır: yıl, ay, gün, saat, dakika…
Örneğin, tüm timestamp’leri gün başına veya ay başına çekmek için.
*/

---- Use DATE_TRUNC() for month:
SELECT 
	DATE_TRUNC('month',order_date) AS month,
	SUM(sales_amount) as total_sales,
	COUNT(DISTINCT customer_key) AS total_customers,
	SUM(quantity) AS total_quantity
FROM gold.fact_sales
WHERE order_date IS NOT NULL
GROUP BY DATE_TRUNC('month',order_date)
ORDER BY DATE_TRUNC('month',order_date);
-- Instead of getting year and month seperately with this way we get firs day of mounths so it gives just
--  day for per month

---- Use DATE_TRUNC() for year:
SELECT 
	DATE_TRUNC('year',order_date) AS month,
	SUM(sales_amount) as total_sales,
	COUNT(DISTINCT customer_key) AS total_customers,
	SUM(quantity) AS total_quantity
FROM gold.fact_sales
WHERE order_date IS NOT NULL
GROUP BY DATE_TRUNC('year',order_date)
ORDER BY DATE_TRUNC('year',order_date);

-- Not: PostgreSQL’de tarih veya timestamp formatlamak için TO_CHAR() kullanılır, FORMAT() değil!
-- TO_CHAR() → tarihleri istediğin string formatında göstermek için
/*
| Fonksiyon   | Kullanım                           |
| ----------- | ---------------------------------- |
| `FORMAT()`  | String birleştirme / interpolation |
| `TO_CHAR()` | Tarih / sayı formatlama            |
*/

---- Use TO_CHAR() for year and change its format to 'yyyy-MM':
SELECT 
	TO_CHAR(order_date, 'yyyy-MM') AS order_date,
	SUM(sales_amount) as total_sales,
	COUNT(DISTINCT customer_key) AS total_customers,
	SUM(quantity) AS total_quantity
FROM gold.fact_sales
WHERE order_date IS NOT NULL
GROUP BY TO_CHAR(order_date, 'yyyy-MM')
ORDER BY TO_CHAR(order_date, 'yyyy-MM');

