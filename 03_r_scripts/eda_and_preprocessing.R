# ============================================================
# PROJECT: E-Commerce Delivery Performance Analysis
# FILE: eda_and_preprocessing.R
# PURPOSE: Exploratory Data Analysis and Preprocessing
# ============================================================

#DATA IMPORT

# Step 1: Import the dataset

delivery_data <- read.csv(file.choose(),
                          stringsAsFactors = FALSE)

# Step 2: Verify successful data import

# Check whether the dataset exists
exists("delivery_data")

# Display first six records
head(delivery_data)

# Check number of rows and columns
dim(delivery_data)

# Check dataset structure
str(delivery_data)


# Verify dataset availability

head(delivery_data)


#EDA – Exploratory Data Analysis


# ============================================================
# EDA STEP 1: DATASET OVERVIEW
# ============================================================

# 1. Display dataset dimensions

dim(delivery_data)

# 2. Display column names

colnames(delivery_data)

# 3. Examine dataset structure

glimpse(delivery_data)

# 4. Check number of unique orders

n_distinct(delivery_data$order_id)


# ============================================================
# EDA STEP 2: MISSING VALUES AND DUPLICATES
# ============================================================

# 1. Count missing values in each column

colSums(is.na(delivery_data))

# 2. Identify duplicate order records

sum(duplicated(delivery_data$order_id))

# 3. Check delivery status distribution

delivery_data %>%
  count(delivery_status)


# ============================================================
# EDA STEP 3: DESCRIPTIVE STATISTICS
# ============================================================

# Load Required Packages
library(dplyr)
library(ggplot2)

delivery_data %>%
  filter(delivery_status != "Not Delivered") %>%
  summarise(
    average_delivery_days = mean(actual_delivery_days, na.rm = TRUE),
    median_delivery_days = median(actual_delivery_days, na.rm = TRUE),
    average_delay_days = mean(delivery_delay_days, na.rm = TRUE)
  )

# Step 4: Delivery Status Distribution

delivery_data %>%
  count(delivery_status) %>%
  ggplot(aes(x = delivery_status, y = n, fill = delivery_status)) +
  geom_col() +
  labs(
    title = "Distribution of Delivery Status",
    x = "Delivery Status",
    y = "Number of Orders"
  ) +
  theme_minimal()

# Step 5: Delivery Time Distribution

ggplot(delivery_data %>% filter(!is.na(actual_delivery_days)),
       aes(x = actual_delivery_days)) +
  geom_histogram(binwidth = 2, fill = "steelblue", color = "white") +
  labs(
    title = "Distribution of Actual Delivery Time",
    x = "Actual Delivery Days",
    y = "Number of Orders"
  ) +
  theme_minimal()

# Step 6: Outlier Analysis

ggplot(delivery_data %>% filter(!is.na(actual_delivery_days)),
       aes(y = actual_delivery_days)) +
  geom_boxplot(fill = "lightblue") +
  labs(
    title = "Outlier Analysis of Delivery Time",
    y = "Actual Delivery Days"
  ) +
  theme_minimal()

# Step 7: Correlation Analysis

correlation_data <- delivery_data %>%
  select(actual_delivery_days, delivery_delay_days) %>%
  na.omit()

cor(correlation_data)

# Step 8: Export Cleaned Dataset

write.csv(delivery_data,
          "cleaned_delivery_analysis.csv",
          row.names = FALSE)

# Step 9: Verify Dataset Export

getwd()
file.exists("cleaned_delivery_analysis.csv")

browseURL(getwd())
