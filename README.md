# SAS Healthcare Data Pipeline — PBC Analysis

**Team:** Team Techies
**Members:** Rucha Keni, Satvik Nayak, Likitha Sri Kode, Tye Jamian

---

A structured SAS pipeline for clinical data analysis using the **Primary Biliary Cirrhosis (PBC)** dataset from the Mayo Clinic (418 patients, 312 randomized to trial). The pipeline follows a modular use-case design, progressing from raw data ingestion through automated executive report generation.

---

## Dataset

**PBC (Primary Biliary Cirrhosis)** — `pbc.csv`

| Attribute | Detail |
|-----------|--------|
| Total rows | 418 patients |
| Trial patients | 312 (randomized to D-Penicillamine vs. Placebo) |
| Registry-only | 106 (non-trial, missing 8+ clinical columns) |
| Key outcome | Survival status (0=Censored, 1=Transplant, 2=Dead) |

---

## Use Cases

### Use Case 1 — Data Upload and Validation (`01_upload_validate.sas`)

Ingests the raw CSV and performs comprehensive data quality checks before any transformation.

**Steps:**
1. Import `pbc.csv` via `PROC IMPORT` with full row guessing (`guessingrows=418`)
2. `PROC CONTENTS` — verify variable names (dot-notation auto-converted to underscores)
3. `PROC FREQ` — frequency distributions for all categorical variables (`status`, `trt`, `sex`, `ascites`, `hepato`, `spiders`, `edema`, `stage`)
4. `PROC MEANS` — descriptive statistics (n, nmiss, min, mean, median, max, std) for all numeric lab values
5. Missing pattern analysis — cross-tab of `trt × ascites` to surface the 106 non-trial rows
6. Range validation — flag physiologically impossible values for `bili`, `albumin`, `protime`, `age`, `chol`
7. Duplicate ID check via `PROC SORT NODUPKEY`
8. `PROC UNIVARIATE` — histograms with normal/kernel overlay for key lab distributions

---

### Use Case 2 — Cleaning and Preprocessing (`02_clean_preprocess.sas`)

Transforms the raw data into two analysis-ready datasets with full imputation and derived features.

**Steps:**
1. Drop redundant `rownames` column (duplicate of `id`)
2. Flag 106 registry-only patients (`non_trial = 1`) for separation
3. Impute missing values using **trial-patient statistics only**:
   - Continuous variables (`chol`, `trig`, `copper`, `alk_phos`, `ast`, `platelet`, `protime`) → **median**
   - Ordinal variable (`stage`) → **mode**
   - Imputation flags created per variable to track which rows were filled
4. Apply variable labels across all 20 columns
5. Create derived variables:
   - `death` — binary death indicator (status = 2)
   - `agegroup` — decade buckets (1=<40 through 5=70+)
   - `bili_cat` — bilirubin severity (1=Normal → 4=Severe, clinical thresholds)
   - `low_albumin` — hypoalbuminemia flag (< 3.5 g/dL)
   - `female` — numeric sex indicator for regression
6. Save two output datasets:
   - `pbc.pbc_all` — all 418 rows (imputed, flagged)
   - `pbc.pbc_trial` — 312 trial patients only

**Post-clean validation:** zero-missing confirmation, treatment arm balance, imputation volume summary.

---

### Use Case 3 — ANOVA Comparison (`03_anova.sas`)

Tests biomarker differences across treatment groups and disease stages using parametric and non-parametric methods.

**Input:** `pbc.pbc_trial` (312 patients)

**Sections:**

| Section | Analysis |
|---------|----------|
| 1 | Baseline balance — means/SD for all biomarkers by treatment arm |
| 2 | Normality testing — Shapiro-Wilk per arm per biomarker |
| 3 | One-way ANOVA by treatment group — Levene variance test + Tukey HSD post-hoc (macro loop over 9 biomarkers) |
| 4 | Non-parametric Wilcoxon rank-sum — for skewed biomarkers (`bili`, `chol`, `copper`, `alk_phos`, `ast`, `trig`) |
| 5 | One-way ANOVA by histologic stage (4 levels) — Tukey HSD with confidence limit differences |
| 6 | Two-way ANOVA — Treatment × Stage interaction for bilirubin and albumin (interaction plots) |
| 7 | Summary SQL table — biomarker means side-by-side by treatment group |

---

### Use Case 4 — Survival Analysis (`04_survival.sas`)

Estimates survival functions and identifies independent mortality predictors using time-to-event methods.

**Input:** `pbc.pbc_trial` (312 patients)

**Sections:**

| Section | Analysis |
|---------|----------|
| 1A | Kaplan-Meier curves by treatment group (D-Penicillamine vs. Placebo) — log-rank test |
| 1B | Kaplan-Meier curves by histologic stage (4 levels) — log-rank test |
| 1C | Kaplan-Meier curves by bilirubin severity category (`bili_cat`) — log-rank test |
| 2A | Multivariate Cox proportional hazards model — 9 covariates, Efron ties, Wald 95% CIs |
| 2B | Proportional hazards assumption assessment — cumulative martingale residuals (`ASSESS PH`) |
| 3A | Subgroup Cox models by histologic stage (macro loop over Stages 1–4) |
| 3B | Subgroup Cox models by sex (females only / males only) |
| 4 | Forest plot — treatment hazard ratios by subgroup (by stage and sex) via `PROC SGPLOT` |

---

### Use Case 5 — Safety and Adverse Event Analysis (`05_safety.sas`)

