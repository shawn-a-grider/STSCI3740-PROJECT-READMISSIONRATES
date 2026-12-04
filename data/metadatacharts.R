library(dplyr)
library(tidyr)
library(knitr)
library(here)
source(here("data","get_data.R"))
summary_table <- df %>%
  summarize(
    `Total Encounters` = format(n(), big.mark = ","),
    `Avg. Days in Hospital` = sprintf("%.2f", mean(time_in_hospital, na.rm = TRUE)),
    `Avg. Lab Procedures` = sprintf("%.2f", mean(num_lab_procedures, na.rm = TRUE)),
    `Avg. Medications` = sprintf("%.2f", mean(num_medications, na.rm = TRUE)),
    `Avg. Diagnoses` = sprintf("%.2f", mean(number_diagnoses, na.rm = TRUE))
  ) %>%
  pivot_longer(
    cols = everything(),
    names_to = "Metric",
    values_to = "Value"
  )

kable(
  summary_table,
  format = "latex",
  booktabs = TRUE,
  align = c("l", "r"),
  caption = "Dataset Encounter Summary Statistics"
)