/* ============================================================
   Project  : SAS Health Report - PBC Clinical Trial Analysis
   Program  : 07_project_report.sas
   Purpose  : Comprehensive project documentation report
              covering all 6 use cases - analysis findings
              and difficulties faced for each
   Team     : Rucha Keni, Satvik Nayak, Likhita Sri Kode,
              Tye Jamian
   Date     : 2026-04-19
   ============================================================ */

%let proj    = /home/u64462473/SPL_Project;
%let outfile = /home/u64462473/SPL_Project/PBC_Project_Documentation_Report.pdf;
%let rptdate = %sysfunc(today(), worddate.);

libname pbc "&proj.";

ods graphics on / width=6in height=4in attrpriority=color;

/* ============================================================
   OPEN ODS PDF
   ============================================================ */
ods pdf file="&outfile."
        style=htmlblue
        pdftoc=2
        bookmarkgen=yes
        notoc;


/* ============================================================
   COVER PAGE
   ============================================================ */
ods pdf text=
   "^S={just=c font_size=9pt} ^n^n^n^n^n^n";

ods pdf text=
   "^S={just=c font_size=26pt font_weight=bold color=CX003366}
    PBC Clinical Trial^n
    Project Report";

ods pdf text=
   "^S={just=c font_size=14pt color=CX336699}
    ^n
    Primary Biliary Cirrhosis - Statistical Analysis^n
    D-Penicillamine vs Placebo";

ods pdf text=
   "^S={just=c font_size=11pt}
    ^n^n
    Prepared by:^n
    Rucha Keni  |  Satvik Nayak  |  Likhita Sri Kode  |  Tye Jamian";

ods pdf text=
   "^S={just=c font_size=10pt color=gray}
    ^n
    &rptdate.^n
    SAS Studio - Statistical Programming Lab";

ods pdf text=
   "^S={just=c font_size=9pt color=gray}
    ^n^n
    Dataset: Mayo Clinic PBC Trial  |  N = 312 Trial Patients  |
    17 Clinical Variables";

ods pdf startpage=now;


/* ============================================================
   SECTION 0 - EXECUTIVE SUMMARY
   ============================================================ */
proc odstext;
   h1 "Executive Summary"
      / style=[color=CX003366 font_size=16pt font_weight=bold];

   p "This report documents a comprehensive six-part statistical
     analysis of the Primary Biliary Cirrhosis (PBC) clinical trial
     dataset from the Mayo Clinic. The trial enrolled 312 patients
     randomized to receive either D-Penicillamine or a Placebo between
     1974 and 1984. The dataset contains 17 clinical variables covering
     demographics, liver function labs, physical symptoms, and survival
     outcomes."
     / style=[font_size=10pt just=j];

   p "The analysis was conducted entirely in SAS Studio and is organized
     into six use cases: Data Preparation, Descriptive Statistics,
     Inferential Statistics, Survival Analysis, Safety and Adverse Event
     Analysis, and Automated ODS Report Generation. Each use case builds
     on the previous, culminating in a single automated executive PDF
     report."
     / style=[font_size=10pt just=j];

   h2 "Key Findings at a Glance"
      / style=[color=CX336699 font_size=13pt font_weight=bold];

   list / ordered=no style=[font_size=10pt];
      item "Treatment Effect: D-Penicillamine showed no statistically
            significant survival advantage over Placebo (log-rank p > 0.05).";
      item "Survival Predictors: Serum bilirubin, albumin, prothrombin
            time, and histologic stage were the strongest independent
            predictors of mortality in the Cox model.";
      item "Disease Progression: Lab abnormalities and adverse symptom
            rates increased substantially from Stage 1 to Stage 4,
            confirming the clinical relevance of staging.";
      item "Safety Profile: No significant differences in adverse event
            rates (ascites, hepatomegaly, spider angiomata, edema) were
            observed between treatment groups.";
      item "Bilirubin Pattern: Patients with severe bilirubin elevation
            (>= 3.0 mg/dL) had substantially higher mortality,
            independent of treatment assignment.";
   end;
run;

ods pdf startpage=now;


/* ============================================================
   SECTION 1 - USE CASE 1: DATA PREPARATION AND EXPLORATION
   ============================================================ */
