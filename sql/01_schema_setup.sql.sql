
-- ============================================================
-- PROJECT: E-Commerce Delivery Performance Analysis
-- FILE: 01_schema_setup.sql
-- TOOL: MySQL Workbench
-- DATASET: Olist Brazilian E-Commerce Public Dataset
-- ============================================================

-- PROJECT DESCRIPTION:
-- This project analyses e-commerce delivery performance
-- to identify delivery delays, evaluate seller performance,
-- and understand factors affecting delivery timelines.

-- PURPOSE OF THIS FILE:
-- 1. Create the project database.
-- 2. Select the database for further operations.
-- 3. Establish the foundation for data import and analysis.

-- ============================================================
-- STEP 1: CREATE DATABASE
-- ============================================================


CREATE DATABASE ecommerce_delivery_analysis;
USE ecommerce_delivery_analysis;
USE ecommerce_delivery_analysis;

-- ============================================================
-- STEP 2: SELECT DATABASE
-- ============================================================

USE ecommerce_delivery_analysis;

-- ============================================================
-- STEP 3: VERIFY DATABASE SELECTION
-- ============================================================

SELECT DATABASE() AS selected_database;

-- ============================================================
-- STEP 4: VIEW TABLES CREATED IN THE DATABASE
-- ============================================================

SHOW TABLES;

-- ============================================================
-- STEP 5: VERIFY IMPORTED DATASETS
-- ============================================================

SELECT 'customers' AS table_name, COUNT(*) AS total_records
FROM customers

UNION ALL

SELECT 'orders', COUNT(*) FROM orders

UNION ALL

SELECT 'order_items', COUNT(*) FROM order_items

UNION ALL

SELECT 'products', COUNT(*) FROM products

UNION ALL

SELECT 'sellers', COUNT(*) FROM sellers;

-- ============================================================
-- STEP 6: VIEW TABLE STRUCTURE
-- ============================================================

DESCRIBE orders;
DESCRIBE customers;
DESCRIBE order_items;
DESCRIBE products;
DESCRIBE sellers;
-- ============================================================
-- END OF SCHEMA SETUP
-- ============================================================
