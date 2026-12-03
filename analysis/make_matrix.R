library(here)
source(here("data","get_data.R"))

matrix_data <- function(df){
  X <- model.matrix(readmitted ~ ., data = df)[, -1]
  return(X)
}