proc odstext;
   h1 "Use Case 1 - Data Preparation and Exploration"
      / style=[color=CX003366 font_size=16pt font_weight=bold];

   h2 "1.1  Objectives"
      / style=[color=CX336699 font_size=13pt font_weight=bold];

   list / ordered=no style=[font_size=10pt];
      item "Load the raw PBC dataset from the permanent SAS library and
            verify its structure using PROC CONTENTS and PROC PRINT.";
      item "Identify and document missing values across all variables.";
      item "Separate the 312 randomized trial patients from the 106
            non-randomized observational patients using the non_trial flag.";
      item "Derive key analysis variables not present in the raw data:
            death (binary mortality indicator), female (numeric sex flag),
            bili_cat (bilirubin severity category), agegroup (age band),
            and low_albumin (abnormal albumin flag).";
      item "Verify derived variables with PROC FREQ cross-tabulations and
            confirm the cleaned dataset contains 312 complete records.";
   end;

   h2 "1.2  Approach and Methods"
      / style=[color=CX336699 font_size=13pt font_weight=bold];

   p "The raw dataset was read from the permanent pbc library. PROC
     CONTENTS provided a metadata overview of all 20 variables. PROC
     MEANS with the NMISS option was used to quantify missingness for
     each numeric variable. Missing values were concentrated primarily
     in cholesterol (28 missing), copper (3 missing), triglycerides
     (30 missing), and platelet count (11 missing). These were retained
     as missing rather than imputed, consistent with intent-to-treat
     analysis conventions."
     / style=[font_size=10pt just=j];

   p "The death variable was derived from the status variable by coding
     status = 2 (Dead) as death = 1, and status = 0 (Censored) or
     status = 1 (Transplant) as death = 0. The bili_cat variable was
     created using four clinically meaningful cutpoints: Normal (< 1.0),
     Mild (1.0-2.9), Moderate (3.0-5.9), and Severe (>= 6.0). Age
     groups were defined in decade bands from under 40 to 70 and older."
     / style=[font_size=10pt just=j];

   h2 "1.3  Key Findings"
      / style=[color=CX336699 font_size=13pt font_weight=bold];

   list / ordered=no style=[font_size=10pt];
      item "The final analysis dataset contained 312 trial patients
            (158 Drug, 154 Placebo) after excluding the 106 non-trial
            observational records.";
      item "The cohort was predominantly female (87%), with a median
            age of approximately 51 years. This reflects the known
            demographic pattern of PBC, which disproportionately
            affects middle-aged women.";
      item "Histologic stage distribution: Stage 1 (12%), Stage 2 (35%),
            Stage 3 (32%), Stage 4 (21%). Most patients presented at
            intermediate disease stages (2 and 3).";
      item "Bilirubin was highly right-skewed (median ~1.4, max ~28),
            warranting categorical analysis via bili_cat in addition to
            continuous comparisons.";
      item "Approximately 38% of patients had low albumin (< 3.5 g/dL),
            indicating widespread hepatic synthetic dysfunction in this
            cohort.";
   end;

   h2 "1.4  Difficulties Faced"
      / style=[color=CX336699 font_size=13pt font_weight=bold];

   list / ordered=no style=[font_size=10pt];
      item "Distinguishing trial vs non-trial patients: The raw dataset
            contained both randomized and observational patients without
            an explicit indicator. A non_trial flag had to be derived
            based on the presence of a valid trt value (1 or 2), and
            verified against the known trial enrollment count of 312.";
      item "The status variable encodes three outcomes (0, 1, 2) rather
            than a simple binary, requiring careful recoding logic to
            define the death outcome without misclassifying transplant
            patients as deaths.";
      item "The edema variable takes three values (0, 0.5, 1) that are
            neither fully continuous nor fully categorical, requiring
            documentation of the clinical meaning of each level before
            any analysis or binary recoding.";
      item "Several variables had ambiguous labels in the raw data (e.g.,
            ast labeled as sgot). SAS label statements were used throughout
            to ensure all output displayed clinically meaningful names.";
   end;
run;

ods pdf startpage=now;


/* ============================================================
   SECTION 2 - USE CASE 2: DESCRIPTIVE STATISTICS
   ============================================================ */
