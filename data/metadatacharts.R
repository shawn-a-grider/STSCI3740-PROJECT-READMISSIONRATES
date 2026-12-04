install.packages("knitr")

library(dplyr)
library(tidyr)
library(knitr)
library(here)
source(here("data","get_data.R"))
summary_table <- df %>%
  summarize(
    `Total Encounters` = format(n(), big.mark = ","),
    `Avg. Days in Hospital` = sprintf("%.2f", mean(time_in_hospital)),
    `Avg. Lab Procedures` = sprintf("%.2f", mean(num_lab_procedures)),
    `Avg. Medications` = sprintf("%.2f", mean(num_medications)),
    `Avg. Diagnoses` = sprintf("%.2f", mean(number_diagnoses))
  ) %>%
  pivot_longer(
    cols = everything(),
    names_to = "Variable",
    values_to = "Average"
  )

kable(
  summary_table,
  format = "latex",
  booktabs = TRUE,
  align = c("l", "r"),
  caption = "Encounter Statistics"
)


sum_table <- df %>%
  summarize(
    `Total Patients`   = format(n(), big.mark = ","),
    `Gender Male`      = format(sum(gender == "Male"), big.mark = ","),
    `Gender Female`    = format(sum(gender == "Female"), big.mark = ","),
    `Gender Other`     = format(sum(gender == "Unknown/Invalid"), big.mark = ","),
    `Caucasian`        = format(sum(Caucasian == 1), big.mark = ","),
    `African American` = format(sum(AfricanAmerican == 1), big.mark = ","),
    `Hispanic`         = format(sum(Hispanic == 1), big.mark = ","),
    `Asian`            = format(sum(Asian == 1), big.mark = ","),
    `Other`            = format(sum(Caucasian == 0 & AfricanAmerican == 0 & Hispanic == 0 & Asian == 0), big.mark = ",")
  ) %>%
  pivot_longer(
    cols = everything(),
    names_to = "Categorical Variable",
    values_to = "Count"
  )



kable(
  sum_table,
  format = "latex",
  booktabs = TRUE,
  align = c("l", "r"),
  caption = "Patient Statistics"
)

readmission_table <- df %>%
  summarize(
    `Readmitted` = format(sum(readmitted == 1)),
    `Not Readmitted` = format(sum(readmitted == 0))
  ) %>%
  pivot_longer(
    cols = everything(),
    names_to = "Readmission",
    values_to = "Count"
  )

kable(
  readmission_table,
  format = "latex",
  booktabs = TRUE,
  align = c("l", "r"),
  caption = "Readmission Statistics"
)
