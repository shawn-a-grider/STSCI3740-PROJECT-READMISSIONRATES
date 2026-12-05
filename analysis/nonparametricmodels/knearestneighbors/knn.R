library(here)
library(class)
library(FNN)

source(here("data", "get_data.R"))

age_map <- c(
  "[0-10)" = 5,
  "[10-20)" = 15,
  "[20-30)" = 25,
  "[30-40)" = 35,
  "[40-50)" = 45,
  "[50-60)" = 55,
  "[60-70)" = 65,
  "[70-80)" = 75,
  "[80-90)" = 85,
  "[90-100)" = 95
)

df$age_mid <- unname(age_map[as.character(df$age)])

set.seed(123)

train_indices <- sample(
  1:nrow(df),
  round(nrow(df) * 0.8)
)

train_data <- df[train_indices, ]
test_data <- df[-train_indices, ]

print(nrow(train_data))
print(nrow(test_data))

features <- c(
  "age_mid",
  "time_in_hospital",
  "num_lab_procedures",
  "num_procedures",
  "num_medications",
  "number_outpatient",
  "number_emergency",
  "number_inpatient",
  "number_diagnoses"
)

stopifnot(!anyNA(df[, features]))

set.seed(124)

pilot_ids <- sample(
  1:nrow(train_data),
  5000
)

pilot <- train_data[pilot_ids, ]

val_ids <- sample(
  1:nrow(pilot),
  1000
)

fit <- pilot[-val_ids, ]
validation <- pilot[val_ids, ]

print(nrow(fit))
print(nrow(validation))

mu <- colMeans(fit[, features])
sigma <- apply(fit[, features], 2, sd)

sigma[sigma == 0] <- 1

x_fit <- scale(
  fit[, features],
  center = mu,
  scale = sigma
)

x_val <- scale(
  validation[, features],
  center = mu,
  scale = sigma
)

print(colMeans(x_fit))
print(apply(x_fit, 2, sd))

pilot_k_values <- c(
  1, 3, 5, 7, 11, 15,
  21, 31, 41, 61, 81, 101
)

val_accuracy <- sapply(pilot_k_values, function(k) {
  
  pred <- knn(
    train = x_fit,
    test = x_val,
    cl = factor(fit$readmitted, levels = c(0, 1)),
    k = k
  )
  
  mean(
    pred == factor(validation$readmitted,
                   levels = c(0, 1))
  )
})

print(data.frame(
  K = pilot_k_values,
  Validation_Accuracy = val_accuracy
))

best_k <- pilot_k_values[which.max(val_accuracy)]

cat("Pilot selected K:", best_k, "\n")

cv_k_values <- c(
  15, 31, 51, 71, 81, 91,
  101, 151, 201, 301, 401
)

set.seed(125)

folds <- sample(
  rep(1:5, length.out = nrow(train_data))
)

cv_accuracy <- matrix(
  NA_real_,
  nrow = 5,
  ncol = length(cv_k_values)
)

for (i in 1:5) {
  
  fold_train <- train_data[folds != i, ]
  fold_val <- train_data[folds == i, ]
  
  mu <- colMeans(fold_train[, features])
  sigma <- apply(fold_train[, features], 2, sd)
  
  sigma[sigma == 0] <- 1
  
  train.X <- scale(
    fold_train[, features],
    center = mu,
    scale = sigma
  )
  
  val.X <- scale(
    fold_val[, features],
    center = mu,
    scale = sigma
  )
  
  train.Y <- as.integer(
    as.character(fold_train$readmitted)
  )
  
  val.Y <- as.integer(
    as.character(fold_val$readmitted)
  )
  
  nearest <- FNN::get.knnx(
    data = train.X,
    query = val.X,
    k = max(cv_k_values)
  )$nn.index
  
  neighbor.Y <- matrix(
    train.Y[as.vector(nearest)],
    nrow = nrow(nearest),
    ncol = ncol(nearest)
  )
  
  for (j in 1:length(cv_k_values)) {
    
    k <- cv_k_values[j]
    
    probabilities <- rowMeans(
      neighbor.Y[, 1:k, drop = FALSE]
    )
    
    predictions <- ifelse(probabilities > 0.5, 1, 0)
    
    cv_accuracy[i, j] <- mean(
      predictions == val.Y
    )
  }
  
  cat("Completed fold", i, "of 5\n")
}

