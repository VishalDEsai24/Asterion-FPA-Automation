# Asterion Components India Pvt. Ltd.
## AI-Powered Financial Planning & Analysis (FP&A) Automation System

**Personal Project | Financial Planning & Analysis**

An integrated FP&A automation prototype designed to streamline financial planning, budgeting, forecasting, financial reporting and validation for a manufacturing business.

### Project Overview

This project simulates the finance operations of a mid-sized manufacturing company and demonstrates how financial data, budgeting models and AI-assisted validation can be integrated into a structured FP&A workflow.

The solution combines SQL-based data processing, PostgreSQL, dynamic Excel financial modelling, VBA automation, n8n workflow orchestration and Google Gemini AI.

**All company information and financial datasets used in this project are synthetic and created for portfolio demonstration.**

### Business Objectives

- Streamline budgeting and financial forecasting.
- Centralise historical financial and transactional data.
- Improve financial reporting and reconciliation.
- Automate repetitive financial validation activities.
- Identify unusual financial trends through AI-assisted analysis.
- Improve data accuracy and financial reporting reliability.

### Technology Stack

| Technology | Application |
|---|---|
| Microsoft Excel | Dynamic budgeting and financial modelling |
| PostgreSQL (Supabase) | Financial database management |
| SQL | Data transformation, financial views and reconciliation |
| Excel VBA | Financial validation and automation |
| n8n | Workflow orchestration and webhook integration |
| Google Gemini AI | AI-assisted financial review and anomaly commentary |

### Project Architecture

**End-to-End Workflow**

```text
Synthetic Financial Data
          |
          v
Supabase PostgreSQL
     (Raw Layer)
          |
          v
SQL Data Transformation
    (Staging Layer)
          |
          v
Financial Data Marts
    (Finance Layer)
          |
          v
Excel FP&A Model
          |
          v
VBA Financial Validation
          |
          v
n8n Workflow Automation
          |
          v
Google Gemini AI
          |
          v
AI-Assisted Financial Review
          |
          v
Human Review & Decision Making
```

### Key Project Components

**1. Financial Database & SQL Development**
- Structured three years of historical financial data.
- Processed 151,448+ synthetic financial and transactional records.
- Developed SQL-based staging transformations and financial data views.
- Created 27 staging and finance views.
- Implemented financial data validation and reconciliation queries.

**2. Dynamic Excel FP&A Model**

Developed an integrated financial planning model covering:

- Historical financial performance.
- Revenue budgeting and forecasting.
- Revenue mix analysis.
- Department-wise payroll budgeting.
- Operating expense budgeting.
- Monthly Profit & Loss forecasting.
- Actual vs Budget variance analysis.
- Cash flow forecasting.
- Balance Sheet forecasting.
- Scenario and sensitivity analysis.

**3. Financial Validation & Reconciliation**

Implemented SQL-based financial integrity checks covering:

- Revenue detail vs P&L.
- Production costs vs COGS.
- Operating expenses vs P&L.
- Non-production payroll vs P&L.
- Balance Sheet equation.
- Cash Flow vs Balance Sheet cash.
- Net income reconciliation.

**Validation Results:**
- 252 financial control results.
- 7 reconciliation controls.
- 36 monthly periods.
- 252 PASS results.
- 0 FAIL results.
- 0 REVIEW results in the final deterministic validation run.

**4. AI-Powered Financial Review Automation**

Integrated Excel VBA with n8n and Google Gemini AI through authenticated webhooks.

The workflow:
- Executes local financial validation.
- Sends selected financial information for AI review.
- Identifies unusual financial patterns and potential anomalies.
- Returns structured AI-assisted commentary to Excel.
- Retains human review for financial decisions.

AI is used as an advisory layer; SQL and Excel remain the financial calculation and validation sources of truth.

### Financial Planning Scope

The model incorporates:

- Revenue growth and historical seasonality.
- Raw material and direct labour cost assumptions.
- Factory overhead and operating expenses.
- Departmental payroll planning.
- Gross profit and EBITDA analysis.
- Depreciation, interest and taxation.
- Accounts receivable and payable.
- DSO, DPO and inventory days.
- Capital expenditure and cash flow forecasting.

### Key Project Metrics

| Metric | Project Scope |
|---|---:|
| Historical financial period | 3 years |
| Monthly historical periods | 36 |
| Synthetic financial records | 151,448+ |
| SQL staging and finance views | 27 |
| Excel model worksheets | 19 |
| Final financial validation results | 252 |
| Reconciliation controls | 7 |

### Key Learning Outcomes

- Financial Planning & Analysis (FP&A)
- Budgeting and Forecasting
- Financial Modelling
- Variance Analysis
- Management Reporting
- P&L and Cash Flow Analysis
- Working Capital Management
- Advanced Excel and VBA Automation
- SQL and PostgreSQL
- Financial Data Reconciliation
- AI-Assisted Financial Process Automation

### Important Assumptions & Limitations

- All financial data is synthetic and intended for demonstration.
- The project is a portfolio prototype, not a live enterprise deployment.
- AI-generated insights require human review.
- Certain working capital and scenario assumptions are simplified.
- The raw-material purchase data is a synthetic proxy, not a complete independent procurement and inventory ledger.
- Financial validation results demonstrate internal consistency of the synthetic dataset, not an independent audit opinion.

---

**Project:** Asterion Components India Pvt. Ltd. – AI-Powered FP&A Automation System  
**Focus:** Financial Planning & Analysis | Financial Modelling | SQL | Excel Automation | AI Integration
