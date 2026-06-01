from docx import Document
from docx.shared import Pt, Inches, RGBColor
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.oxml.ns import qn
from docx.oxml import OxmlElement
from datetime import date

doc = Document()

# ── Narrow margins to fit in 2 pages ────────────────────────
for section in doc.sections:
    section.top_margin    = Inches(0.6)
    section.bottom_margin = Inches(0.6)
    section.left_margin   = Inches(0.8)
    section.right_margin  = Inches(0.8)

def set_font(run, size=10, bold=False, color=None):
    run.font.size = Pt(size)
    run.font.bold = bold
    if color:
        run.font.color.rgb = RGBColor(*color)

def add_compact_para(doc, text, size=10, bold=False, space_before=2, space_after=2, color=None):
    p = doc.add_paragraph()
    p.paragraph_format.space_before = Pt(space_before)
    p.paragraph_format.space_after  = Pt(space_after)
    run = p.add_run(text)
    set_font(run, size=size, bold=bold, color=color)
    return p

def shade_row(row, hex_color='D9E1F2'):
    for cell in row.cells:
        tc   = cell._tc
        tcPr = tc.get_or_add_tcPr()
        shd  = OxmlElement('w:shd')
        shd.set(qn('w:val'),   'clear')
        shd.set(qn('w:color'), 'auto')
        shd.set(qn('w:fill'),  hex_color)
        tcPr.append(shd)

def style_table_header(row, size=9):
    for cell in row.cells:
        for para in cell.paragraphs:
            for run in para.runs:
                run.font.bold = True
                run.font.size = Pt(size)
                run.font.color.rgb = RGBColor(255, 255, 255)
        tc   = cell._tc
        tcPr = tc.get_or_add_tcPr()
        shd  = OxmlElement('w:shd')
        shd.set(qn('w:val'),   'clear')
        shd.set(qn('w:color'), 'auto')
        shd.set(qn('w:fill'),  '1F3864')
        tcPr.append(shd)

def set_cell_font(cell, size=9, bold=False):
    for para in cell.paragraphs:
        para.paragraph_format.space_before = Pt(1)
        para.paragraph_format.space_after  = Pt(1)
        for run in para.runs:
            run.font.size = Pt(size)
            run.font.bold = bold

# ══════════════════════════════════════════════════════════
# HEADER
# ══════════════════════════════════════════════════════════
title = doc.add_heading('SAS Healthcare Data Pipeline', 0)
title.alignment = WD_ALIGN_PARAGRAPH.CENTER
title.paragraph_format.space_before = Pt(0)
title.paragraph_format.space_after  = Pt(2)
for run in title.runs:
    run.font.size = Pt(16)
    run.font.color.rgb = RGBColor(31, 56, 100)

sub = doc.add_paragraph()
sub.alignment = WD_ALIGN_PARAGRAPH.CENTER
sub.paragraph_format.space_before = Pt(0)
sub.paragraph_format.space_after  = Pt(4)
r1 = sub.add_run('Progress Report  |  Team Techies  |  ')
r2 = sub.add_run(date.today().strftime('%B %d, %Y'))
for r in [r1, r2]:
    r.font.size = Pt(9)
    r.italic    = True
    r.font.color.rgb = RGBColor(89, 89, 89)

# ── Thin divider ─────────────────────────────────────────
p = doc.add_paragraph()
p.paragraph_format.space_before = Pt(0)
p.paragraph_format.space_after  = Pt(4)
pPr = p._p.get_or_add_pPr()
pBdr = OxmlElement('w:pBdr')
bottom = OxmlElement('w:bottom')
bottom.set(qn('w:val'), 'single')
bottom.set(qn('w:sz'), '6')
bottom.set(qn('w:space'), '1')
bottom.set(qn('w:color'), '1F3864')
pBdr.append(bottom)
pPr.append(pBdr)

# ══════════════════════════════════════════════════════════
# PROJECT OVERVIEW
# ══════════════════════════════════════════════════════════
h = doc.add_heading('Project Overview', 2)
h.paragraph_format.space_before = Pt(2)
h.paragraph_format.space_after  = Pt(2)
for run in h.runs:
    run.font.size = Pt(11)
    run.font.color.rgb = RGBColor(31, 56, 100)

