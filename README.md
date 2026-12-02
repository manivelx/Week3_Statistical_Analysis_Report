<p align="center">
  <img src="https://capsule-render.vercel.app/api?type=rect&color=0:101010,100:351010&height=170&section=header&text=Statistical%20Analysis%20%C2%B7%20Week%2003&fontSize=40&fontColor=ffffff&fontAlignY=42&desc=R%20%C2%B7%20STATISTICS%20%C2%B7%20PREDICTIVE%20MODELLING&descAlignY=70&descSize=14" alt="Statistical Analysis · Week 03 — R · STATISTICS · PREDICTIVE MODELLING" width="100%" />
</p>

<p align="center">
  <img src="https://img.shields.io/badge/BUILT%20BY-MANIVELX-E53935?style=for-the-badge&labelColor=171717" alt="Built by manivelx" />
  <a href="https://github.com/manivelx"><img src="https://img.shields.io/badge/GITHUB-%40manivelx-ffffff?style=for-the-badge&logo=github&logoColor=white&labelColor=171717" alt="GitHub profile" /></a>
  <a href="https://manivelx.github.io"><img src="https://img.shields.io/badge/PORTFOLIO-VISIT-E53935?style=for-the-badge&labelColor=171717" alt="Portfolio" /></a>
</p>

---

**Author:** Manivel R
**Internship:** R Data Analyst Virtual Internship (Week 3)

## Overview
Full statistical analysis and predictive modeling pipeline in R, using the **Pima Indians
Diabetes** dataset (via `mlbench::PimaIndiansDiabetes2`) to predict diabetes onset.

## Pipeline
1. **Data cleaning** — missing-value audit and median imputation
2. **Exploratory statistical analysis** — distribution plots, Shapiro-Wilk normality tests,
   Pearson correlation matrix, Welch t-tests, chi-square test
3. **Model building** — logistic regression with 10-fold cross-validation (`caret`)
4. **Diagnostics** — confusion matrix, ROC/AUC, McFadden's pseudo R², VIF, residual plots
5. **Benchmark model** — Random Forest (500 trees) for comparison

## Results at a glance
| Model | AUC | Accuracy | Sensitivity | Specificity |
|---|---|---|---|---|
| Logistic Regression | 0.836 | 0.771 | 0.567 | 0.880 |
| Random Forest | 0.799 | 0.760 | 0.597 | 0.848 |

## Repo contents
- `week3_analysis.R` — complete, reproducible R script
- `outputs_log.txt` — full console output from the script run
- `plots/` — all generated figures (distribution, boxplots, correlation matrix, ROC curves,
  residual diagnostics, variable importance)
- `Week3_Statistical_Analysis_Report.docx` — full written report
- Week4_Comprehensive_Report.docx — Week 4 report

## How to run
```r
install.packages(c("mlbench", "ggplot2", "corrplot", "caret", "pROC", "randomForest", "car"))
source("week3_analysis.R")
```

## Key finding
Plasma glucose, BMI, pregnancy count, and the diabetes pedigree function are the strongest,
statistically significant predictors of diabetes onset (all p < 0.01). The logistic regression
model achieves an AUC of 0.836, slightly outperforming a Random Forest benchmark, suggesting
the predictor–outcome relationship is largely linear on the log-odds scale for this dataset.