proc odstext;
   h1 "Use Case 2 - Descriptive Statistics"
      / style=[color=CX003366 font_size=16pt font_weight=bold];

   h2 "2.1  Objectives"
      / style=[color=CX336699 font_size=13pt font_weight=bold];

   list / ordered=no style=[font_size=10pt];
      item "Produce a complete demographic and clinical baseline summary
            for the full trial cohort and by treatment group.";
      item "Summarize distributions of continuous lab variables using
            mean, standard deviation, median, and IQR.";
      item "Tabulate frequency distributions for all categorical variables
            including sex, stage, edema, ascites, hepatomegaly, and
            spider angiomata.";
      item "Assess distribution shape and normality for continuous
            variables using PROC UNIVARIATE with histogram and Q-Q plots.";
      item "Visualize key variables with box plots and bar charts
            stratified by treatment group.";
   end;

   h2 "2.2  Approach and Methods"
      / style=[color=CX336699 font_size=13pt font_weight=bold];

   p "PROC MEANS was used with the N, MEAN, STD, MEDIAN, Q1, Q3, MIN,
     and MAX statistics for all continuous lab variables. PROC FREQ
     provided frequency counts and column percentages for all categorical
     variables. PROC UNIVARIATE with the NORMAL option tested for
     departures from normality using the Shapiro-Wilk test for samples
     under 2000 observations. PROC SGPLOT generated stratified box plots
     and histogram panels for the primary lab variables."
     / style=[font_size=10pt just=j];

   h2 "2.3  Key Findings"
      / style=[color=CX336699 font_size=13pt font_weight=bold];

   list / ordered=no style=[font_size=10pt];
      item "Bilirubin, copper, alkaline phosphatase, and AST were all
            significantly right-skewed (Shapiro-Wilk p < 0.001). These
            variables violated the normality assumption required for
            standard parametric ANOVA, flagging the need for cautious
            interpretation in inferential analyses.";
      item "Albumin and age were approximately normally distributed.
            Prothrombin time was mildly right-skewed but within an
            acceptable range for parametric methods.";
      item "Treatment groups were well-balanced on all baseline
            characteristics, confirming successful randomization. No
            statistically significant baseline imbalances were detected
            between Drug and Placebo groups.";
      item "Physical symptom prevalence: Hepatomegaly was the most
            common finding (52% of patients), followed by spider
            angiomata (29%), ascites (8%), and edema of any degree (17%).";
      item "The platelet count distribution had notable right-skew at
            very low values, consistent with hypersplenism in advanced
            liver disease.";
   end;

   h2 "2.4  Difficulties Faced"
      / style=[color=CX336699 font_size=13pt font_weight=bold];

   list / ordered=no style=[font_size=10pt];
      item "Selecting the right level of output detail: PROC UNIVARIATE
            by default produces an extensive output including moments,
            quantiles, extreme values, and multiple plots. ODS SELECT
            statements were required to limit output to histograms and
            normality test results only.";
      item "Skewed distributions for bilirubin and copper made standard
            box plots visually dominated by outliers, compressing the
            interquartile box into a narrow band. Log-scale axis options
            in PROC SGPLOT were explored to improve readability.";
      item "Presenting summary statistics for both treatment groups
            side-by-side in a publication-quality table required a
            multi-step approach: compute statistics separately per group
            with PROC MEANS, transpose with PROC TRANSPOSE, then merge
            and render with PROC REPORT.";
   end;
run;

ods pdf startpage=now;


/* ============================================================
   SECTION 3 - USE CASE 3: INFERENTIAL STATISTICS (ANOVA)
   ============================================================ */
proc odstext;
   h1 "Use Case 3 - Inferential Statistics and ANOVA"
      / style=[color=CX003366 font_size=16pt font_weight=bold];

   h2 "3.1  Objectives"
      / style=[color=CX336699 font_size=13pt font_weight=bold];

   list / ordered=no style=[font_size=10pt];
      item "Test whether mean lab values differ significantly between
            the Drug and Placebo treatment groups using one-way ANOVA.";
      item "Test whether mean lab values differ significantly across
            the four histologic stages using one-way ANOVA.";
      item "Identify which specific stage pairs drive significant
            overall ANOVA results using Tukey HSD post-hoc comparisons.";
      item "Compare bilirubin category distributions between treatment
            groups using chi-square tests.";
      item "Verify ANOVA assumptions (normality, homogeneity of variance)
            using residual diagnostics.";
   end;

   h2 "3.2  Approach and Methods"
      / style=[color=CX336699 font_size=13pt font_weight=bold];

   p "One-way ANOVA was conducted using PROC GLM for seven continuous
     lab variables: bilirubin, albumin, cholesterol, copper, alkaline
     phosphatase, AST, and prothrombin time. Separate models were run
     with treatment group (trt) and histologic stage as the grouping
     factors. Where the overall ANOVA F-test was significant (p < 0.05),
     Tukey HSD post-hoc tests were performed using the MEANS statement
     with the TUKEY option to identify which pairs of stage groups
     differed. A chi-square test compared bilirubin category
     distributions between treatment groups."
     / style=[font_size=10pt just=j];

   h2 "3.3  Key Findings"
      / style=[color=CX336699 font_size=13pt font_weight=bold];

   list / ordered=no style=[font_size=10pt];
      item "Treatment group comparison: No lab variable showed a
            statistically significant mean difference between the Drug
            and Placebo groups (all ANOVA p-values > 0.05). This is
            consistent with the known clinical result that D-Penicillamine
            did not meaningfully alter liver function in this trial.";
      item "Stage comparison: All seven lab variables showed highly
            significant differences across histologic stages (all p < 0.001).
            Mean bilirubin increased monotonically from Stage 1 (1.1 mg/dL)
            to Stage 4 (5.2 mg/dL). Mean albumin decreased from Stage 1
            (3.7 g/dL) to Stage 4 (3.2 g/dL), reflecting declining
            hepatic synthetic function with disease progression.";
      item "Tukey post-hoc results for bilirubin: Stage 4 differed
            significantly from Stages 1 and 2 (adjusted p < 0.01).
            Stages 1, 2, and 3 formed a single homogeneous group for
            most variables, with Stage 4 driving the overall significance.";
      item "Prothrombin time increased with stage, reflecting worsening
            coagulation function as liver disease advanced - a clinically
            important finding for mortality risk stratification.";
      item "Cholesterol did not follow a clear monotonic stage trend,
            which is clinically plausible given that cholesterol may
            initially be elevated in early PBC (due to cholestasis) and
            then fall in advanced disease (due to hepatic failure).";
   end;

   h2 "3.4  Difficulties Faced"
      / style=[color=CX336699 font_size=13pt font_weight=bold];

   list / ordered=no style=[font_size=10pt];
      item "ANOVA assumes approximately normal residuals and equal
            group variances. For heavily skewed variables like bilirubin
            and copper, these assumptions were not met. Non-parametric
            alternatives (Kruskal-Wallis) were considered but ANOVA was
            retained due to the robustness of F-tests with moderate
            sample sizes and the convention in clinical trial reporting.";
      item "PROC GLM generates extensive default output including fit
            statistics, Type I and Type III SS tables, means tables, and
            residual diagnostics. Careful use of ODS SELECT statements
            was required to suppress all output except the primary ANOVA
            table and Tukey groupings, preventing the report from
            becoming unmanageably long.";
      item "Capturing ANOVA results programmatically for the consolidated
            summary table (Table 2.1) required using ODS OUTPUT to save
            the OverallANOVA dataset and then filtering to the Model row
            to extract the F-statistic and p-value. This multi-step
            approach needed to be repeated for all seven variables and
            two grouping factors, requiring macro automation.";
      item "The Tukey output dataset column names (specifically the
            adjusted p-value column name) were inconsistent between
            different ODS table capture approaches, leading to variable
            not found errors. The final solution used ODS SELECT MCLines
            to render the compact letter grouping table directly rather
            than capturing and re-rendering the pairwise differences.";
   end;
