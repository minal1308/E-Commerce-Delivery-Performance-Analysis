
# Data Dictionary
## E-Commerce Delivery Performance Analysis

### 1. Dataset Description
This project uses the Olist Brazilian E-Commerce Public Dataset to analyse e-commerce delivery performance and identify factors associated with delivery delays.

The working dataset contains 1,000 records and 15 columns.

### 2. Data Source
**Original Dataset:** Brazilian E-Commerce Public Dataset by Olist

**Source:** https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce

### 3. Column Descriptions

| Column Name | Description |
|---|---|
| order_id | Unique order identification number |
| customer_id | Unique customer identification number |
| customer_city | City of the customer |
| customer_state | State of the customer |
| order_status | Current status of the order |
| order_purchase_timestamp | Date and time when the order was placed |
| purchase_month | Month in which the order was placed |
| order_delivered_customer_date | Actual date of customer delivery |
| order_estimated_delivery_date | Estimated delivery date |
| total_items | Total number of items in the order |
| total_order_value | Total monetary value of the order |
| total_freight | Total freight charges |
| actual_delivery_days | Number of days between order placement and actual delivery |
| delivery_delay_days | Difference between actual and estimated delivery dates; positive values indicate delays, while zero or negative values indicate on-time delivery |
| delivery_status | Classification of the order as On Time, Delayed or Not Delivered |

### 4. Data Preparation
The dataset was processed using MySQL for data cleaning, transformation and analytical queries. R was used for exploratory data analysis, visualisation and logistic regression modelling. The prepared dataset and model prediction outputs were subsequently used in Power BI for dashboard development.

### 5. Data Limitations
- The working dataset contains 1,000 records.
- The total_order_value and total_freight columns contain substantial missing values and were not considered reliable for quantitative analysis.
- The predictive model's performance should be interpreted with consideration of the dataset size and class imbalance.

### 6. Tools Used
- MySQL – Data cleaning and SQL analysis
- R / RStudio – Exploratory data analysis and predictive modelling
- Power BI – Interactive dashboard development
