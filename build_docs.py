from docx import Document
from docx.shared import Pt, RGBColor, Inches
from docx.enum.text import WD_ALIGN_PARAGRAPH

doc = Document()

# ── Title ────────────────────────────────────────────────────
title = doc.add_heading('PBC Clinical Trial — SAS Pipeline Documentation', 0)
title.alignment = WD_ALIGN_PARAGRAPH.CENTER

sub = doc.add_paragraph('Primary Biliary Cirrhosis Dataset  |  Mayo Clinic  |  Path: /home/u64462473/SPL_Project')
sub.alignment = WD_ALIGN_PARAGRAPH.CENTER
sub.runs[0].italic = True
doc.add_page_break()

# ════════════════════════════════════════════════════════════
# SECTION 1 — USE CASE 1
# ════════════════════════════════════════════════════════════
doc.add_heading('Section 1 — Use Case 1: Data Upload and Validation', 1)
doc.add_heading('File: 01_upload_validate.sas', 2)

doc.add_heading('Purpose', 3)
doc.add_paragraph(
    'Imports pbc.csv from the SAS Studio home directory, inspects the raw '
    'structure, validates data integrity, and flags any out-of-range values '
    'before any transformations are applied.'
)

doc.add_heading('Dataset Details', 3)
tbl = doc.add_table(rows=1, cols=2)
tbl.style = 'Table Grid'
hdr = tbl.rows[0].cells
hdr[0].text = 'Property'
hdr[1].text = 'Value'
for k, v in [
    ('Source file',        'pbc.csv'),
    ('Output dataset',     'pbc.pbc_raw'),
    ('Total rows',         '418'),
    ('Total columns',      '21'),
    ('Trial patients',     '312  (trt = 1 or 2)'),
    ('Non-trial patients', '106  (trt = missing)'),
]:
    r = tbl.add_row().cells
    r[0].text = k
    r[1].text = v

doc.add_paragraph('')
doc.add_heading('Key Steps', 3)
for step, desc in [
    ('1. PROC IMPORT',
     'Reads pbc.csv with GETNAMES=YES and GUESSINGROWS=418. SAS automatically '
     'renames alk.phos to alk_phos because dots are not allowed in variable names.'),
    ('2. PROC CONTENTS',
     'Lists all 21 variables with type and length. Confirms the alk_phos rename '
     'succeeded before running downstream code.'),
    ('3. PROC FREQ',
     'Frequency tables for all categorical variables: status, trt, sex, ascites, '
     'hepato, spiders, edema, stage. The MISSING option ensures missing values '
     'are counted and not silently excluded.'),
    ('4. PROC MEANS',
     'Produces N, NMISS, MIN, MEAN, MEDIAN, MAX, STD for all 11 numeric variables. '
     'The NMISS column is the primary missing-value report.'),
    ('5. Range Flags',
     'A DATA step creates binary flag variables (flag_bili, flag_albumin, '
     'flag_protime, flag_age, flag_chol) for physiologically impossible values. '
     'any_flag=1 marks rows that need review.'),
    ('6. Duplicate Check',
     'PROC SORT with NODUPKEY and DUPOUT= writes duplicate IDs to a separate '
     'dataset. Result confirmed as 0 duplicates via %PUT.'),
    ('7. PROC UNIVARIATE',
     'Histograms with normal and kernel density overlays for bili, chol, albumin, '
     'protime. Reveals right-skewed distributions that inform imputation and '
     'ANOVA strategy in later use cases.'),
]:
    p = doc.add_paragraph(style='List Number')
    p.add_run(step + ': ').bold = True
    p.add_run(desc)

doc.add_heading('Important Notes', 3)
for note in [
    'Run Use Case 1 first in every new SAS session — pbc.pbc_raw must exist before Use Cases 2 and 3 can execute.',
    'The 106 non-trial patients are NOT errors. They are registry-only patients enrolled outside the randomised trial and are separated in Use Case 2.',
    'If PROC CONTENTS shows alk.phos instead of alk_phos, add a RENAME statement in the DATA step that follows PROC IMPORT.',
    'Bilirubin and cholesterol are heavily right-skewed (confirmed by histograms). Parametric tests on raw values should be interpreted cautiously — see Use Case 3, Section 4.',
]:
    doc.add_paragraph(note, style='List Bullet')

doc.add_page_break()

# ════════════════════════════════════════════════════════════
# SECTION 2 — USE CASE 2
# ════════════════════════════════════════════════════════════
doc.add_heading('Section 2 — Use Case 2: Cleaning and Preprocessing', 1)
doc.add_heading('File: 02_clean_preprocess.sas', 2)