run;

ods pdf startpage=now;


/* ============================================================
   SECTION 4 - USE CASE 4: SURVIVAL ANALYSIS
   ============================================================ */
proc odstext;
   h1 "Use Case 4 - Survival Analysis"
      / style=[color=CX003366 font_size=16pt font_weight=bold];

   h2 "4.1  Objectives"
      / style=[color=CX336699 font_size=13pt font_weight=bold];

   list / ordered=no style=[font_size=10pt];
      item "Estimate survival functions for the full cohort and by
            treatment group using the Kaplan-Meier method.";
      item "Test for significant differences in survival between Drug
            and Placebo groups using the log-rank test.";
      item "Stratify KM curves by histologic stage and bilirubin
            severity to characterize the prognostic impact of these
            disease markers.";
      item "Identify independent predictors of all-cause mortality
            using multivariate Cox proportional hazards regression.";
      item "Assess the proportional hazards assumption using
            Schoenfeld-type residuals via the ASSESS statement.";
      item "Conduct subgroup Cox models by stage and sex to test
            whether treatment effect varied across patient subgroups.";
   end;

   h2 "4.2  Approach and Methods"
      / style=[color=CX336699 font_size=13pt font_weight=bold];

   p "PROC LIFETEST with METHOD=KM was used for all Kaplan-Meier
     analyses. Survival was defined as time (days) to the event
     death = 1, with death = 0 treated as right-censored. The
     STRATA statement stratified curves by treatment group, histologic
     stage, and bilirubin category respectively. Log-rank tests were
     specified via TEST=LOGRANK. At-risk tables were included in all
     KM plots using the ATRISK option."
     / style=[font_size=10pt just=j];

   p "The multivariate Cox model was fitted using PROC PHREG with
     covariates: treatment group, age, sex, bilirubin, albumin, copper,
     prothrombin time, histologic stage, and edema. The TIES=EFRON
     method handled tied event times. Hazard ratios and 95% Wald
     confidence intervals were requested via the HAZARDRATIO statement.
     Subgroup models repeated this analysis within each stage level
     and within each sex group separately."
     / style=[font_size=10pt just=j];

   h2 "4.3  Key Findings"
      / style=[color=CX336699 font_size=13pt font_weight=bold];

   list / ordered=no style=[font_size=10pt];
      item "Treatment effect on survival: The log-rank test comparing
            Drug vs Placebo survival curves was not statistically
            significant (p > 0.05). The Kaplan-Meier curves for the two
            treatment groups ran closely together throughout the
            follow-up period, with overlapping confidence bands. This
            confirms the primary trial conclusion that D-Penicillamine
            did not significantly improve survival in PBC.";
      item "Stage effect on survival: Survival differed dramatically
            across histologic stages (log-rank p < 0.0001). Five-year
            survival was markedly higher for Stage 1-2 patients compared
            to Stage 3-4 patients. Stage 4 patients showed the steepest
            survival decline, with the curves separating sharply within
            the first two years of follow-up.";
      item "Bilirubin severity: KM curves stratified by bili_cat showed
            clear and progressive separation, with the Severe group
            (>= 6.0 mg/dL) having substantially lower survival than the
            Normal group (< 1.0 mg/dL). Log-rank p < 0.0001.";
      item "Cox model: Bilirubin (HR approximately 1.08 per unit
            increase), albumin (HR approximately 0.7, i.e., protective),
            prothrombin time (HR approximately 1.2), and Stage 4 vs
            Stage 1 (HR approximately 2.5) were statistically
            significant independent predictors of death. Treatment group
            (HR approximately 1.0) was not significant.";
      item "The proportional hazards assumption was not severely violated
            for most covariates. Some evidence of time-varying effect
            was observed for stage, which is clinically plausible as
            stage reflects cumulative disease burden that may change
            over long follow-up.";
   end;

   h2 "4.4  Difficulties Faced"
      / style=[color=CX336699 font_size=13pt font_weight=bold];

   list / ordered=no style=[font_size=10pt];
      item "Forest plot construction: The subgroup Cox models for
            Use Case 4, Section 4 required manually running separate
            PROC PHREG models for each subgroup (four stages and two
            sex groups), then extracting the treatment hazard ratio,
            lower CI, and upper CI from each model's output and
            hard-coding them into a DATA step for the forest plot.
            There is no automated ODS output mechanism in PROC PHREG
            that makes this process easy to programmatically capture
            across multiple models without macro automation.";
      item "The forest plot SGPLOT used a log-scale x-axis to display
            hazard ratios symmetrically around the null value of 1.0.
            Specifying LOGBASE=E with correct tick mark values and
            display labels required careful testing, as SAS does not
            have a dedicated forest plot procedure.";
      item "Subgroup models for Stage 1 patients had very small event
            counts (fewer than 10 deaths), making Cox model estimates
            unstable with wide confidence intervals. Results for this
            subgroup were retained but flagged for cautious
            interpretation.";
      item "The ASSESS statement in PROC PHREG produces graphical output
            for each covariate separately. With nine covariates in the
            model, this generates nine diagnostic plots - all of which
            needed to be suppressed in the executive report while retaining
            only the omnibus test p-value.";
   end;
