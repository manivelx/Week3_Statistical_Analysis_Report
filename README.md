<h1 align="center">Statistical Analysis · Week 03</h1>

<p align="center">
  <img src="https://readme-typing-svg.demolab.com?font=JetBrains+Mono&weight=600&size=18&duration=2800&pause=900&color=E53935&center=true&vCenter=true&width=900&lines=R%20%20%C2%B7%20%20STATISTICS%20%20%C2%B7%20%20LOGISTIC-REGRESSION%20%20%C2%B7%20%20RANDOM-FOREST" alt="r, statistics, logistic-regression, random-forest" />
</p>

<p align="center">
  <img src="https://img.shields.io/badge/R-171717?style=for-the-badge&labelColor=E53935" alt="r" />
  <img src="https://img.shields.io/badge/STATISTICS-171717?style=for-the-badge&labelColor=E53935" alt="statistics" />
  <img src="https://img.shields.io/badge/LOGISTIC-REGRESSION-171717?style=for-the-badge&labelColor=E53935" alt="logistic-regression" />
  <img src="https://img.shields.io/badge/RANDOM-FOREST-171717?style=for-the-badge&labelColor=E53935" alt="random-forest" />
</p>

<p align="center">
  <a href="https://github.com/manivelx">GITHUB</a> · <a href="https://manivelx.github.io">PORTFOLIO</a>
</p>

---

*Author:** Manivel R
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
