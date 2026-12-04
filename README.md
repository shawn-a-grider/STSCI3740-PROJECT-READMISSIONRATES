# STSCI3740-PROJECT-READMISSIONRATES
"US Hospital data. The goal is to predict the patient readmission. A detailed description of the data is in the UCI website. https://archive.ics.uci.edu/dataset/296/diabetes+130-us+hospitals+for+years+1999-2008"

1: get started quick for mac os
```bash
git clone https://github.com/shawn-a-grider/STSCI3740-PROJECT-READMISSIONRATES
cd STSCI3740-PROJECT-READMISSIONRATES
Rscript install_packages.R
open STSCI3740-PROJECT-READMISSIONRATES.Rproj
```


2:
clone 
```bash
git clone https://github.com/shawn-a-grider/STSCI3740-PROJECT-READMISSIONRATES
```

Install the dependencies with 

```bash
Rscript install_packages.R
```

For working in the project first use

```bash
open STSCI3740-PROJECT-READMISSIONRATES.Rproj
```

For loading the cleaned data into an R script for analyzing data, use 

```Rscript
library(here)
source(here("data","get_data.R"))
```

The data can then be called as 
```Rscript
df
```
which is type dataframe in R.

Verify with 

```Rscript
names(df)
```

which should return 

 [1] "gender"                   "age"                      "discharge_disposition_id" "time_in_hospital"        
 [5] "num_lab_procedures"       "num_procedures"           "num_medications"          "number_outpatient"       
 [9] "number_emergency"         "number_inpatient"         "number_diagnoses"         "max_glu_serum"           
[13] "A1Cresult"                "metformin"                "repaglinide"              "nateglinide"             
[17] "chlorpropamide"           "glimepiride"              "acetohexamide"            "glipizide"         
[21] "glyburide"                "tolbutamide"              "pioglitazone"             "rosiglitazone"           
[25] "acarbose"                 "miglitol"                 "troglitazone"             "tolazamide"              
[29] "insulin"                  "glyburide.metformin"      "glipizide.metformin"      "metformin.rosiglitazone" 
[33] "metformin.pioglitazone"   "change"                   "diabetesMed"              "readmitted"              
[37] "Caucasian"                "AfricanAmerican"          "Asian"                    "Hispanic" 

Easily put the predictors in matrix form by putting 
```
source(here("analysis","make_matrix.R"))
```
at the top of your file. 

get matrix X with 
```Rscript
X <- matrix_data(df)
```