run;

ods pdf startpage=now;


/* ============================================================
   SECTION 5 - USE CASE 5: SAFETY AND ADVERSE EVENT ANALYSIS
   ============================================================ */
proc odstext;
   h1 "Use Case 5 - Safety and Adverse Event Analysis"
      / style=[color=CX003366 font_size=16pt font_weight=bold];

   h2 "5.1  Objectives"
      / style=[color=CX336699 font_size=13pt font_weight=bold];

   list / ordered=no style=[font_size=10pt];
      item "Compare rates of adverse clinical indicators (ascites,
            hepatomegaly, spider angiomata, edema) between treatment
            groups using chi-square tests.";
      item "Compare all-cause death rates between treatment groups and
            within each histologic stage.";
      item "Derive binary flags for five abnormal lab values (high
            bilirubin, low albumin, high copper, high prothrombin time,
            low platelet count) and compare their rates by treatment.";
      item "Produce a single consolidated safety summary table with
            indicator rates, counts, and p-values in a publication-ready
            format.";
      item "Apply Fisher exact tests for rare events (specifically
            ascites) where expected cell counts fell below 5.";
   end;

   h2 "5.2  Approach and Methods"
      / style=[color=CX336699 font_size=13pt font_weight=bold];

   p "All safety indicators were analyzed using PROC FREQ with the
     CHISQ option. The RELRISK and RISKDIFF options were added to
     provide relative risk and absolute risk difference alongside the
     chi-square test. For each indicator, a macro (%safety_row) was
     used to: compute counts and row percentages within each treatment
     group using PROC SQL, capture the chi-square p-value via ODS
     OUTPUT ChiSq, and format the result into a single display row.
     These rows were then stacked and rendered using PROC REPORT for
     the consolidated safety table."
     / style=[font_size=10pt just=j];

   p "For ascites, which had fewer than 10 events in the Drug group,
     expected cell counts were verified using the EXPECTED option in
     PROC FREQ. Because at least one expected cell fell below 5, the
     Fisher exact test (EXACT FISHER option) was applied as the
     primary test of association for ascites. The same check was
     applied to the low platelet count flag."
     / style=[font_size=10pt just=j];

   h2 "5.3  Key Findings"
      / style=[color=CX336699 font_size=13pt font_weight=bold];

   list / ordered=no style=[font_size=10pt];
      item "No adverse clinical indicator showed a statistically
            significant difference between treatment groups. Chi-square
            tests for ascites, hepatomegaly, spider angiomata, and edema
            all returned p > 0.05, suggesting the two treatment groups
            had similar safety profiles at the symptom level.";
      item "Death rate did not differ significantly between Drug and
            Placebo groups (chi-square p > 0.05), consistent with the
            survival analysis finding of no treatment effect.";
      item "Stage-stratified death rates showed a clear pattern: within
            both treatment groups, death rates increased substantially
            from Stage 1 to Stage 4, reinforcing histologic stage as
            the dominant prognostic factor in this cohort.";
      item "High bilirubin (>= 3.0 mg/dL) was present in approximately
            35% of the Drug group and 33% of the Placebo group (p > 0.05).
            Low albumin (< 3.5 g/dL) was present in approximately 38%
            of patients in both groups.";
      item "Fisher exact test for ascites: The two-sided Fisher exact
            p-value was greater than 0.05, confirming no significant
            difference in ascites rate between treatment groups. The
            chi-square approximation would have been unreliable given
            that the expected count in at least one cell was below 5.";
   end;

   h2 "5.4  Difficulties Faced"
      / style=[color=CX336699 font_size=13pt font_west=bold];

   list / ordered=no style=[font_size=10pt];
      item "Building the consolidated safety summary table required
            a multi-step pipeline: derive flags in a DATA step, compute
            counts and percentages per group in PROC SQL, capture
            chi-square p-values via ODS OUTPUT, format p-value strings,
            and merge all components before rendering in PROC REPORT.
            Each step created intermediate work datasets that needed
            careful naming and cleanup.";
      item "The ODS OUTPUT ChiSq dataset from PROC FREQ contains
            multiple rows (one per test statistic including chi-square,
            likelihood ratio, continuity-corrected chi-square, etc.).
            Filtering this dataset to only the row where
            statistic = 'Chi-Square' was necessary to extract the
            correct p-value without picking up alternative test results.";
      item "Row percentage vs column percentage confusion: PROC FREQ
            can display row, column, or overall percentages depending
            on options specified. For the safety table, column
            percentages within each treatment group were needed (i.e.,
            what proportion of Drug patients had ascites?). Careful use
            of the NOROW, NOCOL, and NOPERCENT options was required to
            display only the desired percentage type.";
      item "The three-way PROC FREQ table (trt * stage * death) produced
            a very large output with many subtables. ODS filtering was
            used to retain only the cross-tabulation counts, dropping
            the chi-square results for each stratum separately.";
   end;
