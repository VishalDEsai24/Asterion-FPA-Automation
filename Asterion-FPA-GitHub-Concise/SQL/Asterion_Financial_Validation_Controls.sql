-- Asterion Components India Pvt. Ltd.
-- Release 1.0 | Reconstructed reusable financial validation controls
-- Purpose: Re-run the seven financial reconciliation controls represented
-- in raw.validation_results using the exported database schema.
--
-- IMPORTANT:
-- 1. This is a newly consolidated/reconstructed script, not a recovered copy
--    of the original historical SQL statements.
-- 2. Read-only: all statements are SELECT queries. No data or schema is changed.
-- 3. Monetary tolerance is INR 0.05, consistent with the recorded control
--    description for the monthly reconciliations. Adjust only if the control
--    owner formally approves a different tolerance.
-- 4. Run against the existing Asterion database after raw tables are populated.
--
-- Output: one row per validation control and period, with source/target values,
-- absolute difference, and PASS / FAIL / REVIEW status.

WITH
revenue_detail_monthly AS (
    SELECT period, SUM(revenue_inr) AS source_amount
    FROM raw.revenue_detail
    GROUP BY period
),
production_cost_monthly AS (
    SELECT period, SUM(cost_amount_inr) AS source_amount
    FROM raw.production_cost_detail
    GROUP BY period
),
opex_monthly AS (
    SELECT period, SUM(amount_inr) AS source_amount
    FROM raw.operating_expense_transactions
    GROUP BY period
),
payroll_monthly AS (
    -- Exclude D01 Manufacturing: the P&L comparison target is
    -- non-production payroll, so include departments D02-D08 only.
    SELECT period, SUM(payroll_cost_inr) AS source_amount
    FROM raw.payroll_headcount
    WHERE department_id IN ('D02', 'D03', 'D04', 'D05', 'D06', 'D07', 'D08')
    GROUP BY period
),
pnl AS (
    SELECT period, revenue_inr, total_cogs_inr, nonpayroll_opex_inr,
           nonproduction_payroll_inr, net_income_inr
    FROM raw.monthly_pnl
),
bs AS (
    SELECT period, total_assets_inr, total_liabilities_and_equity_inr,
           cash_inr
    FROM raw.monthly_balance_sheet
),
cf AS (
    SELECT period, closing_cash_inr, net_income_inr
    FROM raw.monthly_cash_flow
),
checks AS (
    -- 1. Product/region revenue detail vs monthly P&L revenue
    SELECT
        'Revenue detail to P&L'::text AS check_name,
        COALESCE(r.period, p.period) AS period,
        r.source_amount AS source_amount,
        p.revenue_inr AS target_amount,
        'Product-region revenue totals reconcile to monthly P&L'::text AS control_description
    FROM revenue_detail_monthly r
    FULL OUTER JOIN pnl p ON p.period = r.period

    UNION ALL

    -- 2. Production cost detail vs monthly P&L COGS
    SELECT
        'Production cost detail to P&L',
        COALESCE(c.period, p.period),
        c.source_amount,
        p.total_cogs_inr,
        'Materials, direct labour and factory overhead reconcile to COGS'
    FROM production_cost_monthly c
    FULL OUTER JOIN pnl p ON p.period = c.period

    UNION ALL

    -- 3. Operating expense transactions vs non-payroll operating expenses
    SELECT
        'Operating expense detail to P&L',
        COALESCE(o.period, p.period),
        o.source_amount,
        p.nonpayroll_opex_inr,
        'Department/vendor expense transactions reconcile to non-payroll operating expenses'
    FROM opex_monthly o
    FULL OUTER JOIN pnl p ON p.period = o.period

    UNION ALL

    -- 4. Non-manufacturing payroll (D02-D08) vs non-production payroll
    SELECT
        'Non-production payroll to P&L',
        COALESCE(h.period, p.period),
        h.source_amount,
        p.nonproduction_payroll_inr,
        'Payroll/headcount records reconcile to non-production payroll'
    FROM payroll_monthly h
    FULL OUTER JOIN pnl p ON p.period = h.period

    UNION ALL

    -- 5. Balance sheet equation
    SELECT
        'Balance sheet equation',
        period,
        total_assets_inr,
        total_liabilities_and_equity_inr,
        'Total assets reconcile to total liabilities and equity'
    FROM bs

    UNION ALL

    -- 6. Cash flow closing cash vs balance sheet cash
    SELECT
        'Cash flow to balance sheet cash',
        COALESCE(c.period, b.period),
        c.closing_cash_inr,
        b.cash_inr,
        'Cash flow closing cash reconciles to balance sheet cash'
    FROM cf c
    FULL OUTER JOIN bs b ON b.period = c.period

    UNION ALL

    -- 7. Cash flow net income vs P&L net income
    SELECT
        'Net income cross-check',
        COALESCE(c.period, p.period),
        c.net_income_inr,
        p.net_income_inr,
        'Cash flow net income reconciles to P&L net income'
    FROM cf c
    FULL OUTER JOIN pnl p ON p.period = c.period
)
SELECT
    check_name,
    period,
    source_amount,
    target_amount,
    CASE
        WHEN source_amount IS NULL OR target_amount IS NULL THEN NULL
        ELSE ABS(source_amount - target_amount)
    END AS absolute_difference_inr,
    control_description,
    CASE
        WHEN source_amount IS NULL OR target_amount IS NULL THEN 'REVIEW'
        WHEN ABS(source_amount - target_amount) <= 0.05 THEN 'PASS'
        ELSE 'FAIL'
    END AS status
FROM checks
ORDER BY check_name, period;