add_compact_para(doc,
    'Build an automated SAS macro-based pipeline that ingests clinical trial data, '
    'executes statistical analyses, and generates a publication-ready report without '
    'manual intervention — reducing what currently takes weeks to a single pipeline run. '
    'Dataset: PBC (Primary Biliary Cirrhosis, Mayo Clinic, n=418). '
    'Environment: SAS Studio on SAS Viya  |  Path: /home/u64462473/SPL_Project',
    size=9, space_before=0, space_after=4
)

# Team row
p = doc.add_paragraph()
p.paragraph_format.space_before = Pt(0)
p.paragraph_format.space_after  = Pt(6)
r = p.add_run('Team:  ')
r.font.bold = True
r.font.size = Pt(9)
r2 = p.add_run('Rucha Keni   |   Satvik Nayak   |   Likitha Sri Kode   |   Tye Jamian')
r2.font.size = Pt(9)

# ══════════════════════════════════════════════════════════
# COMPLETED — USE CASES 1–3
# ══════════════════════════════════════════════════════════
h2 = doc.add_heading('Completed — Use Cases 1 to 3', 2)
h2.paragraph_format.space_before = Pt(2)
h2.paragraph_format.space_after  = Pt(3)
for run in h2.runs:
    run.font.size = Pt(11)
    run.font.color.rgb = RGBColor(31, 56, 100)

tbl = doc.add_table(rows=1, cols=3)
tbl.style = 'Table Grid'
tbl.autofit = False
widths = [0.6, 2.1, 4.2]
for i, w in enumerate(widths):
    tbl.columns[i].width = Inches(w)

hdr = tbl.rows[0]
for cell, txt in zip(hdr.cells, ['Use Case', 'Step', 'Analysis & Finding']):
    cell.text = txt
style_table_header(hdr)

rows_data = [
    ('UC 1\nData Upload &\nValidation',
     'Imported 418 records across 21 variables. Ran full structural audit: frequencies, '
     'descriptive stats, range flags, and duplicate checks.',
     'Of 418 records, 106 patients carry structurally missing treatment assignments — '
     'confirming a registry-only cohort that must be handled separately, not imputed. '
     'Bilirubin, cholesterol, and alkaline phosphatase exhibit heavy right skew, '
     'signalling that parametric tests alone will be insufficient for downstream comparisons.'),

    ('UC 2\nCleaning &\nPreprocessing',
     'Removed redundant column, separated non-trial patients, applied median/mode '
     'imputation to 8 variables, labelled all columns, and created derived features.',
     'The 312-patient trial cohort reaches zero missing values post-imputation. '
     'Triglycerides and cholesterol had the highest missingness (136 and 134 rows), '
     'yet both are concentrated in the non-trial group — suggesting the gap is '
     'structural rather than random and unlikely to bias trial-level inference.'),

    ('UC 3\nANOVA\nComparison',
     'Tested all 9 biomarkers across treatment arms and histologic stages using '
     'parametric ANOVA, Levene variance tests, Tukey HSD, and Wilcoxon rank-sum.',
     'No statistically significant biomarker difference was found between D-Penicillamine '
     'and Placebo arms, consistent with the drug\'s known limited clinical efficacy. '
     'Bilirubin and prothrombin time show a strong monotonic rise across stages 1 to 4, '
     'confirming histologic stage as the dominant disease severity marker in this cohort.'),
]

alt_colors = ['FFFFFF', 'EEF2F7']
for i, (uc, step, finding) in enumerate(rows_data):
    row = tbl.add_row()
    row.cells[0].text = uc
    row.cells[1].text = step
    row.cells[2].text = finding
    shade_row(row, alt_colors[i % 2])
    for cell in row.cells:
        set_cell_font(cell, size=8.5)
    set_cell_font(row.cells[0], size=8.5, bold=True)

doc.add_paragraph().paragraph_format.space_after = Pt(4)