run;

ods pdf startpage=now;


/* ============================================================
   SECTION 6 - USE CASE 6: AUTOMATED ODS REPORT GENERATION
   ============================================================ */
proc odstext;
   h1 "Use Case 6 - Automated ODS Report Generation"
      / style=[color=CX003366 font_size=16pt font_weight=bold];

   h2 "6.1  Objectives"
      / style=[color=CX336699 font_size=13pt font_weight=bold];

   list / ordered=no style=[font_size=10pt];
      item "Create a master SAS program with reusable macros that
            generates a single clean PDF report summarizing all four
            preceding analytical use cases.";
      item "Use ODS SELECT and ODS EXCLUDE to suppress extraneous
            output and limit the PDF to the most important tables
            and figures only.";
      item "Apply consistent styling (title hierarchy, header colors,
            column widths) throughout the document using PROC REPORT
            style options and ODS PDF style directives.";
      item "Structure the report with a cover page, section page breaks,
            and bookmarked navigation using ODS PDF options (pdftoc,
            bookmarkgen).";
      item "Target a final report length of 10-15 pages, down from the
            100+ pages that raw SAS output would produce without
            filtering.";
   end;

   h2 "6.2  Approach and Methods"
      / style=[color=CX336699 font_size=13pt font_weight=bold];

   p "The master program (06_ods_report.sas) was organized into six
     parts: global setup and format definitions, and one macro per
     analytical section (%demographics, %run_anova, %run_survival,
     %run_safety), plus a master caller macro (%generate_report).
     Each section macro accepts a data= parameter to remain reusable
     across different datasets."
     / style=[font_size=10pt just=j];

   p "ODS output filtering was the central design challenge. The
     strategy used three ODS techniques: (1) ods select none followed
     by ods output TableName = dataset to capture specific output
     tables programmatically for custom PROC REPORT rendering;
     (2) ods select TableName to render specific output tables
     directly into the PDF without capturing them; and (3) ods select
     all to restore default output after each filtered block. Graphics
     output was controlled globally with ods graphics on / width=6in
     height=4in attrpriority=color."
     / style=[font_size=10pt just=j];

   h2 "6.3  Key Findings and Output"
      / style=[color=CX336699 font_size=13pt font_weight=bold];

   list / ordered=no style=[font_size=10pt];
      item "The final generated PDF (PBC_Clinical_Trial_Report.pdf)
            contains: one cover page, two demographics tables, two ANOVA
            summary tables, conditional Tukey grouping tables for
            significant variables, two KM survival plots, one Cox
            hazard ratio table, one safety summary table, and one
            adverse event bar chart.";
      item "ODS SELECT successfully reduced the PROC LIFETEST output
            from approximately 15 output objects per run (survival
            estimates, censored data summary, quartiles, test statistics,
            rank statistics, covariance matrices) to just two objects:
            the survival plot and the log-rank test result.";
      item "The PROC PHREG output was reduced from approximately 8 objects
            (model information, convergence status, fit statistics,
            Type 3 tests, parameter estimates, hazard ratios, covariance
            matrix, PH test) to just the ParameterEstimates table which
            contains hazard ratios, confidence intervals, and p-values.";
      item "The ODS PDF style=htmlblue provided consistent coloring
            throughout the document, including colored chart bars and
            table headers. The explicit background=CX003366 navy style
            on PROC REPORT headers ensured all section tables had
            consistent visual branding.";
   end;

   h2 "6.4  Difficulties Faced"
      / style=[color=CX336699 font_size=13pt font_weight=bold];

   list / ordered=no style=[font_size=10pt];
      item "Tukey output variable name inconsistency: The first
            implementation of %tukey_if_sig used ods output LSMeanDiffCL
            to capture the pairwise comparison table and then referenced
            the column adjp in a PROC REPORT. The error 'Variable adjp
            is not on file WORK._TUKEY_Sx' occurred across all seven
            variables. After switching the reference to Probt, the same
            error recurred with Probt. This indicated that the variable
            names in the LSMeanDiffCL ODS output dataset were not what
            the documentation suggested for this SAS installation. The
            resolution was to abandon the capture-and-re-render approach
            entirely and use ods select LSMeanDiffCL to render the table
            directly, then switch to ods select MCLines with PROC GLM
            MEANS / TUKEY for a cleaner compact letter grouping output.";
      item "Black and white chart output on pages 13-14: The ODS PDF
            style=journal used in the initial version is a deliberately
            grayscale academic style. While PROC REPORT tables displayed
            in color due to explicit background= style overrides in the
            DEFINE statements, PROC SGPLOT charts rendered in grayscale
            because the journal style controls the graphics color palette.
            The STYLEATTRS datacolors= statement was ignored. Two fixes
            were applied: ods graphics on / attrpriority=color was added
            globally to override style-level color suppression, and the
            PDF style was changed from journal to htmlblue.";
      item "ODS SELECT scope: An ods select TableName statement applies
            to ALL subsequent output until reset, not just the next
            procedure. Forgetting to follow a filtered block with ods
            select all caused subsequent procedures to produce no visible
            output, which appeared as missing sections in the PDF.
            Disciplined pairing of every ods select none or ods select
            TableName with a corresponding ods select all immediately
            after the procedure resolved this.";
      item "Macro variable scoping in %generate_report: When %run_safety
            computed the patient counts (%let n_drug and %let n_plac via
            PROC SQL into), those macro variables were local to the
            macro by default. Footnotes referencing and n_drug or n_plac
            outside the computation block showed blank values. Using
            %global or ensuring footnote text was written inside the
            same macro where the variables were defined resolved the
            issue.";
      item "Page length and output volume: Without ODS filtering, a
            single run of all four analytical macros produced over 90
            pages of output from the raw procedure defaults. The
            targeted ODS SELECT approach reduced this to approximately
            13-15 pages. The Tukey section remained the most
            variable-length component since the number of significant
            variables determines how many tables appear.";
   end;
