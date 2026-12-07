
-- ============================================================
-- PROJECT: E-Commerce Delivery Performance Analysis
-- FILE: 03_analytical_queries.sql
-- DATABASE: ecommerce_delivery_analysis
-- TOOL: MySQL Workbench
-- ============================================================

-- PURPOSE:
-- To analyse delivery performance, identify delay patterns,
-- evaluate seller and geographical performance, and generate
-- business insights using SQL.

USE ecommerce_delivery_analysis;


-- ============================================================
-- QUERY 01: OVERALL DELIVERY PERFORMANCE
-- Analyse total orders and delivery performance
-- ============================================================

SELECT
    COUNT(*) AS total_orders,
    SUM(delivery_status = 'On Time') AS on_time_orders,
    SUM(delivery_status = 'Delayed') AS delayed_orders,
    SUM(delivery_status = 'Not Delivered') AS not_delivered_orders,
    ROUND(
        SUM(delivery_status = 'On Time') /
        NULLIF(SUM(delivery_status IN ('On Time', 'Delayed')), 0)
        * 100, 2
    ) AS on_time_delivery_rate
FROM delivery_analysis;


-- ============================================================
-- QUERY 02: ON-TIME VS DELAYED DELIVERIES
-- Compare delivery status distribution
-- ============================================================

SELECT
    delivery_status,
    COUNT(*) AS total_orders,
    ROUND(
        COUNT(*) * 100.0 / (SELECT COUNT(*) FROM delivery_analysis),
        2
    ) AS percentage
FROM delivery_analysis
GROUP BY delivery_status;


-- ============================================================
-- QUERY 03: AVERAGE DELIVERY TIME
-- Calculate average actual delivery days
-- ============================================================

SELECT
    ROUND(AVG(actual_delivery_days), 2)
        AS average_delivery_days,
    MIN(actual_delivery_days) AS minimum_delivery_days,
    MAX(actual_delivery_days) AS maximum_delivery_days
FROM delivery_analysis
WHERE delivery_status IN ('On Time', 'Delayed');


-- ============================================================
-- QUERY 04: AVERAGE DELIVERY DELAY
-- Calculate average delay among delayed orders
-- ============================================================

SELECT
    COUNT(*) AS delayed_orders,
    ROUND(AVG(delivery_delay_days), 2)
        AS average_delay_days,
    MAX(delivery_delay_days) AS maximum_delay_days
FROM delivery_analysis
WHERE delivery_status = 'Delayed';


-- ============================================================
-- QUERY 05: MONTHLY DELIVERY TRENDS
-- Analyse orders and delays by purchase month
-- ============================================================

SELECT
    DATE_FORMAT(order_purchase_timestamp, '%Y-%m')
        AS purchase_month,
    COUNT(*) AS total_orders,
    SUM(delivery_status = 'Delayed') AS delayed_orders,
    SUM(delivery_status = 'On Time') AS on_time_orders
FROM delivery_analysis
GROUP BY DATE_FORMAT(order_purchase_timestamp, '%Y-%m')
ORDER BY purchase_month;


-- ============================================================
-- QUERY 06: GEOGRAPHICAL DELIVERY PERFORMANCE
-- Analyse delivery performance by customer state
-- ============================================================

SELECT
    customer_state,
    COUNT(*) AS total_orders,
    SUM(delivery_status = 'Delayed') AS delayed_orders,
    ROUND(
        SUM(delivery_status = 'Delayed') * 100.0 /
        NULLIF(SUM(delivery_status IN ('On Time', 'Delayed')), 0),
        2
    ) AS delay_rate
FROM delivery_analysis
GROUP BY customer_state
ORDER BY delay_rate DESC;


-- ============================================================
-- QUERY 07: SELLER-WISE DELIVERY PERFORMANCE
-- Evaluate delivery performance across sellers
-- ============================================================

SELECT
    s.seller_id,
    s.seller_state,
    COUNT(*) AS total_orders,
    SUM(d.delivery_status = 'Delayed') AS delayed_orders,
    ROUND(AVG(d.actual_delivery_days), 2)
        AS average_delivery_days
FROM (
    SELECT DISTINCT order_id, seller_id
    FROM order_items
) oi
JOIN sellers s
    ON oi.seller_id = s.seller_id
JOIN delivery_analysis d
    ON oi.order_id = d.order_id
WHERE d.delivery_status IN ('On Time', 'Delayed')
GROUP BY s.seller_id, s.seller_state
ORDER BY delayed_orders DESC;


-- ============================================================
-- QUERY 08: PRODUCT CATEGORY DELIVERY ANALYSIS
-- Compare delivery performance across product categories
-- ============================================================

SELECT
    p.product_category_name,
    COUNT(DISTINCT oi.order_id) AS total_orders,
    SUM(d.delivery_status = 'Delayed') AS delayed_orders,
    ROUND(AVG(d.actual_delivery_days), 2)
        AS average_delivery_days
FROM (
    SELECT DISTINCT order_id, product_id
    FROM order_items
) oi
JOIN products p
    ON oi.product_id = p.product_id
