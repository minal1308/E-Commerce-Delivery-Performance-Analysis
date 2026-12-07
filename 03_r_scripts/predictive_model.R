# Step 1: Import the Cleaned Dataset

delivery_data <- read.csv(file.choose(),
                          stringsAsFactors = FALSE)

# Verify Dataset
dim(delivery_data)
head(delivery_data)
str(delivery_data)

# Step 2: Prepare Data for Modelling

library(dplyr)

model_data <- delivery_data %>%
  filter(delivery_status != "Not Delivered") %>%
  mutate(
    delayed = ifelse(delivery_status == "Delayed", 1, 0)
  )

# Check the prepared data
dim(model_data)
table(model_data$delayed)

# Step 3: Select Variables for Modelling

model_data <- model_data %>%
  select(
    delayed,
    total_items,
    purchase_month
  )

# Check selected variables
str(model_data)
summary(model_data)

# Step 4: Split Data into Training and Testing Sets

set.seed(123)

train_index <- sample(
  seq_len(nrow(model_data)),
  size = 0.8 * nrow(model_data)
)

train_data <- model_data[train_index, ]
test_data <- model_data[-train_index, ]

# Check dataset sizes
dim(train_data)
dim(test_data)

# Step 5: Build Logistic Regression Model

logistic_model <- glm(
  delayed ~ total_items + purchase_month,
  data = train_data,
  family = binomial
)

# View model results
summary(logistic_model)

# Step 6: Generate Predictions

predicted_probabilities <- predict(
  logistic_model,
  newdata = test_data,
  type = "response"
)

predicted_class <- ifelse(predicted_probabilities >= 0.5, 1, 0)

head(predicted_class)

# Step 7: Evaluate Model Performance

confusion_matrix <- table(
  Actual = test_data$delayed,
  Predicted = predicted_class
)

confusion_matrix

accuracy <- sum(diag(confusion_matrix)) / sum(confusion_matrix)

accuracy

# Step 8: Export Model Predictions

prediction_results <- data.frame(
  Actual_Delivery_Status = test_data$delayed,
  Predicted_Delivery_Status = predicted_class,
  Delay_Probability = predicted_probabilities
)

write.csv(
  prediction_results,
  "delivery_prediction_results.csv",
  row.names = FALSE
)
