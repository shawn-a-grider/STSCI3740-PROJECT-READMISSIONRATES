library(glmnet)
library(here)
source(here("data","get_data.R"))
source(here("analysis","make_matrix.R"))

set.seed(123)
train_indices <- sample(1:nrow(df),round(nrow(df) * 0.8))


X_train <- matrix_data(df[train_indices, ])
y_train <- df$readmitted[train_indices]
X_test <- matrix_data(df[-train_indices, ])
y_test <- df$readmitted[-train_indices]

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