doc.add_heading('Purpose', 3)
doc.add_paragraph(
    'Takes the raw import (pbc.pbc_raw) and produces two clean, analysis-ready '
    'datasets: pbc_all (all 418 patients, imputed) and pbc_trial (312 trial '
    'patients only). Applies three agreed cleaning steps: drop rownames, handle '
    'non-trial patients, and impute missing values.'
)

doc.add_heading('Output Datasets', 3)
tbl2 = doc.add_table(rows=1, cols=3)
tbl2.style = 'Table Grid'
for cell, txt in zip(tbl2.rows[0].cells, ['Dataset', 'Rows', 'Use']):
    cell.text = txt
for row in [
    ('pbc.pbc_all',   '418', 'Full cohort with non-trial patients retained'),
    ('pbc.pbc_trial', '312', 'Primary analysis set used by all downstream cases'),
]:
    r = tbl2.add_row().cells
    r[0].text = row[0]; r[1].text = row[1]; r[2].text = row[2]

doc.add_paragraph('')
doc.add_heading('Cleaning Steps', 3)
for step, desc in [
    ('Step 1 — Drop rownames',
     'The rownames column is an R artifact identical to id. Dropped via '
     'DROP=rownames in the SET statement. No data is lost.'),
    ('Step 2 — Flag non-trial patients',
     'Binary column non_trial created: 1 for the 106 registry patients '
     '(trt=missing), 0 for the 312 trial patients. Both groups are kept in '
     'pbc_all. Only non_trial=0 rows flow into pbc_trial.'),
    ('Step 3 — Median imputation (continuous)',
     'Medians computed from trial patients only (n=312) via PROC MEANS, stored '
     'in macro variables with CALL SYMPUTX. Applies to: chol (134 missing), '
     'trig (136), copper (108), alk_phos (106), ast (106), platelet (11), protime (2).'),
    ('Step 3 — Mode imputation (stage)',
     'PROC FREQ counts stage frequencies among trial patients sorted descending. '
     'Most frequent stage stored in &mode_stage and used to fill 6 missing values.'),
    ('Step 3 — Imputation flags',
     'Each imputed variable gets a companion _imp flag (e.g. chol_imp=1 means '
     'that row was imputed). Enables sensitivity analyses on non-imputed rows only.'),
    ('Step 4 — Variable labels',
     'All 20 clinical variables receive descriptive labels with units. Labels '
     'appear automatically in all PROC output.'),
    ('Step 4 — Derived variables',
     'New columns added: death (binary, status=2), agegroup (5 decade bands), '
     'bili_cat (4 clinical severity levels), low_albumin (flag <3.5 g/dL), '
     'female (0/1 numeric for regression).'),
]:
    p = doc.add_paragraph(style='List Number')
    p.add_run(step + ': ').bold = True
    p.add_run(desc)

doc.add_heading('Missing Value Summary (before imputation)', 3)
tbl3 = doc.add_table(rows=1, cols=3)
tbl3.style = 'Table Grid'
for cell, txt in zip(tbl3.rows[0].cells, ['Variable', 'Missing (n)', 'Imputation Method']):
    cell.text = txt
for v, m, i in [
    ('chol',     '134', 'Median of trial patients'),
    ('trig',     '136', 'Median of trial patients'),
    ('copper',   '108', 'Median of trial patients'),
    ('alk_phos', '106', 'Median of trial patients'),
    ('ast',      '106', 'Median of trial patients'),
    ('platelet', '11',  'Median of trial patients'),
    ('protime',  '2',   'Median of trial patients'),
    ('stage',    '6',   'Mode of trial patients'),
    ('trt',      '106', 'Not imputed — non-trial flag set'),
]:
    r = tbl3.add_row().cells
    r[0].text = v; r[1].text = m; r[2].text = i

doc.add_paragraph('')
doc.add_heading('Important Notes', 3)
for note in [
    'pbc_trial is the dataset used by all downstream use cases (3, 4, 5, 6). Never run analyses directly on pbc_raw.',
    'Median imputation preserves central tendency but compresses variance. For sensitivity analysis, re-run with complete cases using WHERE chol_imp=0 etc.',
    'The 106 non-trial patients have trt, ascites, hepato, spiders, alk_phos, ast missing simultaneously. This is structural missingness, not random. Do not impute trt.',
    'Imputation median values are printed to the SAS log via %PUT. Record these for your methods section.',
]:
    doc.add_paragraph(note, style='List Bullet')

doc.add_page_break()

# ════════════════════════════════════════════════════════════
# SECTION 3 — USE CASE 3
# ════════════════════════════════════════════════════════════
doc.add_heading('Section 3 — Use Case 3: ANOVA Comparison', 1)
doc.add_heading('File: 03_anova.sas', 2)