# ══════════════════════════════════════════════════════════
# PLANNED — USE CASES 4–6
# ══════════════════════════════════════════════════════════
h3 = doc.add_heading('Planned — Use Cases 4 to 6', 2)
h3.paragraph_format.space_before = Pt(2)
h3.paragraph_format.space_after  = Pt(3)
for run in h3.runs:
    run.font.size = Pt(11)
    run.font.color.rgb = RGBColor(31, 56, 100)

tbl2 = doc.add_table(rows=1, cols=3)
tbl2.style = 'Table Grid'
tbl2.autofit = False
widths2 = [0.6, 2.1, 4.2]
for i, w in enumerate(widths2):
    tbl2.columns[i].width = Inches(w)

hdr2 = tbl2.rows[0]
for cell, txt in zip(hdr2.cells, ['Use Case', 'Objective', 'Expected Insight']):
    cell.text = txt
style_table_header(hdr2)

plan_rows = [
    ('UC 4\nSurvival\nAnalysis',
     'Kaplan-Meier curves stratified by treatment, stage, edema, and bilirubin '
     'category. Cox proportional hazards model with multivariable backward selection.',
     'Based on clinical literature, bilirubin, albumin, prothrombin time, and stage '
     'are expected to emerge as the strongest independent predictors of mortality. '
     'The treatment arm is not anticipated to show a significant survival advantage, '
     'which would reinforce the ANOVA finding of limited D-Penicillamine efficacy.'),

    ('UC 5\nSafety\nMetrics',
     'Adverse event rates (ascites, edema, hepatomegaly, spider angiomata) and '
     'abnormal lab flags by treatment arm. Logistic regression for odds of death.',
     'Edema and ascites — both markers of portal hypertension — are expected to '
     'concentrate in advanced-stage patients and correlate with poor outcomes. '
     'The safety profile will determine whether either arm carries a higher '
     'adverse event burden beyond what is explained by baseline disease severity.'),

    ('UC 6\nAutomated\nPipeline',
     'A single parameterised master macro that executes all prior use cases '
     'end-to-end and outputs a complete ODS PDF report in one run.',
     'This is the core deliverable of the project — demonstrating that SAS macros '
     'can replace weeks of manual biostatistician work. Success is measured by the '
     'pipeline accepting a new dataset and producing a publication-ready report '
     'without any manual intervention or code modification.'),
]

for i, (uc, obj, insight) in enumerate(plan_rows):
    row = tbl2.add_row()
    row.cells[0].text = uc
    row.cells[1].text = obj
    row.cells[2].text = insight
    shade_row(row, alt_colors[i % 2])
    for cell in row.cells:
        set_cell_font(cell, size=8.5)
    set_cell_font(row.cells[0], size=8.5, bold=True)

# ── Footer divider ────────────────────────────────────────
doc.add_paragraph().paragraph_format.space_after = Pt(4)
p2 = doc.add_paragraph()
p2.paragraph_format.space_before = Pt(2)
p2.paragraph_format.space_after  = Pt(2)
pPr2 = p2._p.get_or_add_pPr()
pBdr2 = OxmlElement('w:pBdr')
top2 = OxmlElement('w:top')
top2.set(qn('w:val'), 'single')
top2.set(qn('w:sz'), '4')
top2.set(qn('w:space'), '1')
top2.set(qn('w:color'), '1F3864')
pBdr2.append(top2)
pPr2.append(pBdr2)
r = p2.add_run(
    'Dataset: PBC (Primary Biliary Cirrhosis, Mayo Clinic)  |  '
    'n=418 (312 trial, 106 registry)  |  21 variables  |  '
    'Environment: SAS Studio on SAS Viya  |  All code at /home/u64462473/SPL_Project'
)
r.font.size = Pt(7.5)
r.font.italic = True
r.font.color.rgb = RGBColor(89, 89, 89)
p2.alignment = WD_ALIGN_PARAGRAPH.CENTER

doc.save(r'C:/Projects/SAS_Health_Report/Progress_Report.docx')
print('Progress_Report.docx created.')