JOIN delivery_analysis d
    ON oi.order_id = d.order_id
WHERE d.delivery_status IN ('On Time', 'Delayed')
GROUP BY p.product_category_name
ORDER BY average_delivery_days DESC;


-- ============================================================
-- QUERY 09: TOP 10 SELLERS BY ORDER VOLUME
-- Identify sellers handling the highest order volumes
-- ============================================================

SELECT
    seller_id,
    COUNT(DISTINCT order_id) AS total_orders
FROM order_items
GROUP BY seller_id
ORDER BY total_orders DESC
LIMIT 10;


-- ============================================================
-- QUERY 10: DELIVERY DELAY CLASSIFICATION
-- Classify delayed orders based on delay duration
-- ============================================================

SELECT
    CASE
        WHEN delivery_delay_days BETWEEN 1 AND 3
            THEN '1-3 Days'
        WHEN delivery_delay_days BETWEEN 4 AND 7
            THEN '4-7 Days'
        WHEN delivery_delay_days > 7
            THEN 'Above 7 Days'
    END AS delay_category,
    COUNT(*) AS total_orders
FROM delivery_analysis
WHERE delivery_status = 'Delayed'
GROUP BY delay_category
ORDER BY total_orders DESC;


-- ============================================================
-- QUERY 11: CTE-BASED GEOGRAPHICAL ANALYSIS
-- Identify states with the highest delivery delay rates
-- ============================================================

WITH state_performance AS (
    SELECT
        customer_state,
        COUNT(*) AS total_orders,
        SUM(delivery_status = 'Delayed') AS delayed_orders,
        SUM(delivery_status IN ('On Time', 'Delayed'))
            AS delivered_orders
    FROM delivery_analysis
    GROUP BY customer_state
)

SELECT
    customer_state,
    total_orders,
    delayed_orders,
    ROUND(
        delayed_orders * 100.0 /
        NULLIF(delivered_orders, 0), 2
    ) AS delay_rate
FROM state_performance
ORDER BY delay_rate DESC;


-- ============================================================
-- QUERY 12: SELLER PERFORMANCE RANKING
-- Rank sellers based on average delivery time
-- ============================================================

WITH seller_performance AS (
    SELECT
        s.seller_id,
        COUNT(DISTINCT oi.order_id) AS total_orders,
        ROUND(AVG(d.actual_delivery_days), 2)
            AS average_delivery_days
    FROM (
        SELECT DISTINCT order_id, seller_id
        FROM order_items
    ) oi
    JOIN sellers s
        ON oi.seller_id = s.seller_id
    JOIN delivery_analysis d
        ON oi.order_id = d.order_id
    WHERE d.delivery_status IN ('On Time', 'Delayed')
    GROUP BY s.seller_id
)

SELECT
    seller_id,
    total_orders,
    average_delivery_days,
    RANK() OVER (
        ORDER BY average_delivery_days ASC
    ) AS seller_rank
FROM seller_performance
ORDER BY seller_rank;


-- ============================================================
-- QUERY 13: MONTHLY DELIVERY PERFORMANCE COMPARISON
-- Compare monthly delays using the LAG window function
-- ============================================================

WITH monthly_performance AS (
    SELECT
        DATE_FORMAT(order_purchase_timestamp, '%Y-%m')
            AS purchase_month,
        SUM(delivery_status = 'Delayed') AS delayed_orders
    FROM delivery_analysis
    GROUP BY DATE_FORMAT(order_purchase_timestamp, '%Y-%m')
)

SELECT
    purchase_month,
    delayed_orders,
    LAG(delayed_orders) OVER (
        ORDER BY purchase_month
    ) AS previous_month_delays,
    delayed_orders -
    LAG(delayed_orders) OVER (
        ORDER BY purchase_month
    ) AS change_in_delays
FROM monthly_performance
ORDER BY purchase_month;


-- ============================================================
-- QUERY 14: DELAYED ORDER DETAILS
-- Identify individual orders delivered after the estimated date
-- ============================================================

SELECT
    order_id,
    customer_state,
    order_purchase_timestamp,
    order_delivered_customer_date,
    order_estimated_delivery_date,
    actual_delivery_days,
    delivery_delay_days
FROM delivery_analysis
WHERE delivery_status = 'Delayed'
ORDER BY delivery_delay_days DESC;


-- ============================================================
-- QUERY 15: CREATE FINAL ANALYTICAL VIEW
-- Prepare the consolidated dataset for R and Power BI
-- ============================================================

CREATE OR REPLACE VIEW vw_delivery_analysis AS

SELECT
    order_id,
    customer_id,
    customer_city,
    customer_state,
    order_status,

    order_purchase_timestamp,
    DATE_FORMAT(order_purchase_timestamp, '%Y-%m')
        AS purchase_month,

    order_delivered_customer_date,
    order_estimated_delivery_date,

    total_items,
    total_order_value,
    total_freight,

    actual_delivery_days,
    delivery_delay_days,
    delivery_status

FROM delivery_analysis;


-- Verify the final analytical view

SELECT *
FROM vw_delivery_analysis;