doc.add_heading('Purpose', 3)
doc.add_paragraph(
    'Tests whether biomarker levels differ significantly across treatment groups '
    '(D-Penicillamine vs Placebo) and histologic stages. Uses both parametric '
    '(ANOVA) and non-parametric (Wilcoxon) methods given the skewed distributions '
    'identified in Use Case 1.'
)

doc.add_heading('Input', 3)
doc.add_paragraph(
    'pbc.pbc_trial — 312 trial patients, zero missing values (produced by Use Case 2)'
)

doc.add_heading('Analysis Sections', 3)
for step, desc in [
    ('Section 1 — Baseline Balance',
     'PROC MEANS with CLASS TRT. Verifies that the two arms have comparable '
     'biomarker levels at enrolment. Significant baseline differences would '
     'require ANCOVA adjustment rather than plain ANOVA.'),
    ('Section 2 — Normality Testing',
     'PROC UNIVARIATE with NORMAL option runs Shapiro-Wilk per variable per arm. '
     'ODS SELECT limits output to the test table. If p < 0.05 the variable is '
     'non-normal and the Wilcoxon result in Section 4 becomes the primary test.'),
    ('Section 3 — One-Way ANOVA by Treatment',
     'PROC GLM with CLASS TRT for all 9 biomarkers. HOVTEST=LEVENE checks the '
     'equal-variance assumption. TUKEY post-hoc confirms the F-test p-value. '
     'Diagnostic and residual plots are generated via PLOTS=.'),
    ('Section 4 — Wilcoxon Rank-Sum',
     'PROC NPAR1WAY with WILCOXON for bili, chol, copper, alk_phos, ast, trig. '
     'This is the recommended primary test for skewed biomarkers and is '
     'equivalent to the Mann-Whitney U test.'),
    ('Section 5 — One-Way ANOVA by Stage',
     'PROC GLM with CLASS STAGE for key biomarkers. TUKEY CLDIFF outputs pairwise '
     'confidence intervals. MEANPLOT(CONNECT) shows the trend across stages 1-4.'),
    ('Section 6 — Two-Way ANOVA (Treatment x Stage)',
     'Tests the TRT*STAGE interaction term for bili and albumin. A significant '
     'interaction means the treatment effect varies by disease stage. '
     'LSMEANS with SLICE=TRT gives treatment p-values within each stage. '
     'INTPLOT visualises the interaction surface.'),
    ('Section 7 — Summary SQL Table',
     'PROC SQL with OUTER UNION CORR stacks per-variable means for both arms '
     'into one compact table suitable for copy-paste into a manuscript Table 1.'),
]:
    p = doc.add_paragraph(style='List Number')
    p.add_run(step + ': ').bold = True
    p.add_run(desc)

doc.add_heading('Variables Tested', 3)
tbl4 = doc.add_table(rows=1, cols=3)
tbl4.style = 'Table Grid'
for cell, txt in zip(tbl4.rows[0].cells, ['Variable', 'Units', 'Expected Distribution']):
    cell.text = txt
for v, u, d in [
    ('bili',     'mg/dL',    'Right-skewed — use Wilcoxon as primary'),
    ('albumin',  'g/dL',     'Approximately normal'),
    ('chol',     'mg/dL',    'Right-skewed — use Wilcoxon as primary'),
    ('copper',   'ug/day',   'Right-skewed — use Wilcoxon as primary'),
    ('alk_phos', 'U/liter',  'Right-skewed — use Wilcoxon as primary'),
    ('ast',      'U/mL',     'Right-skewed — use Wilcoxon as primary'),
    ('trig',     'mg/dL',    'Right-skewed — use Wilcoxon as primary'),
    ('platelet', 'x1000/mL', 'Approximately normal'),
    ('protime',  'seconds',  'Approximately normal'),
]:
    r = tbl4.add_row().cells
    r[0].text = v; r[1].text = u; r[2].text = d

doc.add_paragraph('')
doc.add_heading('Important Notes', 3)
for note in [
    'The %anova_trt and %anova_stage macros keep the code concise. To add a variable, add one macro call: %anova_trt(var=newvar, label=New Label);',
    'Section 2 normality p-values govern which test to report: if Shapiro-Wilk p < 0.05, cite the Wilcoxon result (Section 4) as primary; if p >= 0.05, cite the ANOVA F-test (Section 3).',
    'The two-way ANOVA in Section 6 requires adequate cell sizes per TRT x STAGE combination. Verify with PROC FREQ of trt*stage before interpreting interaction p-values.',
    'ODS GRAPHICS ON/OFF wraps the entire file. Add PLOTS=NONE inside the macros to suppress diagnostic plots if output volume is too large.',
]:
    doc.add_paragraph(note, style='List Bullet')

# ── Save ─────────────────────────────────────────────────────
doc.save(r'C:/Projects/SAS_Health_Report/documentation.docx')
print('documentation.docx created successfully.')
