
-- Business Question:
-- How do delivered orders compare in terms of item revenue
-- and total recorded payment amounts across sales channels?

-- SQL Solution:

-- Approach:
-- 1. Calculate total item revenue separately for each order.
-- 2. Calculate total payment amounts separately for each order.
-- 3. Join the pre-aggregated results with the orders table.
-- 4. Calculate delivered-order counts, item revenue,
--    and payment totals for each sales channel.
-- 5. Handle missing values using COALESCE().
-- 6. Sort sales channels by delivered item revenue.

-- Concepts Demonstrated:
-- Multiple CTEs
-- Pre-aggregation
-- LEFT JOIN
-- COALESCE()
-- COUNT(DISTINCT)
-- SUM()
-- GROUP BY
-- ORDER BY
-- Avoiding JOIN fan-out and double-counting

WITH item_totals AS (
SELECT
order_id,
SUM(quantity * unit_price) AS item_revenue
FROM order_items
GROUP BY order_id),

payment_totals AS (
SELECT
order_id,
SUM(amount) AS payment_amount
FROM payments
GROUP BY order_id),

channel_performance AS (
SELECT
ordersI.sales_channel,
COUNT(DISTINCT ordersI.order_id) AS delivered_orders,
SUM(COALESCE(item_totals.item_revenue, 0)) AS delivered_item_revenue,
SUM(COALESCE(payment_totals.payment_amount, 0)) AS total_payment_amount
FROM ordersI
LEFT JOIN item_totals
ON ordersI.order_id = item_totals.order_id
LEFT JOIN payment_totals
ON ordersI.order_id = payment_totals.order_id
WHERE ordersI.status = 'Delivered'
GROUP BY ordersI.sales_channel)

SELECT
sales_channel,
delivered_orders,
ROUND(delivered_item_revenue, 2) AS delivered_item_revenue,
ROUND(total_payment_amount, 2) AS total_payment_amount
FROM channel_performance
ORDER BY delivered_item_revenue DESC;
