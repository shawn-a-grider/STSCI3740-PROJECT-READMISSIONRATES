library(here)
source(here("data","get_data.R"))

matrix_data <- function(df){
  X <- sparse.model.matrix(readmitted ~ ., data = df)[, -1]
  return(X)
}
