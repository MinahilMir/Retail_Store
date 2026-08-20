-- ================================
-- QUERIES.SQL — Data validation + Business Analytics
-- ================================

-- 1. Basic sanity checks (row counts)
SELECT 'customers' AS table_name, COUNT(*) FROM retail_store.customers
UNION ALL
SELECT 'products', COUNT(*) FROM retail_store.products
UNION ALL
SELECT 'regions', COUNT(*) FROM retail_store.regions
UNION ALL
SELECT 'orders', COUNT(*) FROM retail_store.orders
UNION ALL
SELECT 'order_items', COUNT(*) FROM retail_store.order_items;

-- 2. Check for NULLs in key columns (data quality check)
SELECT * FROM retail_store.customers WHERE customer_name IS NULL;
SELECT * FROM retail_store.orders WHERE customer_id IS NULL;

-- 3. Total revenue per order (order_items joined)
SELECT
    o.order_id,
    SUM(oi.quantity * oi.unit_price) AS order_total
FROM retail_store.orders o
JOIN retail_store.order_items oi ON o.order_id = oi.order_id
GROUP BY o.order_id
ORDER BY o.order_id;

-- 4. Revenue by customer
SELECT
    c.customer_id,
    c.customer_name,
    SUM(oi.quantity * oi.unit_price) AS total_spent
FROM retail_store.customers c
JOIN retail_store.orders o ON c.customer_id = o.customer_id
JOIN retail_store.order_items oi ON o.order_id = oi.order_id
GROUP BY c.customer_id, c.customer_name
ORDER BY total_spent DESC;

-- 5. Revenue by region
SELECT
    r.region_name,
    SUM(oi.quantity * oi.unit_price) AS region_revenue
FROM retail_store.regions r
JOIN retail_store.customers c ON r.region_id = c.region_id
JOIN retail_store.orders o ON c.customer_id = o.customer_id
JOIN retail_store.order_items oi ON o.order_id = oi.order_id
GROUP BY r.region_name
ORDER BY region_revenue DESC;

-- 6. Best-selling products
SELECT
    p.product_name,
    SUM(oi.quantity) AS units_sold,
    SUM(oi.quantity * oi.unit_price) AS revenue
FROM retail_store.products p
JOIN retail_store.order_items oi ON p.product_id = oi.product_id
GROUP BY p.product_name
ORDER BY revenue DESC;

-- 7. Window function example: running total of revenue per customer over time
SELECT
    c.customer_name,
    o.order_ts,
    SUM(oi.quantity * oi.unit_price) AS order_total,
    SUM(SUM(oi.quantity * oi.unit_price)) OVER (
        PARTITION BY c.customer_id ORDER BY o.order_ts
    ) AS running_total
FROM retail_store.customers c
JOIN retail_store.orders o ON c.customer_id = o.customer_id
JOIN retail_store.order_items oi ON o.order_id = oi.order_id
GROUP BY c.customer_name, c.customer_id, o.order_ts
ORDER BY c.customer_name, o.order_ts;

-- 8. LAG example: compare each order's total to the customer's previous order
SELECT
    customer_name,
    order_ts,
    order_total,
    LAG(order_total) OVER (PARTITION BY customer_name ORDER BY order_ts) AS previous_order_total
FROM (
    SELECT
        c.customer_name,
        o.order_ts,
        SUM(oi.quantity * oi.unit_price) AS order_total
    FROM retail_store.customers c
    JOIN retail_store.orders o ON c.customer_id = o.customer_id
    JOIN retail_store.order_items oi ON o.order_id = oi.order_id
    GROUP BY c.customer_name, o.order_ts
) sub
ORDER BY customer_name, order_ts;
-- 9. CTE example: customers who spent above the average customer spend
WITH customer_totals AS (
    SELECT
        c.customer_id,
        c.customer_name,
        SUM(oi.quantity * oi.unit_price) AS total_spent
    FROM retail_store.customers c
    JOIN retail_store.orders o ON c.customer_id = o.customer_id
    JOIN retail_store.order_items oi ON o.order_id = oi.order_id
    GROUP BY c.customer_id, c.customer_name
),
avg_spend AS (
    SELECT AVG(total_spent) AS avg_total FROM customer_totals
)
SELECT
    ct.customer_id,
    ct.customer_name,
    ct.total_spent
FROM customer_totals ct, avg_spend a
WHERE ct.total_spent > a.avg_total
ORDER BY ct.total_spent DESC;