Compares clinical safety indicators, lab abnormality rates, and death rates between treatment groups.

**Input:** `pbc.pbc_trial` (312 patients)

**Sections:**

| Section | Analysis |
|---------|----------|
| 0 | Data prep — derive binary flags: `high_bili`, `high_copper`, `high_protime`, `low_platelet`, `edema_any` |
| 1 | Adverse clinical indicator rates by treatment — chi-square with relative risk and risk difference (ascites, hepatomegaly, spider angiomata, edema) |
| 2 | Death rate by treatment group (2-way) and by treatment × stage (3-way table) |
| 3 | Abnormal lab value rates by treatment — macro loop over 5 lab flags (`%lab_freq`) |
| 4 | Consolidated safety summary table — `PROC REPORT` with count, row %, and chi-square p-value for all 10 indicators |
| 5 | Visualizations — grouped bar chart, stacked death-rate bar chart by stage, horizontal event-rate heat map |
| 6 | Fisher exact tests — for rare events where expected cell count < 5 (ascites, low platelet) |

---

### Use Case 6 — Automated ODS Report Generation (`06_ods_report.sas`)

Master program that calls reusable macros and produces a single clean PDF executive summary report.

**Output:** `PBC_Clinical_Trial_Report.pdf`

**Structure:**

| Part | Macro / Content |
|------|----------------|
| A | Global setup — library, ODS graphics, format definitions (`trt_fmt`, `stage_fmt`, `sex_fmt`, `yn_fmt`, `edema_fmt`) |
| B | `%demographics` — Table 1.1 continuous baseline by treatment (PROC TABULATE); Table 1.2 categorical baseline (PROC FREQ) |
| C | `%run_anova` — Table 2.1 lab ANOVA by treatment; Table 2.2 lab ANOVA by stage; Table 2.3 Tukey letter groupings for significant variables |
| D | `%run_survival` — Figure 3.1 KM by treatment; Figure 3.2 KM by stage; Table 3.1 Cox hazard ratio table |
| E | `%run_safety` — Table 4.1 consolidated safety summary; Figure 4.1 adverse event grouped bar chart |
| F | `%generate_report` — master caller; opens ODS PDF with cover page, calls all section macros, closes PDF |
| G | Execution call — `%generate_report(data=pbc.pbc_trial, outfile=...)` |

---

### Use Case 7 — Project Documentation Report (`07_project_report.sas`)

Comprehensive project documentation covering all six analytical use cases — objectives, methods, findings, and difficulties encountered.

**Output:** `PBC_Project_Documentation_Report.pdf`

**Sections:**

| Section | Content |
|---------|---------|
| Cover page | Title, team names, date, dataset summary |
| Executive Summary | Key findings at a glance — treatment effect, survival predictors, disease progression, safety profile |
| Use Case 1 | Data preparation — objectives, approach, findings, difficulties |
| Use Case 2 | Descriptive statistics — objectives, approach, findings, difficulties |
| Use Case 3 | ANOVA inferential statistics — objectives, approach, findings, difficulties |
| Use Case 4 | Survival analysis — objectives, approach (KM + Cox), findings, difficulties |
| Use Case 5 | Safety and adverse events — objectives, approach, findings, difficulties |
| Use Case 6 | Automated ODS report generation — objectives, approach, output summary, difficulties |
| Conclusion | Clinical conclusions, technical conclusions, limitations |
| Appendix | Program file inventory table |

---

## Repository Structure

```
SAS_Health_Report/
├── pbc.csv                        # Raw dataset (418 patients)
├── 01_upload_validate.sas         # Use Case 1: Ingestion & QC
├── 02_clean_preprocess.sas        # Use Case 2: Cleaning & Feature Engineering
├── 03_anova.sas                   # Use Case 3: ANOVA Statistical Testing
├── 04_survival.sas                # Use Case 4: Survival Analysis (KM + Cox)
├── 05_safety.sas                  # Use Case 5: Safety & Adverse Event Analysis
├── 06_ods_report.sas              # Use Case 6: Automated ODS PDF Report
├── 07_project_report.sas          # Use Case 7: Project Documentation Report
├── build_docs.py                  # Generates documentation.docx via python-docx
├── build_progress_report.py       # Generates Progress_Report.docx via python-docx
├── documentation.docx             # Pipeline documentation (Word)
├── Progress_Report.docx           # Progress report (Word)
├── UseCase_Report.html            # Use case report (HTML)
└── SAS Healthcare Data Pipeline.pdf  # PDF overview of the pipeline
```

---

## SAS Environment

- **Platform:** SAS OnDemand for Academics (SAS 9.4)
- **Library path:** `/home/u64462473/SPL_Project`
- **ODS Graphics:** enabled for diagnostic and interaction plots
- **Output datasets:** `pbc.pbc_all` (418 rows), `pbc.pbc_trial` (312 trial patients)

---

## Key Findings Summary

| Finding | Result |
|---------|--------|
| Treatment effect on survival | No significant difference (log-rank p > 0.05) |
| Strongest mortality predictors | Serum bilirubin, albumin, prothrombin time, histologic stage |
| Lab differences by treatment | No significant differences across all 7 biomarkers (ANOVA p > 0.05 for all) |
| Lab differences by stage | All 7 biomarkers highly significant across stages (p < 0.001) |
| Adverse event rates by treatment | No significant differences for any indicator (p > 0.05) |
| Bilirubin severity | Severe bilirubin (≥ 6.0 mg/dL) associated with substantially higher mortality |
