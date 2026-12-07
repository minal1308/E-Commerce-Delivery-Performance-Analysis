
-- ============================================================
-- PROJECT: E-Commerce Delivery Performance Analysis
-- FILE: 02_data_cleaning.sql
-- TOOL: MySQL Workbench
-- DATABASE: ecommerce_delivery_analysis
-- ============================================================

-- PURPOSE:
-- To assess data quality, identify missing and duplicate
-- records, validate data, integrate tables and prepare
-- a consolidated dataset for delivery performance analysis.

USE ecommerce_delivery_analysis;


-- ============================================================
-- STEP 1: DATA QUALITY ASSESSMENT
-- Identify missing values in important columns
-- ============================================================

SELECT
    'orders' AS table_name,
    COUNT(*) AS total_records,
    SUM(order_id IS NULL) AS missing_order_ids,
    SUM(order_delivered_customer_date IS NULL)
        AS missing_delivery_dates
FROM orders

UNION ALL

SELECT
    'customers',
    COUNT(*),
    SUM(customer_id IS NULL),
    SUM(customer_city IS NULL)
FROM customers;


-- ============================================================
-- STEP 2: DUPLICATE RECORD IDENTIFICATION
-- Check for duplicate order records
-- ============================================================

SELECT
    order_id,
    COUNT(*) AS duplicate_count
FROM orders
GROUP BY order_id
HAVING COUNT(*) > 1;


-- ============================================================
-- STEP 3: DATE VALIDATION
-- Identify inconsistent delivery dates
-- ============================================================

SELECT
    order_id,
    order_purchase_timestamp,
    order_delivered_customer_date,
    order_estimated_delivery_date
FROM orders
WHERE
    order_delivered_customer_date < order_purchase_timestamp
    OR order_estimated_delivery_date < order_purchase_timestamp;


-- ============================================================
-- STEP 4: NUMERICAL DATA VALIDATION
-- Identify invalid price and freight values
-- ============================================================

SELECT
    order_id,
    order_item_id,
    price,
    freight_value
FROM order_items
WHERE price < 0
   OR freight_value < 0;


-- ============================================================
-- STEP 5: NULL VALUE HANDLING
-- Replace missing customer information in the output
-- ============================================================

SELECT
    customer_id,
    COALESCE(customer_city, 'Unknown') AS customer_city,
    COALESCE(customer_state, 'Unknown') AS customer_state
FROM customers;


-- ============================================================
-- STEP 6: DATA TRANSFORMATION
-- Standardise missing product category values
-- ============================================================

SELECT
    product_id,
    COALESCE(
        NULLIF(TRIM(product_category_name), ''),
        'Unknown'
    ) AS product_category
FROM products;


-- ============================================================
-- STEP 7: DATA INTEGRATION
-- Join orders with customer information
-- ============================================================

SELECT
    o.order_id,
    o.customer_id,
    o.order_status,
    c.customer_city,
    c.customer_state,
    o.order_purchase_timestamp,
    o.order_delivered_customer_date,
    o.order_estimated_delivery_date
FROM orders o
LEFT JOIN customers c
    ON o.customer_id = c.customer_id;


-- ============================================================
-- STEP 8: ORDER-LEVEL AGGREGATION
-- Summarise item quantities and order values
-- ============================================================

SELECT
    order_id,
    COUNT(*) AS total_items,
    SUM(price) AS total_order_value,
    SUM(freight_value) AS total_freight
FROM order_items
GROUP BY order_id;


-- ============================================================
-- STEP 9: ETL - CREATE CONSOLIDATED DATASET
-- Extract, transform and load relevant information
-- ============================================================


USE ecommerce_delivery_analysis;

DROP TABLE IF EXISTS delivery_analysis;

CREATE TABLE delivery_analysis AS

WITH order_summary AS (
    SELECT
        order_id,
        COUNT(*) AS total_items,
        SUM(price) AS total_order_value,
        SUM(freight_value) AS total_freight
    FROM order_items
    GROUP BY order_id
),

cleaned_orders AS (
    SELECT
        order_id,
        customer_id,
        order_status,

        STR_TO_DATE(
            NULLIF(TRIM(order_purchase_timestamp), ''),
            '%Y-%m-%d %H:%i:%s'
        ) AS purchase_date,

        STR_TO_DATE(
            NULLIF(TRIM(order_delivered_customer_date), ''),
            '%Y-%m-%d %H:%i:%s'
        ) AS delivered_date,

        STR_TO_DATE(
            NULLIF(TRIM(order_estimated_delivery_date), ''),
            '%Y-%m-%d %H:%i:%s'
        ) AS estimated_date

    FROM orders
)

SELECT
    o.order_id,
    o.customer_id,

    COALESCE(c.customer_city, 'Unknown') AS customer_city,
    COALESCE(c.customer_state, 'Unknown') AS customer_state,

    o.order_status,

    o.purchase_date AS order_purchase_timestamp,
    o.delivered_date AS order_delivered_customer_date,
    o.estimated_date AS order_estimated_delivery_date,

    os.total_items,
    os.total_order_value,
    os.total_freight,

    DATEDIFF(
        o.delivered_date,
        o.purchase_date
    ) AS actual_delivery_days,

    DATEDIFF(
        o.delivered_date,
        o.estimated_date
    ) AS delivery_delay_days,

    CASE
        WHEN o.order_status <> 'delivered'
            THEN 'Not Delivered'

        WHEN o.delivered_date IS NULL
            THEN 'Not Delivered'

        WHEN o.delivered_date <= o.estimated_date
            THEN 'On Time'

        ELSE 'Delayed'
    END AS delivery_status

FROM cleaned_orders o

LEFT JOIN customers c
    ON o.customer_id = c.customer_id

LEFT JOIN order_summary os
    ON o.order_id = os.order_id;

    


-- ============================================================
-- STEP 10: FINAL DATA VALIDATION
-- Verify the consolidated analytical dataset
-- ============================================================

SELECT
    COUNT(*) AS total_orders,
    COUNT(DISTINCT order_id) AS unique_orders,
    SUM(actual_delivery_days IS NULL)
        AS missing_actual_delivery_days,
    SUM(delivery_status = 'Delayed')
        AS delayed_orders,
    SUM(delivery_status = 'On Time')
        AS on_time_orders
FROM delivery_analysis;


-- ============================================================
-- END OF DATA CLEANING 
-- ============================================================
