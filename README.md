# E-Commerce Delivery Performance Analysis

## 1. Project Title & Executive Summary

### Project Overview
This project analyses e-commerce delivery performance using the Olist Brazilian E-Commerce Public Dataset. It aims to identify delivery patterns, examine delays and explore the use of predictive analytics to support better logistics and operational decisions.

### Business Problem
Timely delivery plays an important role in customer satisfaction and operational efficiency. Delivery delays can affect customer experience and indicate potential weaknesses in logistics operations.

### Project Scope
The analysis uses a working dataset of 1,000 records and 15 columns to examine delivery performance, identify delay patterns, build a logistic regression model and present insights through an interactive Power BI dashboard.

## 2. Tech Stack

| Tool | Purpose |
|---|---|
| MySQL Workbench (MySQL) | Database creation, data cleaning, transformation and SQL analysis |
| R / RStudio | Exploratory data analysis, visualisation and predictive modelling |
| dplyr | Data manipulation and analysis |
| ggplot2 | Data visualisation |
| Base R | Logistic regression, train-test split and model evaluation |
| Power BI Desktop | Interactive dashboard development |
| GitHub | Project documentation and version management |

## 3. Data Pipeline & Architecture

The project follows an end-to-end analytical workflow:

1. **Data Source:** Olist Brazilian E-Commerce Public Dataset.
2. **SQL:** Data preparation, cleaning, transformation and analytical queries using MySQL.
3. **R:** Exploratory data analysis, visualisation and logistic regression modelling.
4. **Power BI:** Development of interactive dashboards to present delivery trends and predictive results.
5. **Business Insights:** Interpretation of findings and recommendations for improving delivery performance.

### Workflow

`Olist Dataset → MySQL → R / RStudio → Power BI → Business Recommendations`

## 4. Key SQL Code Highlights

SQL was used to prepare and analyse the delivery dataset.

Key analytical techniques include:

- **Common Table Expressions (CTEs):** Used to organise complex analytical queries into manageable steps.
- **Window Functions:** Used to perform analytical calculations across related records without combining rows into a single aggregated result.
- **Analytical Views:** Used to organise the prepared delivery data for further analysis and reporting.

The SQL scripts are available in the `sql/` folder.

## 5. R Modeling Insights & Validation

R was used for exploratory data analysis and predictive modelling.

### Exploratory Data Analysis
- Examined delivery status distribution and missing values.
- Analysed actual delivery time and delivery delays.
- Created visualisations using ggplot2.

### Predictive Modelling
A logistic regression model was developed to estimate the probability of delivery delays.

- Target variable: Delivery delay (Delayed / Not Delayed).
- Predictors: Total items and purchase month.
- Data split: 80% training data and 20% testing data.
- Model evaluation: Confusion matrix and prediction accuracy.

The model's predictive performance should be interpreted considering the limited dataset size and imbalance between on-time and delayed orders.

## 6. Dashboard Preview

The Power BI dashboard presents delivery performance through three pages:

### Page 1 – Delivery Overview
Overall delivery performance and key operational indicators.

### Page 2 – Delivery Performance & Delay Analysis
Analysis of delivery timelines, delays and delivery status patterns.

### Page 3 – Predictive Delivery Performance Analysis
Presentation of logistic regression predictions and model evaluation results.

Dashboard screenshots are available in the `assets/dashboard_previews/` folder.

## 7. Business Insights & Strategic Recommendations

Based on the analysis of the 1,000-record working dataset:

- **Monitor delivery performance:** Track on-time delivery rates regularly to identify changes in operational performance.
- **Investigate delayed orders:** Examine the 75 delayed orders to identify recurring causes and opportunities for improvement.
- **Follow up on undelivered orders:** Review the 25 orders classified as not delivered to identify unresolved delivery issues.
- **Improve regional logistics:** Examine delivery performance across customer states to identify locations requiring operational attention.
- **Use predictive insights cautiously:** Explore delay probability estimates to identify potentially high-risk orders, while considering the model's validation results.

## Tools & Project Structure

The repository contains SQL scripts, R scripts, prepared datasets, Power BI dashboard files and project visualisations.

## Data Source

Olist Brazilian E-Commerce Public Dataset:

https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce

**Note:** This project uses a 1,000-record working dataset derived from the original public dataset. The findings are specific to the selected sample and should not be generalised to the entire Olist dataset.
