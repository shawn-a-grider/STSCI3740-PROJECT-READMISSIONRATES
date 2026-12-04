library(glmnet)
library(here)
source(here("data","get_data.R"))
jsource(here("analysis","make_matrix.R"))


X <- matrix_data(df)

grid <- 10^seq(10,-2,length=100)
### going to be ridge and lasso on logistic regression
