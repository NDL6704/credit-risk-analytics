# Credit Risk Analytics

**From loan-level data quality checks to actionable portfolio insights.**

An end-to-end credit risk analytics project using **SQL Server, Python, and Power BI** to explore 32,581 loan profiles, identify concentrations of observed default, and communicate evidence for further underwriting review.

[Power BI dashboard](powerbi/CreditRiskAnalytics.pbix) ? [Editable Power BI project](powerbi/CreditRiskAnalytics.pbip) ? [Analysis notebook](05_visualization.ipynb) ? [Word report](BAO_CAO_TONG_HOP_CREDIT_RISK.docx)

## Portfolio at a glance

| Loan profiles | Observed defaults | Observed default rate |
|---:|---:|---:|
| 32,581 | 7,108 | 21.82% |

## Business objective

Identify where observed default is concentrated and whether loan grade alone captures the differences visible across borrower segments. The analysis focuses on three questions:

1. Which grades contribute the largest number of default cases?
2. Does loan-to-income ratio (LTI) distinguish default rates within the same grade?
3. Which housing and LTI combinations warrant closer review within Grade D?

The outputs support **investigation and review prioritization**. They do not establish an automatic lending policy or estimate monetary credit losses.

## Key findings

| Finding | Evidence | Business interpretation |
|---|---|---|
| Grade D is a priority concentration | 11.13% of profiles; 30.12% of all default cases; 59.05% within-group default rate | Prioritize a segment with both substantial volume and elevated observed default. |
| LTI adds information within grade | In Grade A, default rises from 11.26% at LTI 25–<30% to 49.64% at 30–<35%; the pattern also appears in B and C | Grade composition alone does not explain the observed LTI association. |
| Defaults within D concentrate in RENT | RENT accounts for 58.27% of D profiles and 72.82% of D default cases; its within-group default rate is 73.78% | Investigate housing-related cash-flow conditions alongside other borrower characteristics. |
| A specific intersection needs source verification | D–RENT–LTI ≥30%: 398 defaults among 403 profiles (98.76%) | Verify labels, income, loan purpose and data-generation processes before considering policy changes. |

**The segments overlap.** Their counts or contributions must not be added as independent sources of risk. Default contribution uses all portfolio defaults as its denominator; within-group default rate uses the group's valid outcome records.

## Selected analysis visuals

### Portfolio concentration by grade

![Portfolio share and contribution to default cases by loan grade](outputs/figures/01_grade_default_contribution.png)

### LTI comparison within credit grade

![Observed default rates in two adjacent LTI bands within each grade](outputs/figures/02_lti_default_by_grade.png)

### Housing composition within Grade D

![Housing profile share and default contribution within Grade D](outputs/figures/03_grade_d_home_ownership.png)

These images are reproducible Python analysis figures. The interactive Power BI report is provided separately below.

## Power BI dashboard

Open **[CreditRiskAnalytics.pbix](powerbi/CreditRiskAnalytics.pbix)** in Power BI Desktop to view the finished dashboard with its embedded data. The editable **[PBIP source project](powerbi/CreditRiskAnalytics.pbip)** and report/model definitions are also included. To refresh, supply the analytical CSV locally and update its path.

| Page | Purpose | Visuals |
|---|---|---|
| 01 · Portfolio | Explain concentration, scale and default rates | KPI cards, clustered columns, horizontal bars and a donut by loan purpose |
| 02 · LTI | Compare adjacent LTI bands within grade | Clustered columns, a line chart over narrower LTI bands and a detailed evidence matrix |
| 03 · Grade D | Examine housing × LTI inside the priority grade | Segment KPIs, grouped bars/columns, a housing donut and a detail matrix |

Country and loan-purpose slicers are synchronized across pages. Page 03 is restricted to Grade D. Tooltips provide detailed values without crowding the charts. Report labels are in Vietnamese.

For a data refresh on another machine, update the CSV path in **Transform data → CreditRisk → Advanced Editor → File.Contents(...)**, then select **Close & Apply → Refresh**. Keep the `.Report` and `.SemanticModel` folders beside the `.pbip` file when opening the source project. Local caches and credentials are excluded from version control.

## Analytical workflow

**Source → Audit → Preparation → EDA → Validation → Dashboard**

1. **Source preparation:** convert the supplied Excel sheet into a CSV for SQL Server and Python.
2. **Data audit:** inspect record counts, identifier uniqueness, missing values, implausible ages/tenure, category values and derived ratios.
3. **Preparation:** preserve source records and add explicit review flags and cleaned fields rather than silently replacing missing or invalid values with zero.
4. **Exploration:** compare default counts, within-segment rates, portfolio shares and contributions across credit and borrower characteristics.
5. **Validation:** reconcile SQL and Python outputs, use Wilson 95% intervals, test narrower LTI bands, and stratify by grade, housing and LTI.
6. **Communication:** present three principal findings in the notebook, written report and interactive dashboard.

## Data definitions and quality decisions

