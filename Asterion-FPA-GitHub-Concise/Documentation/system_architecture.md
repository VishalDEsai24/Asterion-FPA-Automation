# Asterion FP&A System Architecture

## Company
Asterion Components India Pvt. Ltd. (fictional); precision-engineered B2B manufacturing; INR; April-March financial year; Bengaluru HQ and Bengaluru/Pune/Chennai manufacturing facilities.

## Data flow
Source CSV/XLSX reports -> n8n ingestion -> raw PostgreSQL tables -> staging and deterministic validation -> validated PostgreSQL facts/dimensions -> Excel financial model and Power BI semantic model -> management reporting.

AI is an advisory exception-analysis layer. It receives only selected, validated metrics and rule-based exceptions, returns structured commentary, and never approves transactions or replaces deterministic controls.

## Layers
1. Source/raw: immutable original files and ingestion metadata.
2. Staging: standardised dates, currencies, account and department mappings.
3. Validation: required fields, duplicates, period checks, referential integrity, arithmetic and reconciliation controls.
4. Curated: validated facts and dimensions.
5. Consumption: Excel budgeting/forecasting and Power BI reporting.
6. Orchestration: n8n schedules, retries, audit logs, alerts and refresh triggers.

## Core dimensions
Date/period, account, department/cost centre, product, region, vendor.

## Core facts
Revenue detail, production cost detail, operating expense transactions, payroll/headcount, monthly P&L, monthly balance sheet, monthly cash flow.

## Important modelling note
The initial synthetic monthly balance sheet uses retained earnings as a balancing equity figure so the balance sheet balances by construction. Before using this as an accounting-grade integrated three-statement model, Phase 2/3 will replace that plug with a complete opening balance sheet and retained earnings roll-forward, and will validate inventory purchases, accruals, tax, debt and fixed-asset movements. This is deliberately disclosed rather than presented as audited accounting data.
