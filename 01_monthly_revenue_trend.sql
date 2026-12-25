-- Business Question:
-- How does monthly revenue from delivered orders
-- change over time compared to the previous month?

-- SQL Solution:

-- Approach:
-- 1. Calculate monthly revenue from delivered orders using a CTE.
-- 2. Use LAG() to retrieve the previous month's revenue.
-- 3. Calculate the difference between current and previous revenue.
-- 4. Round the results to two decimal places.

-- Concepts Demonstrated:
-- CTEs
-- INNER JOIN
-- Aggregate functions (SUM)
-- GROUP BY
-- DATE_FORMAT()
-- Window function (LAG)
-- Calculated columns
-- ROUND()

WITH DOLLAR AS (SELECT
 SUM(order_items.quantity * order_items.unit_price) AS total_revenue,
 DATE_FORMAT(ordersi.order_date, '%Y-%m') AS order_datee
FROM order_items
JOIN ordersi
ON order_items.order_id = ordersi.order_id
WHERE ordersi.status = 'Delivered'
GROUP BY DATE_FORMAT(ordersi.order_date, '%Y-%m')),
DURT AS (SELECT
order_datee AS order_month,
total_revenue AS monthly_revenue,
LAG(total_revenue) over (ORDER BY order_datee) AS previous_month_revenue,
total_revenue - LAG(total_revenue) over (ORDER BY order_datee) AS revenue_change
FROM dollar
ORDER BY order_datee)

SELECT
order_month,
ROUND(monthly_revenue, 2) as monthly_revenue,
ROUND(previous_month_revenue, 2) as previous_month_revenue,
ROUND(revenue_change, 2) as revenue_change
FROM DURT
ORDER BY order_month ASC;