mean_accuracy <- colMeans(cv_accuracy)

print(data.frame(
  K = cv_k_values,
  Accuracy = mean_accuracy
))

best_k_cv <- cv_k_values[which.max(mean_accuracy)]

print(best_k_cv)
print(mean_accuracy)
print(cv_k_values)

library(ggplot2)

cv_results <- data.frame(
  K = cv_k_values,
  Accuracy = mean_accuracy
)

ggplot(cv_results, aes(x = K, y = Accuracy)) +
  geom_line(color = "steelblue", linewidth = 1) +
  geom_point(color = "steelblue", size = 2.5) +
  geom_vline(
    xintercept = best_k_cv,
    linetype = "dashed",
    color = "red"
  ) +
  scale_x_continuous(
    breaks = c(15, 51, 101, 151, 201, 301, 401)
  ) +
  labs(
    title = "5-Fold Cross-Validation for KNN",
    x = "Number of Neighbors (K)",
    y = "Mean Cross-Validation Accuracy"
  ) +
  theme_minimal()

mu <- colMeans(train_data[, features])
sigma <- apply(train_data[, features], 2, sd)
sigma[sigma == 0] <- 1

x_train <- scale(
  train_data[, features],
  center = mu,
  scale = sigma
)

x_test <- scale(
  test_data[, features],
  center = mu,
  scale = sigma
)

pred_test <- knn(
  train = x_train,
  test = x_test,
  cl = factor(train_data$readmitted, levels = c(0, 1)),
  k = best_k_cv
)

actual <- factor(test_data$readmitted, levels = c(0, 1))

test_accuracy <- mean(pred_test == actual)

confusion_matrix <- table(
  Predicted = pred_test,
  Actual = actual
)

tp <- sum(pred_test == "1" & actual == "1")
fp <- sum(pred_test == "1" & actual == "0")
fn <- sum(pred_test == "0" & actual == "1")

precision <- if (tp + fp > 0) tp / (tp + fp) else NA_real_
recall <- if (tp + fn > 0) tp / (tp + fn) else NA_real_

print(test_accuracy)
print(precision)
print(recall)
print(confusion_matrix)

cm_df <- as.data.frame(confusion_matrix)

cm_df$Predicted <- factor(
  cm_df$Predicted,
  levels = c("0", "1"),
  labels = c("Not Readmitted", "Readmitted")
)

cm_df$Actual <- factor(
  cm_df$Actual,
  levels = c("0", "1"),
  labels = c("Not Readmitted", "Readmitted")
)

ggplot(cm_df, aes(x = Actual, y = Predicted, fill = Freq)) +
  geom_tile(color = "white", linewidth = 1) +
  geom_text(aes(label = Freq), size = 6) +
  scale_fill_gradient(low = "lightblue", high = "steelblue") +
  labs(
    title = "KNN Confusion Matrix",
    subtitle = paste("K =", best_k_cv),
    x = "Actual Readmission Status",
    y = "Predicted Readmission Status",
    fill = "Patients"
  ) +
  theme_minimal(base_size = 12)


ci <- binom.test(
  sum(pred_test == actual),
  length(actual)
)$conf.int

print(ci)

ci_data <- data.frame(
  Model = "KNN",
  Accuracy = test_accuracy,
  Lower = ci[1],
  Upper = ci[2]
)

ggplot(ci_data, aes(x = Model, y = Accuracy)) +
  geom_point(size = 4, color = "steelblue") +
  geom_errorbar(
    aes(ymin = Lower, ymax = Upper),
    width = 0.15,
    linewidth = 1,
    color = "steelblue"
  ) +
  scale_y_continuous(
    labels = scales::percent_format(accuracy = 0.1)
  ) +
  coord_cartesian(ylim = c(0.58, 0.67)) +
  labs(
    title = "KNN Test Accuracy with 95% Confidence Interval",
    x = NULL,
    y = "Test Accuracy"
  ) +
  theme_minimal(base_size = 13)

test_error <- 1 - test_accuracy
cv_error <- 1 - max(mean_accuracy)

print(test_error)
print(cv_error)

incorrect <- sum(pred_test != actual)

error_ci <- binom.test(
  incorrect,
  length(actual)
)$conf.int

print(error_ci)
