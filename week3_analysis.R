########################################################################
# Week 3 Task: Statistical Analysis and Predictive Modeling using R
# Dataset : Pima Indians Diabetes Database (mlbench package)
# Author  : Manivel R
########################################################################

suppressMessages({
  library(mlbench)
  library(ggplot2)
  library(corrplot)
  library(caret)
  library(pROC)
  library(randomForest)
})

set.seed(42)
dir.create("plots", showWarnings = FALSE)
sink("outputs_log.txt", split = TRUE)   # mirror everything to a log file too

########################################################################
## STEP 1: DATASET IDENTIFICATION
########################################################################
cat("\n================ STEP 1: DATASET OVERVIEW ================\n")

data("PimaIndiansDiabetes2")
df <- PimaIndiansDiabetes2
cat("Dimensions of dataset (rows, columns):\n")
print(dim(df))
cat("\nStructure of dataset:\n")
str(df)
cat("\nFirst 6 rows:\n")
print(head(df))

cat("\nMissing values per column:\n")
print(colSums(is.na(df)))

########################################################################
## STEP 2: DATA CLEANING
########################################################################
cat("\n================ STEP 2: DATA CLEANING ================\n")

# Impute missing numeric values with the median of each column
for (col in names(df)) {
  if (is.numeric(df[[col]]) && any(is.na(df[[col]]))) {
    med <- median(df[[col]], na.rm = TRUE)
    df[[col]][is.na(df[[col]])] <- med
    cat(sprintf("Imputed %d missing value(s) in '%s' with median = %.2f\n",
                sum(is.na(PimaIndiansDiabetes2[[col]])), col, med))
  }
}

cat("\nMissing values after imputation:\n")
print(colSums(is.na(df)))

cat("\nSummary statistics after cleaning:\n")
print(summary(df))

########################################################################
## STEP 3: EXPLORATORY STATISTICAL ANALYSIS
########################################################################
cat("\n================ STEP 3: EXPLORATORY ANALYSIS ================\n")

cat("\nClass balance (diabetes outcome):\n")
print(table(df$diabetes))
print(prop.table(table(df$diabetes)))

# --- Distribution plot ---
png("plots/01_glucose_distribution.png", width = 900, height = 600, res = 120)
ggplot(df, aes(x = glucose, fill = diabetes)) +
  geom_histogram(alpha = 0.6, position = "identity", bins = 30) +
  labs(title = "Distribution of Plasma Glucose Concentration",
       x = "Glucose", y = "Count") +
  theme_minimal()
dev.off()

# --- Boxplots of key predictors by outcome ---
png("plots/02_boxplots_by_outcome.png", width = 1000, height = 700, res = 120)
par(mfrow = c(2, 3))
for (v in c("glucose", "mass", "age", "pressure", "insulin", "pregnant")) {
  boxplot(df[[v]] ~ df$diabetes, main = v, xlab = "Diabetes", ylab = v,
          col = c("#8ecae6", "#ffb703"))
}
dev.off()
par(mfrow = c(1, 1))

# --- Normality testing (Shapiro-Wilk) ---
cat("\nShapiro-Wilk normality tests (H0: variable is normally distributed):\n")
num_vars <- names(df)[sapply(df, is.numeric)]
shapiro_results <- data.frame(Variable = character(), W = numeric(), p_value = numeric())
for (v in num_vars) {
  s <- shapiro.test(sample(df[[v]], min(5000, length(df[[v]]))))
  shapiro_results <- rbind(shapiro_results,
                            data.frame(Variable = v, W = round(s$statistic, 4),
                                       p_value = signif(s$p.value, 4)))
}
print(shapiro_results, row.names = FALSE)

# --- Correlation matrix + plot ---
cat("\nPearson correlation matrix of numeric predictors:\n")
corr_mat <- cor(df[num_vars])
print(round(corr_mat, 2))

png("plots/03_correlation_matrix.png", width = 900, height = 900, res = 120)
corrplot(corr_mat, method = "color", type = "upper", addCoef.col = "black",
         tl.col = "black", tl.srt = 45, number.cex = 0.8,
         title = "Correlation Matrix of Predictors", mar = c(0,0,2,0))
dev.off()

# --- Hypothesis Testing: Welch two-sample t-tests ---
cat("\n---- Hypothesis Tests: comparing predictors between diabetic vs non-diabetic groups ----\n")
cat("H0: mean of predictor is equal in 'pos' and 'neg' groups\n")
cat("H1: means differ between groups\n\n")

ttest_results <- data.frame(Variable = character(), t_stat = numeric(),
                             p_value = numeric(), Significant_0.05 = character())
for (v in num_vars) {
  t <- t.test(df[[v]] ~ df$diabetes)
  ttest_results <- rbind(ttest_results,
                          data.frame(Variable = v,
                                     t_stat = round(t$statistic, 3),
                                     p_value = signif(t$p.value, 4),
                                     Significant_0.05 = ifelse(t$p.value < 0.05, "Yes", "No")))
}
print(ttest_results, row.names = FALSE)

# --- Chi-square style check: is pregnancy count associated with outcome (categorized) ---
cat("\n---- Chi-square test: Age Group vs Diabetes Outcome ----\n")
df$age_group <- cut(df$age, breaks = c(0, 30, 45, 60, 100),
                     labels = c("<30", "30-45", "45-60", "60+"))