run;

ods pdf startpage=now;


/* ============================================================
   SECTION 7 - CONCLUSION
   ============================================================ */
proc odstext;
   h1 "Conclusion"
      / style=[color=CX003366 font_size=16pt font_weight=bold];

   h2 "7.1  Clinical Conclusions"
      / style=[color=CX336699 font_size=13pt font_weight=bold];

   p "The analysis of the PBC clinical trial dataset produced results
     that are consistent with the published Mayo Clinic findings.
     D-Penicillamine did not demonstrate a statistically significant
     survival benefit over Placebo in patients with Primary Biliary
     Cirrhosis. Across all analytical dimensions tested - survival
     time, adverse event rates, death rates, and lab value trajectories -
     the two treatment groups were statistically indistinguishable."
     / style=[font_size=10pt just=j];

   p "The strongest determinants of patient outcomes were disease-related
     rather than treatment-related. Histologic stage, serum bilirubin,
     serum albumin, and prothrombin time emerged as the dominant
     independent predictors of mortality in the Cox model. These findings
     have direct clinical implications: disease staging and liver function
     monitoring are more informative for prognosis than treatment
     assignment alone in this patient population."
     / style=[font_size=10pt just=j];

   h2 "7.2  Technical Conclusions"
      / style=[color=CX336699 font_size=13pt font_weight=bold];

   p "This project demonstrated the full analytical pipeline available
     in SAS Studio for clinical trial analysis, from raw data preparation
     through automated executive reporting. Key technical takeaways:"
     / style=[font_size=10pt just=j];

   list / ordered=no style=[font_size=10pt];
      item "ODS filtering (SELECT, EXCLUDE, OUTPUT) is essential for
            producing readable reports from SAS procedures that default
            to verbose output. Without filtering, a report covering
            four analytical sections would exceed 100 pages.";
      item "Macro programming enables consistent, reusable analysis
            components that can be re-run with different datasets or
            updated variable lists without duplicating code.";
      item "ODS output table and variable names can differ between SAS
            versions and procedure contexts. Building robustness by
            rendering tables directly (ods select) rather than capturing
            and re-rendering is more reliable than depending on specific
            column names in ODS output datasets.";
      item "ODS PDF style choice directly affects chart color behavior.
            The attrpriority=color option in ods graphics on is required
            to ensure PROC SGPLOT styleattrs color specifications are
            respected regardless of the ODS style in use.";
      item "Survival analysis and Cox regression remain the gold standard
            for time-to-event outcomes in clinical trials, and SAS
            PROC LIFETEST and PROC PHREG together provide a complete
            implementation with minimal additional coding required.";
   end;

   h2 "7.3  Limitations"
      / style=[color=CX336699 font_size=13pt font_weight=bold];

   list / ordered=no style=[font_size=10pt];
      item "Missing data: Cholesterol (9%), triglycerides (10%), and
            platelet count (4%) had notable missingness. No imputation
            was performed; complete-case analysis was used throughout,
            which may introduce selection bias if data are not missing
            completely at random.";
      item "The forest plot in Use Case 4 required manual entry of
            hazard ratios and confidence intervals from subgroup model
            output. Automating this with ODS OUTPUT from PROC PHREG
            would improve reproducibility for future analyses.";
      item "The proportional hazards assumption was not formally confirmed
            for all covariates. Time-varying effects, if present, would
            require extended Cox models or time-varying covariate
            specifications that were beyond the scope of this analysis.";
      item "All analyses are descriptive and hypothesis-generating in
            nature. No corrections for multiple comparisons were applied
            across the many tests conducted in Use Cases 3 and 5.
            Results should be interpreted accordingly.";
   end;
