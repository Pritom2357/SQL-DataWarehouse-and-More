/*
=======================================================================
Script: EDA/advanced_analysis.sql
Purpose: Deliver deeper analytical queries (trends, cumulative metrics,
	 segmentation) to uncover performance drivers within gold data.
Usage : Execute sections selectively to generate advanced insights for
	notebooks, dashboards, or stakeholder storytelling.
Notes : Leverages window functions, common table expressions, and custom
	segmentation logic; adjust thresholds to fit evolving needs.
=======================================================================
*/

-- Trends analysis
-- sales performance over time
SELECT
DATETRUNC(month, order_date) as date,
SUM(sales_amount) as total_sales,
COUNT(DISTINCT customer_key) as total_customers
FROM gold.fact_sales
WHERE order_date IS NOT NULL
GROUP BY DATETRUNC(month, order_date)
ORDER BY DATETRUNC(month, order_date)


-- Cumulative analysis 
-- Calculate the total sales per month and the running total of sales over time
SELECT
months,
total_sales,
SUM(total_sales) OVER(PARTITION BY months ORDER BY months) as running_total,
AVG(avg_price) OVER(ORDER BY months) as moving_average_price
FROM
(
SELECT
DATETRUNC(month, order_date) as months,
SUM(sales_amount) as total_sales,
COUNT(DISTINCT customer_key) as total_customers,
AVG(price) as avg_price
FROM gold.fact_sales
WHERE DATETRUNC(month, order_date) IS NOT NULL
GROUP BY DATETRUNC(month, order_date)
) t


--performance analysis
-- analyze the yearly performance of products by comparing their sales
-- to both the average sales performance of the product and the previous year's sales
WITH yearly_product_sales AS (
SELECT
YEAR(f.order_date) as order_year,
p.product_name,
SUM(f.sales_amount) as current_sales
FROM gold.fact_sales f
LEFT JOIN gold.dim_products p
ON f.product_key = p.product_key
WHERE f.order_date IS NOT NULL
GROUP BY YEAR(f.order_date), p.product_name
)

SELECT
order_year,
product_name,
current_sales,
AVG(current_sales) OVER(PARTITION BY product_name) avg_sales,
current_sales - AVG(current_sales) OVER(PARTITION BY product_name) as diff_avg,
current_sales - LAG(current_sales) OVER(PARTITION BY product_name ORDER BY order_year) as py_sales_diff
FROM yearly_product_sales
ORDER BY product_name, order_year


-- part to whole analysis
-- Which categories contribute the most to overall sales?
WITH category_sales AS(
SELECT
p.category,
SUM(f.sales_amount) total_sales
FROM gold.fact_sales f
LEFT JOIN gold.dim_products p
ON p.product_key = f.product_key
GROUP BY p.category
)

SELECT
category,
total_sales,
ROUND(CAST(100.0*total_sales AS FLOAT)/ SUM(total_sales) OVER(), 2) as percentage
FROM category_sales
ORDER BY total_sales DESC


-- Data Segmentation
/* 
Segment products into cost ranges and 
count how many products fall into each segment 
*/
WITH product_segment AS(
SELECT
product_key,
product_name,
product_cost,
CASE WHEN product_cost < 100 THEN 'Below 100'
	 WHEN product_cost BETWEEN 100 AND 500 THEN '100-500'
	 WHEN product_cost BETWEEN 501 AND 1000 THEN '500-1000'
	 ELSE 'Above 1000'
END cost_range
FROM gold.dim_products
)

SELECT 
cost_range,
COUNT(product_key) AS total_products
FROM product_segment
GROUP BY cost_range
ORDER BY total_products DESC

/*
Group customers into thee segments based on their spending behaviour
	VIP: at least months of history and spending more that 5000
	Regular: at least 12 months of history but spending 5000 or less
	New: lifespan less than 12 months
And find the total number of customers by each group
*/
WITH analysis AS (
SELECT
	c.customer_key,
	SUM(f.sales_amount) AS total_spending,
	DATEDIFF(month, MIN(order_date), MAX(order_date)) as lifespan
FROM gold.fact_sales f
LEFT JOIN gold.dim_customers c
ON f.customer_key = c.customer_key
GROUP BY c.customer_key
)

SELECT 
status,
COUNT(customer_key) as total_customers
FROM
(SELECT
customer_key,
total_spending,
lifespan,
CASE WHEN lifespan >= 12 AND total_spending > 5000 THEN 'VIP'
	 WHEN lifespan >= 12 AND total_spending < 5000 THEN 'Regular'
	 ELSE 'New'
END status
FROM analysis) t
GROUP BY status