chisq_tab <- table(df$age_group, df$diabetes)
print(chisq_tab)
chisq_res <- chisq.test(chisq_tab)
print(chisq_res)

########################################################################
## STEP 4: MODEL BUILDING (Logistic Regression, 10-fold CV)
########################################################################
cat("\n================ STEP 4: MODEL BUILDING ================\n")

df$diabetes <- factor(df$diabetes, levels = c("neg", "pos"))
model_df <- df[, c(num_vars, "diabetes")]

set.seed(42)
train_idx <- createDataPartition(model_df$diabetes, p = 0.75, list = FALSE)
train_data <- model_df[train_idx, ]
test_data  <- model_df[-train_idx, ]

cat(sprintf("Training set size: %d rows | Test set size: %d rows\n",
            nrow(train_data), nrow(test_data)))

ctrl <- trainControl(method = "cv", number = 10,
                      classProbs = TRUE, summaryFunction = twoClassSummary,
                      savePredictions = TRUE)

cat("\nTraining logistic regression with 10-fold cross-validation...\n")
log_model <- train(diabetes ~ ., data = train_data, method = "glm",
                    family = "binomial", trControl = ctrl, metric = "ROC")

cat("\nCross-validation results:\n")
print(log_model)

cat("\nFinal model coefficients (log-odds):\n")
print(summary(log_model$finalModel))

cat("\nOdds ratios and 95% confidence intervals:\n")
or_ci <- exp(cbind(OddsRatio = coef(log_model$finalModel),
                    suppressMessages(confint(log_model$finalModel))))
print(round(or_ci, 3))

# Multicollinearity check (VIF)
cat("\nVariance Inflation Factors (VIF) - checking multicollinearity:\n")
print(car::vif(log_model$finalModel))

########################################################################
## STEP 5: MODEL EVALUATION & DIAGNOSTICS
########################################################################
cat("\n================ STEP 5: MODEL EVALUATION ================\n")

pred_prob <- predict(log_model, newdata = test_data, type = "prob")[, "pos"]
pred_class <- factor(ifelse(pred_prob > 0.5, "pos", "neg"), levels = c("neg", "pos"))

cat("\nConfusion Matrix (test set, threshold = 0.5):\n")
cm <- confusionMatrix(pred_class, test_data$diabetes, positive = "pos")
print(cm)

roc_obj <- roc(response = test_data$diabetes, predictor = pred_prob, levels = c("neg", "pos"))
cat(sprintf("\nAUC (Area Under the ROC Curve): %.4f\n", auc(roc_obj)))

png("plots/04_roc_curve.png", width = 800, height = 800, res = 120)
plot(roc_obj, col = "#e63946", lwd = 2, main = "ROC Curve - Logistic Regression")
legend("bottomright", legend = sprintf("AUC = %.3f", auc(roc_obj)), bty = "n")
dev.off()

# McFadden's pseudo R^2
null_model <- glm(diabetes ~ 1, data = train_data, family = "binomial")
mcfadden_r2 <- 1 - logLik(log_model$finalModel) / logLik(null_model)
cat(sprintf("\nMcFadden's Pseudo R-squared: %.4f\n", as.numeric(mcfadden_r2)))

# Residual diagnostics
png("plots/05_residual_diagnostics.png", width = 1000, height = 700, res = 120)
par(mfrow = c(2, 2))
plot(log_model$finalModel)
dev.off()
par(mfrow = c(1, 1))

########################################################################
## STEP 6: COMPARISON MODEL - Random Forest (for benchmarking)
########################################################################
cat("\n================ STEP 6: RANDOM FOREST BENCHMARK ================\n")

set.seed(42)
rf_model <- randomForest(diabetes ~ ., data = train_data, ntree = 500, importance = TRUE)
print(rf_model)

rf_pred <- predict(rf_model, test_data)
cat("\nRandom Forest Confusion Matrix (test set):\n")
print(confusionMatrix(rf_pred, test_data$diabetes, positive = "pos"))

rf_prob <- predict(rf_model, test_data, type = "prob")[, "pos"]
rf_roc <- roc(test_data$diabetes, rf_prob, levels = c("neg", "pos"))
cat(sprintf("\nRandom Forest AUC: %.4f\n", auc(rf_roc)))

png("plots/06_variable_importance.png", width = 900, height = 700, res = 120)
varImpPlot(rf_model, main = "Random Forest Variable Importance")
dev.off()

png("plots/07_roc_comparison.png", width = 800, height = 800, res = 120)
plot(roc_obj, col = "#e63946", lwd = 2, main = "ROC Curve Comparison")
plot(rf_roc, col = "#457b9d", lwd = 2, add = TRUE)
legend("bottomright",
       legend = c(sprintf("Logistic Regression (AUC=%.3f)", auc(roc_obj)),
                  sprintf("Random Forest (AUC=%.3f)", auc(rf_roc))),
       col = c("#e63946", "#457b9d"), lwd = 2, bty = "n")
dev.off()

cat("\n================ ANALYSIS COMPLETE ================\n")
sink()
