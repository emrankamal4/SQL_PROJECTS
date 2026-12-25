-- Business Question:
-- Which sales channels have strong delivered-order activity
-- and a high percentage of repeat customers?

-- SQL Solution:

-- Approach:
-- 1. Calculate the number of delivered orders and item revenue
--    for each customer within each sales channel.
-- 2. Identify repeat customers based on having at least
--    3 delivered orders within a sales channel.
-- 3. Aggregate customer and order metrics at the sales-channel level.
-- 4. Calculate the percentage of repeat customers.
-- 5. Filter sales channels based on minimum order volume
--    and repeat-customer percentage.
-- 6. Sort the final results by delivered item revenue.

-- Concepts Demonstrated:
-- Multiple CTEs
-- INNER JOIN
-- COUNT(DISTINCT)
-- SUM and conditional aggregation
-- CASE WHEN
-- GROUP BY at different aggregation levels
-- HAVING
-- Percentage calculations
-- ROUND()
-- ORDER BY

WITH GG AS (SELECT
ordersi.customer_id,
ordersi.sales_channel,
COUNT(DISTINCT ordersi.order_id) AS customer_orders,
SUM(order_items.quantity * order_items.unit_price) AS delivered_item_revenue
FROM ordersi
JOIN order_items
ON ordersi.order_id = order_items.order_id
WHERE ordersi.status = 'Delivered'
GROUP  BY ordersi.customer_id, ordersi.sales_channel),

YY AS (SELECT
sales_channel,
SUM(delivered_item_revenue) AS delivered_item_revenue,
 SUM(customer_orders) AS total_orders,
  COUNT(DISTINCT customer_id) AS total_customers,
   
SUM(CASE
WHEN customer_orders >= 3 THEN 1
ELSE 0 END) AS repeate_customers,
SUM(CASE
WHEN customer_orders >= 3 THEN 1
ELSE 0 END) * 100.0/ COUNT(DISTINCT customer_id) AS repeate_customer_percentage
FROM GG
GROUP BY sales_channel
HAVING SUM(customer_orders) >= 200 AND SUM(CASE
WHEN customer_orders >= 3 THEN 1
ELSE 0 END) * 100.0/ COUNT(DISTINCT customer_id) >= 20)

SELECT
sales_channel,
total_customers,
total_orders,
repeate_customers,
ROUND(repeate_customer_percentage, 2) AS repeat_customer_percentage,
ROUND(delivered_item_revenue, 2) AS delivered_item_revenue
FROM YY
ORDER BY delivered_item_revenue DESC;