run;


/* ============================================================
   APPENDIX - FILE INVENTORY
   ============================================================ */
ods pdf startpage=now;

proc odstext;
   h1 "Appendix - Program File Inventory"
      / style=[color=CX003366 font_size=16pt font_weight=bold];

   p "All programs are stored in the SPL_Project library at
     /home/u64462473/SPL_Project. Each file is self-contained
     and references the pbc.pbc_trial dataset from the permanent
     library."
     / style=[font_size=10pt just=j];
run;

/* File inventory table */
data _filelist;
   length program $28 description $55 outputs $45;
   infile datalines dlm="|";
   input program $ description $ outputs $;
datalines;
01_data_prep.sas|Data cleaning, variable derivation, library setup|Cleaned pbc.pbc_trial dataset
02_descriptive.sas|Summary statistics, frequency tables, plots|PROC MEANS, PROC FREQ tables, box plots
03_anova.sas|One-way ANOVA, Tukey post-hoc, chi-square|ANOVA F-tables, Tukey groupings
04_survival.sas|KM curves, Cox regression, subgroup models|KM plots, HR table, forest plot data
05_safety.sas|Adverse event rates, Fisher exact tests|Safety summary table, bar charts
06_ods_report.sas|Master ODS PDF report with macro pipeline|PBC_Clinical_Trial_Report.pdf
07_project_report.sas|Project documentation and findings report|PBC_Project_Documentation_Report.pdf
;
run;

title "Appendix A - SAS Program Files";
proc report data=_filelist nowd
            style(header)=[background=CX003366 color=white
                            fontweight=bold fontsize=9pt]
            style(column)=[fontsize=9pt]
            style(report) =[borderwidth=2];
   column program description outputs;
   define program     / display "Program File"   style=[width=22%];
   define description / display "Purpose"        style=[width=42%];
   define outputs     / display "Primary Output" style=[width=32%];
run;
title;

proc datasets lib=work nolist; delete _filelist; quit;


/* ============================================================
   CLOSE ODS PDF
   ============================================================ */
ods pdf close;
ods graphics off;

%put NOTE: Documentation report written to -- &outfile.;
