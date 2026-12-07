# Asterion FP&A — Release 1.0

## Business problem
The fictional manufacturing company relies on fragmented spreadsheets and manual reporting. The project demonstrates a structured data-to-finance workflow for monthly reporting, budgeting, forecasting and validation.

## What was implemented
- 36-month synthetic financial dataset with 151,448 rows across 19 CSV files.
- PostgreSQL/Supabase raw data foundation and SQL schema.
- Excel-based FY2026–27 budget and integrated planning model.
- Formula-driven financial controls and VBA integration source.
- n8n + Gemini AI review workflow in the development environment.

## Financial model coverage
Revenue planning, product/region revenue mix, payroll, operating expenses, monthly P&L, variance analysis, cash flow, balance sheet and scenario analysis.

## Control philosophy
Deterministic SQL and Excel controls are authoritative for arithmetic and reconciliation. AI provides additional anomaly observations and commentary only; it cannot approve financial statements or override failed controls.

## Status
Release 1.0 packages the data, SQL foundation, Excel model, VBA source and implementation documentation. The Power BI management reporting suite is planned as Release 2.0.
