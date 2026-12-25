-- Business Question:
-- Which customers generated more delivered-order revenue
-- than the average revenue per customer?

-- SQL Solution:

-- Approach:
-- 1. Calculate total delivered-order revenue for each customer.
-- 2. Calculate the average revenue across customers
--    who have at least one delivered order.
-- 3. Use a nested subquery to obtain the average customer revenue.
-- 4. Filter customers whose total revenue exceeds that average.
-- 5. Sort the results from highest to lowest revenue.

-- Concepts Demonstrated:
-- INNER JOIN
-- Aggregate functions (SUM and AVG)
-- GROUP BY
-- HAVING
-- Scalar subqueries
-- Nested subqueries
-- Derived tables
-- ROUND()
-- ORDER BY

SELECT
customer_id, customer_name, ROUND(total_revenue, 2) AS total_revenue
FROM( SELECT
customer.customer_id, customer.customer_name, 
SUM(order_item.quantity * order_item.unit_price) AS total_revenue
FROM customer
JOIN orders
ON customer.customer_id = orders.customer_id
JOIN order_item
ON orders.order_id = order_item.order_id
WHERE orders.status = 'Delivered'
GROUP BY customer.customer_id, customer.customer_name
HAVING total_revenue > (SELECT AVG(avg_revenue) FROM(
SELECT
orders.customer_id, SUM(order_item.quantity * order_item.unit_price) AS 
avg_revenue
FROM orders
JOIN order_item
ON orders.order_id = order_item.order_id
WHERE orders.status = 'Delivered'
group by orders.customer_id) as avg_table)) as revenue_analysis
ORDER BY total_revenue DESC;