| Item | Convention used in this project |
|---|---|
| Source | Supplied `Credit Risk Dataset.xlsx`, including the data dictionary; analytical CSV contains 32,581 rows and 29 source columns |
| Unit of analysis | One source profile per unique `client_ID`; not independently established as a loan-level longitudinal identifier |
| Outcome | `loan_status`: 0 = non-default, 1 = default; non-default does not establish full repayment or an entirely on-time payment history |
| LTI | Loan amount divided by annual income; rounded to six decimal places before banding |
| Band boundaries | Left-inclusive, right-exclusive; e.g. 30–<35% includes 30% and excludes 35% |
| Dataset DTI | `(loan_amnt + other_debt) / person_income`; this differs from monthly debt service divided by monthly income |
| Missing tenure | 895 source records are kept as a separate missing category |
| Invalid tenure | Two records have tenure exceeding age; flagged separately and set to NULL in the cleaned field |
| Age review | Five records above 100 are flagged under a project review convention; original values are preserved |
| Missing interest | 3,116 records are retained and explicitly identified |
| Ratio discrepancy | `loan_percent_income` differs from rounded LTI in 651 records; the original field is retained, and the verified loan/income calculation is used for LTI analysis |

The SQL setup script contains a targeted repair for nine values lost during import, based on reconciliation with the original source. This is not a general missing-value imputation rule.

## Repository structure

```text
credit-risk-analytics/
├── powerbi/
│   ├── CreditRiskAnalytics.pbix
│   ├── CreditRiskAnalytics.pbip
│   ├── CreditRiskAnalytics.Report/
│   └── CreditRiskAnalytics.SemanticModel/
├── 00_setup_and_import_fix.sql
├── 01_data_audit.sql
├── 02_data_preparation.sql
├── 03_exploratory_analysis.sql
├── 04_key_findings.sql
├── 05_visualization.ipynb
├── outputs/
│   ├── figures/                      # Three analysis figures
│   └── tables/                       # Six supporting evidence tables
├── Credit Risk Dataset.xlsx
├── credit_risk_raw.csv
├── requirements.txt
├── BAO_CAO_TONG_HOP_CREDIT_RISK.docx
└── BAO_CAO_TONG_HOP_CREDIT_RISK.pdf
```

## Reproduce the analysis

### Python

Run from the repository root. The analysis environment uses Python 3.12; dependencies are pinned in `requirements.txt`.

```powershell
python -m venv .venv
.\.venv\Scripts\python.exe -m pip install -r requirements.txt
```

Open `05_visualization.ipynb` in VS Code or Jupyter, select the environment, then **Restart → Run All**. Place `credit_risk_raw.csv` in the repository root before execution. The notebook reads this local CSV and regenerates the figures and six supporting CSV tables. It does not modify SQL Server.

Source Excel/CSV files and generated CSV evidence tables are excluded. Obtain the original dataset separately and prepare `credit_risk_raw.csv` locally using the documented schema. The assignment brief, local Excel-to-CSV utility, PDF edition, personal notes and report-generation helpers are also excluded.

### SQL Server

1. Connect to your SQL Server instance using SSMS and create/select `CreditRiskAnalytics`.
2. Import `credit_risk_raw.csv` into `dbo.credit_risk_raw`. Verify types and NULL handling: prior default is Y/N text; the outcome is integer 0/1.
3. Run `01_data_audit.sql`, then `02_data_preparation.sql` to create the analytical view.
4. Run the relevant blocks of `03_exploratory_analysis.sql` and `04_key_findings.sql`.

**Run setup selectively:** `00_setup_and_import_fix.sql` includes database creation and a source-specific import repair. Do not execute the entire script blindly against an existing database. Historical EDA queries use floating-point ratios; use the normalized decimal calculation in the key-findings SQL/notebook when reconciling boundary-sensitive LTI results.

### Reconciliation checkpoints

| Check | Expected result |
|---|---:|
| Total profiles / default cases | 32,581 / 7,108 |
| Grade D profiles / default cases | 3,626 / 2,141 |
| Grade A, LTI 30–<35%: profiles / default cases | 421 / 209 |
| All grades, LTI 30–<35%: profiles / default cases | 1,815 / 1,120 |
| D–RENT–LTI ≥30%: profiles / default cases | 403 / 398 |

## Limitations and next steps

- All stratification, sensitivity analysis and interval calculations use the **same dataset**; no independent out-of-sample validation has been performed.
- Wilson intervals quantify sampling uncertainty under their assumptions. They do not correct label errors, selection bias or synthetic data patterns.
- LTI banding identifies an association around a region, not an exact causal threshold at 30%.
- No observation dates are available for vintage/cohort analysis or a specified prediction horizon.
- Loan amount is not established as exposure at default. EAD, LGD, recoveries, revenues and costs are insufficient for a complete expected-loss or profitability calculation.

Before changing underwriting policy, verify the source and label definitions, validate on new observations, and assess actual financial exposure and recoveries.

## Version-control scope

The current repository tree contains SQL scripts, the Python notebook, analysis figures, the Word report, the finished PBIX dashboard and editable Power BI source definitions. The PBIX includes embedded data as part of the finished deliverable. Standalone raw datasets, generated CSV tables and PDF files are excluded. Notebook outputs and the Word report retain aggregate analytical results. Previously committed files remain in Git history. Personal notes, construction helpers, environments, credentials and caches are excluded through `.gitignore`.
