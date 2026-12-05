library(glmnet)
library(here)
source(here("data","get_data.R"))
source(here("analysis","make_matrix.R"))

set.seed(123)

df_new <- df[, sapply(df, function(x) length(unique(na.omit(x))) >= 2)]
train_indices <- sample(1:nrow(df_new),round(nrow(df) * 0.8))
X_full <- matrix_data(df_new)

X_train <- X_full[train_indices, ]
y_train <- df_new$readmitted[train_indices]
X_test <- X_full[-train_indices, ]
y_test <- df_new$readmitted[-train_indices]

## ridge

cv.out=cv.glmnet(X_train,y_train,alpha=0, family= "binomial")
bestlam=cv.out$lambda.min
bestlam
ridge.mod=glmnet(X_train,y_train,alpha=0,lambda=bestlam, family = "binomial")
coef(ridge.mod)
print(ridge.mod)




cv.out=cv.glmnet(X_train,y_train,alpha=1, family= "binomial")
bestlamb=cv.out$lambda.min
bestlamb
lasso.mod=glmnet(X_train,y_train,alpha=1,lambda=bestlamb, family = "binomial")
coef(lasso.mod)
print(lasso.mod)




n <- nrow(X_train)


k_lasso <- lasso.mod$df + 1  
dev_lasso <- deviance(lasso.mod)

aic_lasso <- dev_lasso + 2 * k_lasso
bic_lasso <- dev_lasso + log(n) * k_lasso

aic_lasso
bic_lasso


k_ridge <- ridge.mod$df + 1  
dev_ridge <- deviance(ridge.mod)

aic_ridge <- dev_ridge + 2 * k_ridge
bic_ridge <- dev_ridge + log(n) * k_ridge

aic_ridge
bic_ridge

ridge_probs <- as.vector(predict(ridge.mod, newx = X_test, type = "response"))
lasso_probs <- as.vector(predict(lasso.mod, newx = X_test, type = "response"))
ridge_acc <- mean((ridge_probs > 0.5) == y_test)
lasso_acc <- mean((lasso_probs > 0.5) == y_test)
ridge_acc
lasso_acc
