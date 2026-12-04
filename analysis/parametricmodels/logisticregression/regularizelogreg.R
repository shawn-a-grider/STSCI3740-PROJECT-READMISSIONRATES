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


# 78 x 1 sparse Matrix of class "dgCMatrix"
#                                         s0
# (Intercept)                   -0.629779402
# genderMale                    -0.053394421
# genderUnknown/Invalid         -3.114834013
# age[10-20)                    -0.098637006
# age[20-30)                    -0.231572760
# age[30-40)                    -0.216905591
# age[40-50)                    -0.104689432
# age[50-60)                    -0.053777697
# age[60-70)                     0.054433474
# age[70-80)                     0.190643373
# age[80-90)                     0.153190552
# age[90-100)                   -0.203359777
# discharge_disposition_id       0.005589097
# time_in_hospital               0.021080091
# num_lab_procedures             0.003085888
# num_procedures                -0.034636836
# num_medications               -0.003082386
# number_outpatient              0.076824343
# number_emergency               0.257184327
# number_inpatient               0.453441100
# number_diagnoses               0.080178509
# max_glu_serum>300              0.148708232
# max_glu_serumNone             -0.159346961
# max_glu_serumNorm             -0.046817125
# A1Cresult>8                    0.100850208
# A1CresultNone                  0.135247128
# A1CresultNorm                 -0.099383067
# metforminNo                    0.077435436
# metforminSteady               -0.070044747
# metforminUp                   -0.160080120
# repaglinideNo                  0.027494633
# repaglinideSteady              0.218395659
# repaglinideUp                 -0.096819273
# nateglinideNo                  0.092091377
# nateglinideSteady              0.249905698
# nateglinideUp                 -0.781359925
# chlorpropamideNo               0.285831440
# chlorpropamideSteady           0.356361539
# chlorpropamideUp               0.936054136
# glimepirideNo                 -0.066772794
# glimepirideSteady             -0.112728695
# glimepirideUp                 -0.286730509
# acetohexamideSteady            3.576942730
# glipizideNo                   -0.112139501
# glipizideSteady               -0.040695630
# glipizideUp                   -0.095803339
# glyburideNo                   -0.051768004
# glyburideSteady               -0.059127675
# glyburideUp                    0.027101506
# tolbutamideSteady             -0.169698394
# pioglitazoneNo                -0.114731188
# pioglitazoneSteady            -0.088028500
# pioglitazoneUp                 0.299600848
# rosiglitazoneNo                0.003505564
# rosiglitazoneSteady            0.165632923
# rosiglitazoneUp               -0.055808832
# acarboseSteady                 0.117645943
# acarboseUp                     0.833148917
# miglitolNo                    -1.222891533
# miglitolSteady                -0.887036867
# miglitolUp                     2.605693715
# troglitazoneSteady             0.838398518
# tolazamideSteady              -0.298274798
# insulinNo                     -0.064659482
# insulinSteady                 -0.155692064
# insulinUp                     -0.039310226
# glyburide.metforminNo          0.094176607
# glyburide.metforminSteady      0.095835579
# glyburide.metforminUp         -1.339488740
# glipizide.metforminSteady      0.770968851
# metformin.rosiglitazoneSteady -3.356868915
# metformin.pioglitazoneSteady  -3.018116068
# changeNo                       0.017572947
# diabetesMedYes                 0.301790638
# Caucasian                      0.264287535
# AfricanAmerican                0.248958462
# Asian                         -0.132004641
# Hispanic                       0.110589251



cv.out=cv.glmnet(X_train,y_train,alpha=1, family= "binomial")
bestlamb=cv.out$lambda.min
bestlamb
lasso.mod=glmnet(X_train,y_train,alpha=1,lambda=bestlamb, family = "binomial")
coef(lasso.mod)
print(lasso.mod)

# 78 x 1 sparse Matrix of class "dgCMatrix"
#                                         s0
# (Intercept)                   -1.506376920
# genderMale                    -0.047930139
# genderUnknown/Invalid         -1.505811951
# age[10-20)                     .          
# age[20-30)                    -0.148676804
# age[30-40)                    -0.148136096
# age[40-50)                    -0.041663312
# age[50-60)                     .          
# age[60-70)                     0.102928466
# age[70-80)                     0.242780340
# age[80-90)                     0.204726463
# age[90-100)                   -0.133442342
# discharge_disposition_id       0.005201943
# time_in_hospital               0.020256800
# num_lab_procedures             0.002949621
# num_procedures                -0.034534500
# num_medications               -0.002386588
# number_outpatient              0.075557739
# number_emergency               0.257478456
# number_inpatient               0.466245510
# number_diagnoses               0.081366530
# max_glu_serum>300              0.159836975
# max_glu_serumNone             -0.125987008
# max_glu_serumNorm              .          
# A1Cresult>8                    0.074651479
# A1CresultNone                  0.113815633
# A1CresultNorm                 -0.106296701
# metforminNo                    0.131297415
# metforminSteady               -0.020033402
# metforminUp                   -0.085697852
# repaglinideNo                  .          
# repaglinideSteady              0.159798052
# repaglinideUp                 -0.029522039
# nateglinideNo                  .          
# nateglinideSteady              0.116489198
# nateglinideUp                 -0.662189468
# chlorpropamideNo               .          
# chlorpropamideSteady           .          
# chlorpropamideUp               0.213633872
# glimepirideNo                  .          
# glimepirideSteady             -0.044047388
# glimepirideUp                 -0.185627592
# acetohexamideSteady            1.479010696
# glipizideNo                   -0.054559220
# glipizideSteady                .          
# glipizideUp                   -0.017603573
# glyburideNo                    .          
# glyburideSteady               -0.010758036
# glyburideUp                    0.030848227
# tolbutamideSteady              .          
# pioglitazoneNo                -0.011432917
# pioglitazoneSteady             .          
# pioglitazoneUp                 0.340889836
# rosiglitazoneNo                .          
# rosiglitazoneSteady            0.144199180
# rosiglitazoneUp                .          
# acarboseSteady                 0.051777877
# acarboseUp                     0.602529540
# miglitolNo                    -0.287793715
# miglitolSteady                 .          
# miglitolUp                     1.113007145
# troglitazoneSteady             0.427545236
# tolazamideSteady              -0.163053824
# insulinNo                     -0.014723821
# insulinSteady                 -0.120360705
# insulinUp                     -0.008755323
# glyburide.metforminNo          .          
# glyburide.metforminSteady      .          
# glyburide.metforminUp         -1.039722303
# glipizide.metforminSteady      0.456275835
# metformin.rosiglitazoneSteady -1.622430772
# metformin.pioglitazoneSteady  -0.700403181
# changeNo                       .          
# diabetesMedYes                 0.316370523
# Caucasian                      0.262909416
# AfricanAmerican                0.247208278
# Asian                         -0.093892559
# Hispanic                       0.088702616
