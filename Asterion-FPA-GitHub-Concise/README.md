# Asterion Components India Pvt. Ltd. — AI-Powered FP&A Automation

**Personal portfolio project | Release 1.0 | Synthetic manufacturing data**

## Project overview
An end-to-end FP&A automation prototype for a fictional mid-sized precision-components manufacturer. It demonstrates structured financial data preparation, budgeting and forecasting, financial modelling, SQL reconciliation controls, and AI-assisted review.

All company and transaction data are synthetic. This is a portfolio prototype, not an audited or production financial system.

## Technology
- **Excel:** dynamic FP&A model for budgeting, forecasting, P&L, variance analysis, cash flow, balance sheet and scenario analysis.
- **PostgreSQL / Supabase and SQL:** raw data setup, staging and finance views, financial validation.
- **VBA:** Excel-side validation and webhook integration.
- **n8n + Google Gemini:** AI-assisted anomaly commentary; AI is advisory, not the financial source of truth.

## Architecture
`Synthetic source data → PostgreSQL raw layer → staging views → finance views / validation → Excel FP&A model → VBA → n8n webhook → Gemini review → Excel review output`

SQL and Excel formulas remain the source of truth. Deterministic controls use PASS / FAIL / REVIEW outcomes; AI commentary does not override them.

## Project scale
- 3 years of monthly historical financial data (FY2023–24 to FY2025–26).
- FY2026–27 budget model.
- Original source dataset: 151,448 records across 19 CSV files.
- Database architecture: 17 staging views and 10 finance views.
- Excel model: 19 worksheets.
- Final SQL validation evidence: 252 PASS results across 7 controls and 36 months.

## Repository contents
- `Excel_Model/` — integration-ready Excel FP&A model.
- `SQL/` — Supabase raw table setup, staging/finance view definitions and validation controls.
- `VBA_Source/` — VBA module and setup instructions. The distributed workbook is `.xlsx`; VBA source is separate and must be imported into an `.xlsm` working copy.
- `Sample_Data/` — compact historical, budget-driver and supporting datasets.
- `Validation_Evidence/` — consolidated final financial control results.
- `Documentation/` — architecture, data dictionary, implementation handbook and project notes.

## Why this repository is compact
Large transaction-level sales invoice, AP invoice, production transaction and raw-material purchase extracts, along with intermediate expanded transaction and historical financial workbooks, are excluded from this concise GitHub edition to keep it focused and easy to browse. The original dataset scale and row counts are documented; included sample and monthly datasets support understanding the model design.

## Validation results
The final reconstructed validation run contains 252 results:
- Balance sheet equation: 36 PASS
- Cash flow closing cash to balance sheet cash: 36 PASS
- Net income cross-check: 36 PASS
- Non-production payroll to P&L: 36 PASS
- Operating expense detail to P&L: 36 PASS
- Production cost detail to P&L: 36 PASS
- Revenue detail to P&L: 36 PASS

All 252 results were PASS, with zero FAIL and zero REVIEW in this deterministic run. A separate AI audit history contains a REVIEW recommendation; AI remains advisory and human review is required.

## Modelling limitations
- Data is synthetic and not audited.
- Raw-material purchase transactions in the full source dataset are a proxy, not an independent full procurement/inventory ledger.
- Historical retained earnings was a balancing figure; forecast retained earnings rolls forward from opening retained earnings and forecast net income.
- Some forecast drivers are simplified, including flat/provisional headcount and constant accrued expenses/other liabilities.
- Scenario analysis is an illustrative ±5% revenue sensitivity, not a fully dynamic reforecast.
- n8n/Gemini was tested in a local development environment. Credentials and webhook secrets are not included.
- Power BI is not included in this Release 1.0 project.

## Getting started
1. Review `Documentation/system_architecture.md` and the implementation handbook.
2. Open the Excel model in `Excel_Model/`.
3. Review the SQL scripts in `SQL/`. They are implementation/reference scripts and are not guaranteed to deploy every database object in one click.
4. Review the final control results in `Validation_Evidence/`.
