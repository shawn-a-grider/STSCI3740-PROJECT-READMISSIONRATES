# Classification tree for predicting readmission
# Follows the course tree lecture / ISLR Chapter 8 lab: grow a tree,
# choose its size by cross-validation, prune, then evaluate on the test set

library(here)
library(tree)
source(here("data", "get_data.R"))   # creates df (takes about a minute)

# tree() needs categories stored as factors, and a factor y for classification
df[] <- lapply(df, function(v) if (is.character(v)) factor(v) else v)
df$readmitted <- factor(df$readmitted)

# Same split as the rest of the group: set.seed(123), 80% train
set.seed(123)
train_indices <- sample(1:nrow(df), round(nrow(df) * 0.8))
train <- df[train_indices, ]
test <- df[-train_indices, ]

# 1. Grow a large tree on the training data (mindev lowered so it can grow past a few splits)
tree.fit <- tree(readmitted ~ ., data = train,
                 control = tree.control(nobs = nrow(train), mindev = 0.0005))
summary(tree.fit)

# 2. Choose the size by 10-fold CV on the misclassification rate
set.seed(123)
cv.out <- cv.tree(tree.fit, FUN = prune.misclass)
cv.out
best.size <- min(cv.out$size[cv.out$dev == min(cv.out$dev)])  # smallest tree with the lowest CV error
best.size

# 3. Prune to that size
prune.fit <- prune.misclass(tree.fit, best = best.size)
summary(prune.fit)

# 4. Evaluate on the test set
tree.pred <- predict(prune.fit, test, type = "class")
table(tree.pred, test$readmitted)
y.test <- test$readmitted
test.error <- mean(tree.pred != y.test)
sensitivity <- mean(tree.pred[y.test == 1] == 1)
baseline.error <- mean(y.test != 0)   # always predict "not readmitted"
se <- sqrt(test.error * (1 - test.error) / nrow(test))
ci <- test.error + c(-1.96, 1.96) * se  # 95% confidence interval for the test error
round(c(baseline = baseline.error, test.error = test.error, ci.low = ci[1], ci.high = ci[2],
        sensitivity = sensitivity), 4)

# For comparison: the full (unpruned) tree on the test set
full.pred <- predict(tree.fit, test, type = "class")
round(c(full.test.error = mean(full.pred != y.test), full.sensitivity = mean(full.pred[y.test == 1] == 1)), 4)

# Figures for the report
png(here("analysis", "nonparametricmodels", "decisiontrees", "tree_cv.png"), width = 1600, height = 1100, res = 220)
plot(cv.out$size, cv.out$dev / nrow(train), type = "b", pch = 19,
     xlab = "Number of terminal nodes", ylab = "CV misclassification rate")
abline(v = best.size, lty = 2, col = "red")
dev.off()

png(here("analysis", "nonparametricmodels", "decisiontrees", "full_tree.png"), width = 2400, height = 1400, res = 220)
plot(tree.fit)
text(tree.fit, pretty = 0, cex = 0.6)
dev.off()
