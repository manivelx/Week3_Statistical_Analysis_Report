<p align="center">
  <strong>STATISTICAL ANALYSIS · PREDICTIVE MODELING</strong>
</p>
<p align="center">
  <img src="https://img.shields.io/badge/R-276DC3?style=flat-square&logo=r&logoColor=white" alt="R" />
  <img src="https://img.shields.io/badge/Logistic_Regression-2F6F9F?style=flat-square" alt="Logistic Regression" />
  <img src="https://img.shields.io/badge/Random_Forest-397A57?style=flat-square" alt="Random Forest" />
  <img src="https://img.shields.io/badge/10--Fold_CV-6B7280?style=flat-square" alt="10-fold cross validation" />
  <img src="https://img.shields.io/badge/ROC--AUC-E4572E?style=flat-square" alt="ROC AUC evaluation" />
  <img src="https://img.shields.io/badge/Exploratory_Analysis-7556A8?style=flat-square" alt="Exploratory statistical analysis" />
</p>

# Statistical Analysis and Predictive Modeling using R — Week 3 Task

**Author:** Manivel R  
**Internship:** R Data Analyst Virtual Internship (Week 3)

## Overview
Full statistical analysis and predictive modeling pipeline in R, using the **Pima Indians Diabetes** dataset (via `mlbench::PimaIndiansDiabetes2`) to predict diabetes onset.

## Week 3 scope

This repository documents the Week 3 R Data Analyst internship task: exploratory statistical analysis and a predictive-modelling exercise using `mlbench::PimaIndiansDiabetes2`. The primary deliverables are `week3_analysis.R`, its recorded console output, generated plots and `Week3_Statistical_Analysis_Report.docx`. The separate `Week4_Comprehensive_Report.docx` is retained as an additional file; it is not part of the Week 3 script or results described here.

## Methodology

1. **Dataset and missing-value audit** — load `PimaIndiansDiabetes2` (768 observations) and inspect missing values.
2. **Data cleaning** — replace missing numeric values with each column's median. The recorded run imputes glucose (5), blood pressure (35), triceps (227), insulin (374) and BMI/mass (11).
3. **Exploratory analysis** — distributions and boxplots, Shapiro–Wilk tests, Pearson correlations, Welch two-sample t-tests and a chi-square test of age group against diabetes outcome. The group-comparison p-values are exploratory and are not adjusted for multiple testing.
4. **Model split** — stratified 75/25 partition (576 training rows and 192 test rows; `set.seed(42)`).
5. **Logistic regression** — `caret` 10-fold cross-validation on the training partition, selecting by ROC; evaluate the resulting model on the held-out test partition.
6. **Diagnostics and benchmark** — confusion matrix, ROC/AUC, McFadden's pseudo R², VIF and residual plots; compare with a 500-tree Random Forest trained on the same training partition and evaluated on the same test partition.

**Methodological limitation:** the current script performs median imputation before the train/test split. This allows information from the eventual test partition to influence the imputation medians (data leakage). Treat the reported test metrics as results from the existing script, not as a leakage-free final estimate. A corrected experiment should calculate imputation medians on the training data only, apply those medians to the test data, rerun both models and regenerate the report and outputs. The Random Forest is a single fit on the training partition; it does not use the 10-fold cross-validation applied to Logistic Regression.

## Recorded results

The following values are from the committed `outputs_log.txt` and represent evaluation on the 192-row held-out partition from the current script run.

| Model | AUC | Accuracy | Sensitivity | Specificity |
|---|---:|---:|---:|---:|
| Logistic Regression | 0.8362 | 0.7708 | 0.5672 | 0.8800 |
| Random Forest | 0.7989 | 0.7604 | 0.5970 | 0.8480 |

These are recorded results, not a claim of generalisable clinical performance. The dataset is an educational benchmark, and the pre-split imputation limitation above should be addressed before treating the metrics as a final unbiased comparison.

## Repo contents
- `week3_analysis.R` — complete, reproducible R script
- `outputs_log.txt` — full console output from the script run
- `plots/` — all generated figures (distribution, boxplots, correlation matrix, ROC curves, residual diagnostics, variable importance)
- `Week3_Statistical_Analysis_Report.docx` — full written report
- `Week4_Comprehensive_Report.docx` — separate Week 4 document retained in the repository; not part of this Week 3 analysis

## Reproduce the recorded analysis

Run from the repository root. The script creates `plots/` if needed and writes its console output to `outputs_log.txt`.

```r
install.packages(c("mlbench", "ggplot2", "corrplot", "caret", "pROC", "randomForest", "car"))
source("week3_analysis.R")
```

For a methodologically corrected rerun, first move median estimation into the training-data workflow and apply the training medians to the held-out data. The committed metrics and report will need to be regenerated after that change.

## Interpretation

The recorded analysis identifies plasma glucose, BMI (`mass` in the dataset), pregnancy count and diabetes pedigree function as important predictors in this sample. Logistic Regression has the higher recorded AUC than the Random Forest in this particular split (0.8362 vs. 0.7989), while Random Forest has higher sensitivity (0.5970 vs. 0.5672). This single split and small benchmark do not establish that Logistic Regression is universally better or that the relationship is generally linear. Interpret these findings alongside the data-leakage limitation described above.
