-- Asterion Components India Pvt. Ltd. | Supabase view definitions
-- Exported from pg_catalog.pg_views; contains view SQL only, not table data or table DDL.
-- Review dependencies and apply in dependency order when restoring to another database.


-- ==================== STAGING SCHEMA ====================


-- View: staging.stg_accounts_payable_invoice_transactions
CREATE OR REPLACE VIEW staging.stg_accounts_payable_invoice_transactions AS
SELECT row_id AS source_row_id,
    ingested_at,
    source_file,
    NULLIF(btrim(ap_invoice_id), ''::text) AS ap_invoice_id,
    NULLIF(btrim(source_expense_id), ''::text) AS source_expense_id,
    invoice_date,
    period,
    btrim(financial_year) AS financial_year,
    NULLIF(btrim(department_id), ''::text) AS department_id,
    NULLIF(btrim(department_name), ''::text) AS department_name,
    NULLIF(btrim(account_code), ''::text) AS account_code,
    NULLIF(btrim(expense_category), ''::text) AS expense_category,
    NULLIF(btrim(vendor_id), ''::text) AS vendor_id,
    NULLIF(btrim(vendor_name), ''::text) AS vendor_name,
    NULLIF(btrim(purchase_order_id), ''::text) AS purchase_order_id,
    invoice_amount_inr,
    upper(btrim(currency)) AS currency,
    payment_terms_days,
    upper(NULLIF(btrim(posting_status), ''::text)) AS posting_status,
    count(*) OVER (PARTITION BY NULLIF(btrim(ap_invoice_id), ''::text)) AS business_key_count,
        CASE
            WHEN ((NULLIF(btrim(ap_invoice_id), ''::text) IS NULL) OR (invoice_date IS NULL) OR (period IS NULL) OR (invoice_amount_inr IS NULL)) THEN 'MISSING_REQUIRED_FIELD'::text
            WHEN (count(*) OVER (PARTITION BY NULLIF(btrim(ap_invoice_id), ''::text)) > 1) THEN 'DUPLICATE_KEY'::text
            WHEN (invoice_amount_inr < (0)::numeric) THEN 'INVALID_VALUE'::text
            ELSE 'VALID'::text
        END AS data_quality_status
   FROM raw.accounts_payable_invoice_transactions;


-- View: staging.stg_business_assumptions
CREATE OR REPLACE VIEW staging.stg_business_assumptions AS
SELECT row_id AS source_row_id,
    ingested_at,
    source_file,
    NULLIF(btrim(assumption_name), ''::text) AS assumption_name,
    assumption_value,
    NULLIF(btrim(frequency_or_unit), ''::text) AS frequency_or_unit,
    NULLIF(btrim(business_rationale), ''::text) AS business_rationale,
    NULLIF(btrim(model_usage), ''::text) AS model_usage,
    count(*) OVER (PARTITION BY NULLIF(btrim(assumption_name), ''::text)) AS business_key_count,
        CASE
            WHEN ((NULLIF(btrim(assumption_name), ''::text) IS NULL) OR (assumption_value IS NULL)) THEN 'MISSING_REQUIRED_FIELD'::text
            WHEN (count(*) OVER (PARTITION BY NULLIF(btrim(assumption_name), ''::text)) > 1) THEN 'DUPLICATE_KEY'::text
            ELSE 'VALID'::text
        END AS data_quality_status
   FROM raw.business_assumptions;


-- View: staging.stg_chart_of_accounts
CREATE OR REPLACE VIEW staging.stg_chart_of_accounts AS
SELECT row_id AS source_row_id,
    ingested_at,
    source_file,
    NULLIF(btrim(account_code), ''::text) AS account_code,
    NULLIF(btrim(account_name), ''::text) AS account_name,
    NULLIF(btrim(account_group), ''::text) AS account_group,
    upper(NULLIF(btrim(normal_balance), ''::text)) AS normal_balance,
    count(*) OVER (PARTITION BY NULLIF(btrim(account_code), ''::text)) AS business_key_count,
        CASE
            WHEN ((NULLIF(btrim(account_code), ''::text) IS NULL) OR (NULLIF(btrim(account_name), ''::text) IS NULL) OR (NULLIF(btrim(account_group), ''::text) IS NULL) OR (NULLIF(btrim(normal_balance), ''::text) IS NULL)) THEN 'MISSING_REQUIRED_FIELD'::text
            WHEN (count(*) OVER (PARTITION BY NULLIF(btrim(account_code), ''::text)) > 1) THEN 'DUPLICATE_KEY'::text
            ELSE 'VALID'::text
        END AS data_quality_status
   FROM raw.chart_of_accounts;


-- View: staging.stg_department_master
CREATE OR REPLACE VIEW staging.stg_department_master AS
SELECT row_id AS source_row_id,
    ingested_at,
    source_file,
    NULLIF(btrim(department_id), ''::text) AS department_id,
    NULLIF(btrim(department_name), ''::text) AS department_name,
    count(*) OVER (PARTITION BY NULLIF(btrim(department_id), ''::text)) AS business_key_count,
        CASE
            WHEN ((NULLIF(btrim(department_id), ''::text) IS NULL) OR (NULLIF(btrim(department_name), ''::text) IS NULL)) THEN 'MISSING_REQUIRED_FIELD'::text
            WHEN (count(*) OVER (PARTITION BY NULLIF(btrim(department_id), ''::text)) > 1) THEN 'DUPLICATE_KEY'::text
            ELSE 'VALID'::text
        END AS data_quality_status
   FROM raw.department_master;


-- View: staging.stg_monthly_balance_sheet
CREATE OR REPLACE VIEW staging.stg_monthly_balance_sheet AS
SELECT row_id AS source_row_id,
    ingested_at,
    source_file,
    period,
    btrim(financial_year) AS financial_year,
    cash_inr,
    accounts_receivable_inr,
    inventory_inr,
    net_property_plant_equipment_inr,
    other_assets_inr,
    total_assets_inr,
    accounts_payable_inr,
    accrued_expenses_inr,
    other_liabilities_inr,
    debt_inr,
    total_liabilities_inr,
    share_capital_inr,
    retained_earnings_inr,
    total_equity_inr,
    total_liabilities_and_equity_inr,
    balance_check_inr,
    count(*) OVER (PARTITION BY period) AS business_key_count,
        CASE
            WHEN ((period IS NULL) OR (financial_year IS NULL) OR (total_assets_inr IS NULL) OR (total_liabilities_and_equity_inr IS NULL) OR (balance_check_inr IS NULL)) THEN 'MISSING_REQUIRED_FIELD'::text
            WHEN (count(*) OVER (PARTITION BY period) > 1) THEN 'DUPLICATE_KEY'::text
            WHEN (abs(balance_check_inr) > 0.01) THEN 'IMBALANCED'::text
            ELSE 'VALID'::text
        END AS data_quality_status
   FROM raw.monthly_balance_sheet;


-- View: staging.stg_monthly_cash_flow
CREATE OR REPLACE VIEW staging.stg_monthly_cash_flow AS
SELECT row_id AS source_row_id,
    ingested_at,
    source_file,
    period,
    btrim(financial_year) AS financial_year,
    opening_cash_inr,
    net_income_inr,
    depreciation_addback_inr,
    change_in_receivables_inr,
    change_in_inventory_inr,
    change_in_payables_inr,
    change_in_accruals_inr,
    net_cash_from_operations_inr,
    capital_expenditure_inr,
    debt_drawdown_inr,
    debt_repayment_inr,
    dividends_inr,
    net_cash_from_financing_inr,
    closing_cash_inr,
    count(*) OVER (PARTITION BY period) AS business_key_count,
        CASE
            WHEN ((period IS NULL) OR (financial_year IS NULL) OR (opening_cash_inr IS NULL) OR (net_cash_from_operations_inr IS NULL) OR (closing_cash_inr IS NULL)) THEN 'MISSING_REQUIRED_FIELD'::text
            WHEN (count(*) OVER (PARTITION BY period) > 1) THEN 'DUPLICATE_KEY'::text
            ELSE 'VALID'::text
        END AS data_quality_status
   FROM raw.monthly_cash_flow;


-- View: staging.stg_monthly_pnl
CREATE OR REPLACE VIEW staging.stg_monthly_pnl AS
SELECT row_id AS source_row_id,
    ingested_at,
    source_file,
    period,
    btrim(financial_year) AS financial_year,
    revenue_inr,
    raw_materials_inr,
    direct_labour_inr,
    factory_overheads_inr,
    total_cogs_inr,
    gross_profit_inr,
    nonproduction_payroll_inr,
    nonpayroll_opex_inr,
    depreciation_inr,
    ebitda_inr,
    ebit_inr,
    interest_expense_inr,
    profit_before_tax_inr,
    income_tax_inr,
    net_income_inr,
    count(*) OVER (PARTITION BY period) AS business_key_count,
        CASE
            WHEN ((period IS NULL) OR (financial_year IS NULL) OR (revenue_inr IS NULL) OR (total_cogs_inr IS NULL) OR (gross_profit_inr IS NULL) OR (net_income_inr IS NULL)) THEN 'MISSING_REQUIRED_FIELD'::text
            WHEN (count(*) OVER (PARTITION BY period) > 1) THEN 'DUPLICATE_KEY'::text
            WHEN ((revenue_inr < (0)::numeric) OR (total_cogs_inr < (0)::numeric)) THEN 'INVALID_VALUE'::text
            WHEN (abs(((revenue_inr - total_cogs_inr) - gross_profit_inr)) > 0.01) THEN 'FINANCIAL_CALCULATION_MISMATCH'::text
            ELSE 'VALID'::text
        END AS data_quality_status
   FROM raw.monthly_pnl;


-- View: staging.stg_operating_expense_transactions
CREATE OR REPLACE VIEW staging.stg_operating_expense_transactions AS
SELECT row_id AS source_row_id,
    ingested_at,
    source_file,
    NULLIF(btrim(transaction_id), ''::text) AS transaction_id,
    period,
    btrim(financial_year) AS financial_year,
    NULLIF(btrim(department_id), ''::text) AS department_id,
    NULLIF(btrim(department_name), ''::text) AS department_name,
    NULLIF(btrim(account_code), ''::text) AS account_code,
    NULLIF(btrim(expense_category), ''::text) AS expense_category,
    NULLIF(btrim(vendor_id), ''::text) AS vendor_id,
    NULLIF(btrim(vendor_name), ''::text) AS vendor_name,
    amount_inr,
    upper(btrim(currency)) AS currency,
    upper(NULLIF(btrim(expense_type), ''::text)) AS expense_type,
    count(*) OVER (PARTITION BY NULLIF(btrim(transaction_id), ''::text)) AS business_key_count,
        CASE
            WHEN ((NULLIF(btrim(transaction_id), ''::text) IS NULL) OR (period IS NULL) OR (department_id IS NULL) OR (amount_inr IS NULL)) THEN 'MISSING_REQUIRED_FIELD'::text
            WHEN (count(*) OVER (PARTITION BY NULLIF(btrim(transaction_id), ''::text)) > 1) THEN 'DUPLICATE_KEY'::text
            WHEN (amount_inr < (0)::numeric) THEN 'INVALID_VALUE'::text
            ELSE 'VALID'::text
        END AS data_quality_status
   FROM raw.operating_expense_transactions;


-- View: staging.stg_payroll_headcount
CREATE OR REPLACE VIEW staging.stg_payroll_headcount AS
SELECT row_id AS source_row_id,
    ingested_at,
    source_file,
    period,
    btrim(financial_year) AS financial_year,
    NULLIF(btrim(department_id), ''::text) AS department_id,
    NULLIF(btrim(department_name), ''::text) AS department_name,
    headcount,
    payroll_cost_inr,
    average_cost_per_employee_inr,
    count(*) OVER (PARTITION BY period, payroll_headcount.department_id) AS business_key_count,
        CASE
            WHEN ((period IS NULL) OR (department_id IS NULL) OR (headcount IS NULL) OR (payroll_cost_inr IS NULL)) THEN 'MISSING_REQUIRED_FIELD'::text
            WHEN (count(*) OVER (PARTITION BY period, payroll_headcount.department_id) > 1) THEN 'DUPLICATE_KEY'::text
            WHEN ((headcount < 0) OR (payroll_cost_inr < (0)::numeric)) THEN 'INVALID_VALUE'::text
            ELSE 'VALID'::text
        END AS data_quality_status
   FROM raw.payroll_headcount;


-- View: staging.stg_product_master
CREATE OR REPLACE VIEW staging.stg_product_master AS
SELECT row_id AS source_row_id,
    ingested_at,
    source_file,
    NULLIF(btrim(product_id), ''::text) AS product_id,
    NULLIF(btrim(product_name), ''::text) AS product_name,
    revenue_mix,
    base_selling_price_inr,
    count(*) OVER (PARTITION BY NULLIF(btrim(product_id), ''::text)) AS business_key_count,
        CASE
            WHEN ((NULLIF(btrim(product_id), ''::text) IS NULL) OR (NULLIF(btrim(product_name), ''::text) IS NULL) OR (revenue_mix IS NULL) OR (base_selling_price_inr IS NULL)) THEN 'MISSING_REQUIRED_FIELD'::text
            WHEN ((revenue_mix < (0)::numeric) OR (revenue_mix > (1)::numeric) OR (base_selling_price_inr < (0)::numeric)) THEN 'INVALID_VALUE'::text
            WHEN (count(*) OVER (PARTITION BY NULLIF(btrim(product_id), ''::text)) > 1) THEN 'DUPLICATE_KEY'::text
            ELSE 'VALID'::text
        END AS data_quality_status
   FROM raw.product_master;


-- View: staging.stg_production_cost_detail
CREATE OR REPLACE VIEW staging.stg_production_cost_detail AS
SELECT row_id AS source_row_id,
    ingested_at,
    source_file,
    period,
    btrim(financial_year) AS financial_year,
    NULLIF(btrim(product_id), ''::text) AS product_id,
    NULLIF(btrim(product_name), ''::text) AS product_name,
    NULLIF(btrim(cost_component), ''::text) AS cost_component,
    cost_amount_inr,
    count(*) OVER (PARTITION BY period, production_cost_detail.product_id, production_cost_detail.cost_component) AS business_key_count,
        CASE
            WHEN ((period IS NULL) OR (financial_year IS NULL) OR (product_id IS NULL) OR (cost_component IS NULL) OR (cost_amount_inr IS NULL)) THEN 'MISSING_REQUIRED_FIELD'::text
            WHEN (count(*) OVER (PARTITION BY period, production_cost_detail.product_id, production_cost_detail.cost_component) > 1) THEN 'DUPLICATE_KEY'::text
            WHEN (cost_amount_inr < (0)::numeric) THEN 'INVALID_VALUE'::text
            ELSE 'VALID'::text
        END AS data_quality_status
   FROM raw.production_cost_detail;


-- View: staging.stg_production_cost_transactions
CREATE OR REPLACE VIEW staging.stg_production_cost_transactions AS
SELECT row_id AS source_row_id,
    ingested_at,
    source_file,
    NULLIF(btrim(production_cost_id), ''::text) AS production_cost_id,
    period,
    btrim(financial_year) AS financial_year,
    NULLIF(btrim(product_id), ''::text) AS product_id,
    NULLIF(btrim(product_name), ''::text) AS product_name,
    NULLIF(btrim(cost_component), ''::text) AS cost_component,
    NULLIF(btrim(work_centre_id), ''::text) AS work_centre_id,
    NULLIF(btrim(work_centre), ''::text) AS work_centre,
    NULLIF(btrim(production_lot_id), ''::text) AS production_lot_id,
    cost_amount_inr,
    upper(btrim(currency)) AS currency,
    count(*) OVER (PARTITION BY NULLIF(btrim(production_cost_id), ''::text)) AS business_key_count,
        CASE
            WHEN ((NULLIF(btrim(production_cost_id), ''::text) IS NULL) OR (period IS NULL) OR (product_id IS NULL) OR (cost_component IS NULL) OR (cost_amount_inr IS NULL)) THEN 'MISSING_REQUIRED_FIELD'::text
            WHEN (count(*) OVER (PARTITION BY NULLIF(btrim(production_cost_id), ''::text)) > 1) THEN 'DUPLICATE_KEY'::text
            WHEN (cost_amount_inr < (0)::numeric) THEN 'INVALID_VALUE'::text
            ELSE 'VALID'::text
        END AS data_quality_status
   FROM raw.production_cost_transactions;


-- View: staging.stg_raw_material_purchase_transactions
CREATE OR REPLACE VIEW staging.stg_raw_material_purchase_transactions AS
SELECT row_id AS source_row_id,
    ingested_at,
    source_file,
    NULLIF(btrim(purchase_invoice_id), ''::text) AS purchase_invoice_id,
    invoice_date,
    period,
    btrim(financial_year) AS financial_year,
    NULLIF(btrim(product_id), ''::text) AS product_id,
    NULLIF(btrim(product_name), ''::text) AS product_name,
    NULLIF(btrim(vendor_id), ''::text) AS vendor_id,
    NULLIF(btrim(vendor_name), ''::text) AS vendor_name,
    NULLIF(btrim(goods_receipt_id), ''::text) AS goods_receipt_id,
    purchase_amount_inr,
    upper(btrim(currency)) AS currency,
    payment_terms_days,
    upper(NULLIF(btrim(receipt_status), ''::text)) AS receipt_status,
    count(*) OVER (PARTITION BY NULLIF(btrim(purchase_invoice_id), ''::text)) AS business_key_count,
        CASE
            WHEN ((NULLIF(btrim(purchase_invoice_id), ''::text) IS NULL) OR (invoice_date IS NULL) OR (period IS NULL) OR (purchase_amount_inr IS NULL)) THEN 'MISSING_REQUIRED_FIELD'::text
            WHEN (count(*) OVER (PARTITION BY NULLIF(btrim(purchase_invoice_id), ''::text)) > 1) THEN 'DUPLICATE_KEY'::text
            WHEN (purchase_amount_inr < (0)::numeric) THEN 'INVALID_VALUE'::text
            ELSE 'VALID'::text
        END AS data_quality_status
   FROM raw.raw_material_purchase_transactions;


-- View: staging.stg_region_master
CREATE OR REPLACE VIEW staging.stg_region_master AS
SELECT row_id AS source_row_id,
    ingested_at,
    source_file,
    NULLIF(btrim(region_id), ''::text) AS region_id,
    NULLIF(btrim(region_name), ''::text) AS region_name,
    revenue_mix,
    count(*) OVER (PARTITION BY NULLIF(btrim(region_id), ''::text)) AS business_key_count,
        CASE
            WHEN ((NULLIF(btrim(region_id), ''::text) IS NULL) OR (NULLIF(btrim(region_name), ''::text) IS NULL) OR (revenue_mix IS NULL)) THEN 'MISSING_REQUIRED_FIELD'::text
            WHEN ((revenue_mix < (0)::numeric) OR (revenue_mix > (1)::numeric)) THEN 'INVALID_VALUE'::text
            WHEN (count(*) OVER (PARTITION BY NULLIF(btrim(region_id), ''::text)) > 1) THEN 'DUPLICATE_KEY'::text
            ELSE 'VALID'::text
        END AS data_quality_status
   FROM raw.region_master;


-- View: staging.stg_revenue_detail
CREATE OR REPLACE VIEW staging.stg_revenue_detail AS
SELECT row_id AS source_row_id,
    ingested_at,
    source_file,
    period,
    btrim(financial_year) AS financial_year,
    NULLIF(btrim(product_id), ''::text) AS product_id,
    NULLIF(btrim(product_name), ''::text) AS product_name,
    NULLIF(btrim(region_id), ''::text) AS region_id,
    NULLIF(btrim(region_name), ''::text) AS region_name,
    units_sold,
    average_selling_price_inr,
    revenue_inr,
    count(*) OVER (PARTITION BY period, revenue_detail.product_id, revenue_detail.region_id) AS business_key_count,
        CASE
            WHEN ((period IS NULL) OR (financial_year IS NULL) OR (product_id IS NULL) OR (region_id IS NULL) OR (units_sold IS NULL) OR (average_selling_price_inr IS NULL) OR (revenue_inr IS NULL)) THEN 'MISSING_REQUIRED_FIELD'::text
            WHEN (count(*) OVER (PARTITION BY period, revenue_detail.product_id, revenue_detail.region_id) > 1) THEN 'DUPLICATE_KEY'::text
            WHEN ((units_sold < (0)::numeric) OR (average_selling_price_inr < (0)::numeric) OR (revenue_inr < (0)::numeric)) THEN 'INVALID_VALUE'::text
            WHEN (abs(((units_sold * average_selling_price_inr) - revenue_inr)) > 0.01) THEN 'FINANCIAL_CALCULATION_MISMATCH'::text
            ELSE 'VALID'::text
        END AS data_quality_status
   FROM raw.revenue_detail;


-- View: staging.stg_sales_invoice_transactions
CREATE OR REPLACE VIEW staging.stg_sales_invoice_transactions AS
SELECT row_id AS source_row_id,
    ingested_at,
    source_file,
    NULLIF(btrim(invoice_id), ''::text) AS invoice_id,
    invoice_date,
    period,
    btrim(financial_year) AS financial_year,
    NULLIF(btrim(product_id), ''::text) AS product_id,
    NULLIF(btrim(product_name), ''::text) AS product_name,
    NULLIF(btrim(region_id), ''::text) AS region_id,
    NULLIF(btrim(region_name), ''::text) AS region_name,
    NULLIF(btrim(customer_id), ''::text) AS customer_id,
    NULLIF(btrim(customer_name), ''::text) AS customer_name,
    NULLIF(btrim(customer_segment), ''::text) AS customer_segment,
    quantity,
    unit_price_inr,
    net_sales_inr,
    payment_terms_days,
    due_date,
    upper(btrim(currency)) AS currency,
    count(*) OVER (PARTITION BY NULLIF(btrim(invoice_id), ''::text)) AS business_key_count,
        CASE
            WHEN ((NULLIF(btrim(invoice_id), ''::text) IS NULL) OR (invoice_date IS NULL) OR (period IS NULL) OR (net_sales_inr IS NULL) OR (quantity IS NULL) OR (unit_price_inr IS NULL)) THEN 'MISSING_REQUIRED_FIELD'::text
            WHEN (count(*) OVER (PARTITION BY NULLIF(btrim(invoice_id), ''::text)) > 1) THEN 'DUPLICATE_KEY'::text
            WHEN ((quantity < (0)::numeric) OR (unit_price_inr < (0)::numeric) OR (net_sales_inr < (0)::numeric)) THEN 'INVALID_VALUE'::text
            ELSE 'VALID'::text
        END AS data_quality_status
   FROM raw.sales_invoice_transactions;


-- View: staging.stg_vendor_master
CREATE OR REPLACE VIEW staging.stg_vendor_master AS
SELECT row_id AS source_row_id,
    ingested_at,
    source_file,
    NULLIF(btrim(vendor_id), ''::text) AS vendor_id,
    NULLIF(btrim(vendor_name), ''::text) AS vendor_name,
    count(*) OVER (PARTITION BY NULLIF(btrim(vendor_id), ''::text)) AS business_key_count,
        CASE
            WHEN ((NULLIF(btrim(vendor_id), ''::text) IS NULL) OR (NULLIF(btrim(vendor_name), ''::text) IS NULL)) THEN 'MISSING_REQUIRED_FIELD'::text
            WHEN (count(*) OVER (PARTITION BY NULLIF(btrim(vendor_id), ''::text)) > 1) THEN 'DUPLICATE_KEY'::text
            ELSE 'VALID'::text
        END AS data_quality_status
   FROM raw.vendor_master;


-- ==================== FINANCE SCHEMA ====================


-- View: finance.budget_fixed_asset_debt
CREATE OR REPLACE VIEW finance.budget_fixed_asset_debt AS
WITH historical_capex AS (
         SELECT (EXTRACT(month FROM stg_monthly_cash_flow.period))::integer AS month_number,
            sum(abs(stg_monthly_cash_flow.capital_expenditure_inr)) AS monthly_capex
           FROM staging.stg_monthly_cash_flow
          WHERE (stg_monthly_cash_flow.financial_year = 'FY2025-26'::text)
          GROUP BY (EXTRACT(month FROM stg_monthly_cash_flow.period))
        ), capex_budget AS (
         SELECT historical_capex.month_number,
            historical_capex.monthly_capex,
            ((historical_capex.monthly_capex / NULLIF(sum(historical_capex.monthly_capex) OVER (), (0)::numeric)) * sum(historical_capex.monthly_capex) OVER ()) AS capex_budget
           FROM historical_capex
        ), historical_debt AS (
         SELECT stg_monthly_balance_sheet.period,
            stg_monthly_balance_sheet.debt_inr,
            COALESCE(lag(stg_monthly_balance_sheet.debt_inr) OVER (ORDER BY stg_monthly_balance_sheet.period), (54000000)::numeric) AS opening_debt
           FROM staging.stg_monthly_balance_sheet
          WHERE (stg_monthly_balance_sheet.financial_year = 'FY2025-26'::text)
        ), historical_interest AS (
         SELECT (sum(p.interest_expense_inr) / NULLIF(avg(((d.opening_debt + d.debt_inr) / (2)::numeric)), (0)::numeric)) AS annual_interest_rate
           FROM (historical_debt d
             JOIN staging.stg_monthly_pnl p ON ((p.period = d.period)))
        ), debt_movements AS (
         SELECT p.budget_period,
            p.depreciation_inr,
            c.capex_budget,
            COALESCE(lag((36000000)::numeric) OVER (ORDER BY p.budget_period), (36000000)::numeric) AS placeholder,
            row_number() OVER (ORDER BY p.budget_period) AS month_sequence
           FROM (finance.budget_monthly_pnl p
             JOIN capex_budget c ON (((EXTRACT(month FROM p.budget_period))::integer = c.month_number)))
        ), debt_schedule AS (
         SELECT debt_movements.budget_period,
            debt_movements.depreciation_inr,
            debt_movements.capex_budget,
            debt_movements.placeholder,
            debt_movements.month_sequence,
            ((36000000)::numeric - (((debt_movements.month_sequence - 1) * 1500000))::numeric) AS opening_debt,
            LEAST((1500000)::numeric, GREATEST(((36000000)::numeric - (((debt_movements.month_sequence - 1) * 1500000))::numeric), (0)::numeric)) AS debt_repayment
           FROM debt_movements
        ), asset_schedule AS (
         SELECT debt_schedule.budget_period,
            debt_schedule.depreciation_inr,
            debt_schedule.capex_budget,
            debt_schedule.placeholder,
            debt_schedule.month_sequence,
            debt_schedule.opening_debt,
            debt_schedule.debt_repayment,
            (((36000000)::numeric - (((debt_schedule.month_sequence - 1) * 1500000))::numeric) - debt_schedule.debt_repayment) AS closing_debt,
            (263245892.73 + COALESCE(sum((debt_schedule.capex_budget - debt_schedule.depreciation_inr)) OVER (ORDER BY debt_schedule.budget_period ROWS BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING), (0)::numeric)) AS opening_ppe
           FROM debt_schedule
        )
 SELECT a.budget_period,
    'FY2026-27'::text AS financial_year,
    a.opening_ppe AS opening_ppe_inr,
    a.capex_budget AS capex_additions_inr,
    (- a.depreciation_inr) AS depreciation_inr,
    ((a.opening_ppe + a.capex_budget) - a.depreciation_inr) AS closing_ppe_inr,
    a.opening_debt AS opening_debt_inr,
    (- a.debt_repayment) AS debt_repayment_cash_flow_inr,
    a.closing_debt AS closing_debt_inr,
    h.annual_interest_rate,
    ((((a.opening_debt + a.closing_debt) / (2)::numeric) * h.annual_interest_rate) / (12)::numeric) AS interest_expense_inr
   FROM (asset_schedule a
     CROSS JOIN historical_interest h);


-- View: finance.budget_monthly_balance_sheet
CREATE OR REPLACE VIEW finance.budget_monthly_balance_sheet AS
WITH opening_balance AS (
         SELECT stg_monthly_balance_sheet.cash_inr,
            stg_monthly_balance_sheet.accounts_receivable_inr,
            stg_monthly_balance_sheet.inventory_inr,
            stg_monthly_balance_sheet.net_property_plant_equipment_inr,
            stg_monthly_balance_sheet.other_assets_inr,
            stg_monthly_balance_sheet.accounts_payable_inr,
            stg_monthly_balance_sheet.accrued_expenses_inr,
            stg_monthly_balance_sheet.other_liabilities_inr,
            stg_monthly_balance_sheet.debt_inr,
            stg_monthly_balance_sheet.share_capital_inr,
            stg_monthly_balance_sheet.retained_earnings_inr
           FROM staging.stg_monthly_balance_sheet
          WHERE (stg_monthly_balance_sheet.period = '2026-03-01'::date)
        ), monthly_balances AS (
         SELECT p.budget_period,
            p.financial_year,
            c.closing_cash_inr,
            w.accounts_receivable_inr,
            w.inventory_inr,
            w.accounts_payable_inr,
            f.closing_ppe_inr,
            f.closing_debt_inr,
            p.net_income_inr,
            sum(p.net_income_inr) OVER (ORDER BY p.budget_period ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS cumulative_net_income
           FROM (((finance.budget_monthly_pnl_final p
             JOIN finance.budget_monthly_cash_flow c ON ((p.budget_period = c.budget_period)))
             JOIN finance.budget_working_capital w ON ((p.budget_period = w.budget_period)))
             JOIN finance.budget_fixed_asset_debt f ON ((p.budget_period = f.budget_period)))
        ), balance_sheet AS (
         SELECT m.budget_period,
            m.financial_year,
            m.closing_cash_inr AS cash_inr,
            m.accounts_receivable_inr,
            m.inventory_inr,
            m.closing_ppe_inr AS net_property_plant_equipment_inr,
            o.other_assets_inr,
            ((o.accounts_payable_inr * (0)::numeric) + m.accounts_payable_inr) AS accounts_payable_inr,
            o.accrued_expenses_inr,
            o.other_liabilities_inr,
            m.closing_debt_inr AS debt_inr,
            o.share_capital_inr,
            (o.retained_earnings_inr + m.cumulative_net_income) AS retained_earnings_inr
           FROM (monthly_balances m
             CROSS JOIN opening_balance o)
        ), totals AS (
         SELECT balance_sheet.budget_period,
            balance_sheet.financial_year,
            balance_sheet.cash_inr,
            balance_sheet.accounts_receivable_inr,
            balance_sheet.inventory_inr,
            balance_sheet.net_property_plant_equipment_inr,
            balance_sheet.other_assets_inr,
            balance_sheet.accounts_payable_inr,
            balance_sheet.accrued_expenses_inr,
            balance_sheet.other_liabilities_inr,
            balance_sheet.debt_inr,
            balance_sheet.share_capital_inr,
            balance_sheet.retained_earnings_inr,
            ((((balance_sheet.cash_inr + balance_sheet.accounts_receivable_inr) + balance_sheet.inventory_inr) + balance_sheet.net_property_plant_equipment_inr) + balance_sheet.other_assets_inr) AS total_assets_inr,
            (((balance_sheet.accounts_payable_inr + balance_sheet.accrued_expenses_inr) + balance_sheet.other_liabilities_inr) + balance_sheet.debt_inr) AS total_liabilities_inr,
            (balance_sheet.share_capital_inr + balance_sheet.retained_earnings_inr) AS total_equity_inr
           FROM balance_sheet
        )
 SELECT budget_period,
    financial_year,
    cash_inr,
    accounts_receivable_inr,
    inventory_inr,
    net_property_plant_equipment_inr,
    other_assets_inr,
    accounts_payable_inr,
    accrued_expenses_inr,
    other_liabilities_inr,
    debt_inr,
    share_capital_inr,
    retained_earnings_inr,
    total_assets_inr,
    total_liabilities_inr,
    total_equity_inr,
    (total_liabilities_inr + total_equity_inr) AS total_liabilities_and_equity_inr,
    ((total_assets_inr - total_liabilities_inr) - total_equity_inr) AS balance_check_inr,
        CASE
            WHEN (abs(((total_assets_inr - total_liabilities_inr) - total_equity_inr)) <= 0.05) THEN 'PASS'::text
            ELSE 'FAIL'::text
        END AS balance_status
   FROM totals;


-- View: finance.budget_monthly_cash_flow
CREATE OR REPLACE VIEW finance.budget_monthly_cash_flow AS
WITH opening_balance AS (
         SELECT stg_monthly_balance_sheet.cash_inr AS opening_cash
           FROM staging.stg_monthly_balance_sheet
          WHERE (stg_monthly_balance_sheet.period = '2026-03-01'::date)
        ), monthly_inputs AS (
         SELECT p.budget_period,
            p.financial_year,
            p.net_income_inr,
            p.depreciation_inr,
            w.change_in_ar_inr,
            w.change_in_inventory_inr,
            w.change_in_ap_inr,
            f.capex_additions_inr,
            f.debt_repayment_cash_flow_inr
           FROM ((finance.budget_monthly_pnl_final p
             JOIN finance.budget_working_capital w ON ((p.budget_period = w.budget_period)))
             JOIN finance.budget_fixed_asset_debt f ON ((p.budget_period = f.budget_period)))
        ), operating_cash_flow AS (
         SELECT monthly_inputs.budget_period,
            monthly_inputs.financial_year,
            monthly_inputs.net_income_inr,
            monthly_inputs.depreciation_inr,
            monthly_inputs.change_in_ar_inr,
            monthly_inputs.change_in_inventory_inr,
            monthly_inputs.change_in_ap_inr,
            monthly_inputs.capex_additions_inr,
            monthly_inputs.debt_repayment_cash_flow_inr,
            ((((monthly_inputs.net_income_inr + monthly_inputs.depreciation_inr) - monthly_inputs.change_in_ar_inr) - monthly_inputs.change_in_inventory_inr) + monthly_inputs.change_in_ap_inr) AS net_cash_from_operations_inr
           FROM monthly_inputs
        ), cash_movements AS (
         SELECT operating_cash_flow.budget_period,
            operating_cash_flow.financial_year,
            operating_cash_flow.net_income_inr,
            operating_cash_flow.depreciation_inr,
            operating_cash_flow.change_in_ar_inr,
            operating_cash_flow.change_in_inventory_inr,
            operating_cash_flow.change_in_ap_inr,
            operating_cash_flow.capex_additions_inr,
            operating_cash_flow.debt_repayment_cash_flow_inr,
            operating_cash_flow.net_cash_from_operations_inr,
            (- operating_cash_flow.capex_additions_inr) AS capital_expenditure_inr,
            (0)::numeric AS debt_drawdown_inr,
            operating_cash_flow.debt_repayment_cash_flow_inr AS debt_repayment_inr,
            (0)::numeric AS dividends_inr,
            operating_cash_flow.debt_repayment_cash_flow_inr AS net_cash_from_financing_inr,
            ((operating_cash_flow.net_cash_from_operations_inr - operating_cash_flow.capex_additions_inr) + operating_cash_flow.debt_repayment_cash_flow_inr) AS net_change_in_cash_inr
           FROM operating_cash_flow
        ), cumulative_cash AS (
         SELECT cash_movements.budget_period,
            cash_movements.financial_year,
            cash_movements.net_income_inr,
            cash_movements.depreciation_inr,
            cash_movements.change_in_ar_inr,
            cash_movements.change_in_inventory_inr,
            cash_movements.change_in_ap_inr,
            cash_movements.capex_additions_inr,
            cash_movements.debt_repayment_cash_flow_inr,
            cash_movements.net_cash_from_operations_inr,
            cash_movements.capital_expenditure_inr,
            cash_movements.debt_drawdown_inr,
            cash_movements.debt_repayment_inr,
            cash_movements.dividends_inr,
            cash_movements.net_cash_from_financing_inr,
            cash_movements.net_change_in_cash_inr,
            sum(cash_movements.net_change_in_cash_inr) OVER (ORDER BY cash_movements.budget_period ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS cumulative_cash_movement
           FROM cash_movements
        )
 SELECT c.budget_period,
    c.financial_year,
    (COALESCE(lag(c.cumulative_cash_movement) OVER (ORDER BY c.budget_period), (0)::numeric) + o.opening_cash) AS opening_cash_inr,
    c.net_income_inr,
    c.depreciation_inr AS depreciation_addback_inr,
    c.change_in_ar_inr AS change_in_receivables_inr,
    c.change_in_inventory_inr,
    c.change_in_ap_inr AS change_in_payables_inr,
    c.net_cash_from_operations_inr,
    c.capital_expenditure_inr,
    c.debt_drawdown_inr,
    c.debt_repayment_inr,
    c.dividends_inr,
    c.net_cash_from_financing_inr,
    c.net_change_in_cash_inr,
    (o.opening_cash + c.cumulative_cash_movement) AS closing_cash_inr
   FROM (cumulative_cash c
     CROSS JOIN opening_balance o);


-- View: finance.budget_monthly_pnl
CREATE OR REPLACE VIEW finance.budget_monthly_pnl AS
WITH revenue_budget AS (
         SELECT budget_opex_detail.budget_period,
            max(budget_opex_detail.monthly_revenue_budget_inr) AS revenue
           FROM finance.budget_opex_detail
          GROUP BY budget_opex_detail.budget_period
        ), payroll_budget AS (
         SELECT budget_payroll_detail.budget_period,
            sum(
                CASE
                    WHEN (budget_payroll_detail.payroll_bucket = 'DIRECT_LABOUR'::text) THEN budget_payroll_detail.budget_payroll_inr
                    ELSE (0)::numeric
                END) AS direct_labour,
            sum(
                CASE
                    WHEN (budget_payroll_detail.payroll_bucket = 'NON_PRODUCTION_PAYROLL'::text) THEN budget_payroll_detail.budget_payroll_inr
                    ELSE (0)::numeric
                END) AS nonproduction_payroll
           FROM finance.budget_payroll_detail
          GROUP BY budget_payroll_detail.budget_period
        ), opex_budget AS (
         SELECT budget_opex_detail.budget_period,
            sum(budget_opex_detail.budget_opex_inr) AS nonpayroll_opex
           FROM finance.budget_opex_detail
          GROUP BY budget_opex_detail.budget_period
        ), interest_baseline AS (
         SELECT sum(stg_monthly_pnl.interest_expense_inr) AS annual_interest
           FROM staging.stg_monthly_pnl
          WHERE (stg_monthly_pnl.financial_year = 'FY2025-26'::text)
        ), monthly_seasonality AS (
         SELECT (EXTRACT(month FROM stg_monthly_pnl.period))::integer AS month_number,
            (avg(stg_monthly_pnl.revenue_inr) / sum(avg(stg_monthly_pnl.revenue_inr)) OVER ()) AS monthly_share
           FROM staging.stg_monthly_pnl
          GROUP BY (EXTRACT(month FROM stg_monthly_pnl.period))
        ), monthly_interest AS (
         SELECT make_date(
                CASE
                    WHEN (monthly_seasonality.month_number >= 4) THEN 2026
                    ELSE 2027
                END, monthly_seasonality.month_number, 1) AS budget_period,
            (interest_baseline.annual_interest * monthly_seasonality.monthly_share) AS interest_expense
           FROM (monthly_seasonality
             CROSS JOIN interest_baseline)
        ), calculated_pnl AS (
         SELECT r.budget_period,
            'FY2026-27'::text AS financial_year,
            r.revenue,
            (r.revenue * 0.335) AS raw_materials,
            p.direct_labour,
            (r.revenue * 0.095) AS factory_overheads,
            p.nonproduction_payroll,
            o.nonpayroll_opex,
            (r.revenue * 0.018) AS depreciation,
            i.interest_expense
           FROM (((revenue_budget r
             JOIN payroll_budget p ON ((p.budget_period = r.budget_period)))
             JOIN opex_budget o ON ((o.budget_period = r.budget_period)))
             JOIN monthly_interest i ON ((i.budget_period = r.budget_period)))
        ), profit_calculation AS (
         SELECT calculated_pnl.budget_period,
            calculated_pnl.financial_year,
            calculated_pnl.revenue,
            calculated_pnl.raw_materials,
            calculated_pnl.direct_labour,
            calculated_pnl.factory_overheads,
            calculated_pnl.nonproduction_payroll,
            calculated_pnl.nonpayroll_opex,
            calculated_pnl.depreciation,
            calculated_pnl.interest_expense,
            ((calculated_pnl.raw_materials + calculated_pnl.direct_labour) + calculated_pnl.factory_overheads) AS total_cogs,
            (calculated_pnl.revenue - ((calculated_pnl.raw_materials + calculated_pnl.direct_labour) + calculated_pnl.factory_overheads)) AS gross_profit,
            (((calculated_pnl.revenue - ((calculated_pnl.raw_materials + calculated_pnl.direct_labour) + calculated_pnl.factory_overheads)) - calculated_pnl.nonproduction_payroll) - calculated_pnl.nonpayroll_opex) AS ebitda
           FROM calculated_pnl
        ), tax_calculation AS (
         SELECT profit_calculation.budget_period,
            profit_calculation.financial_year,
            profit_calculation.revenue,
            profit_calculation.raw_materials,
            profit_calculation.direct_labour,
            profit_calculation.factory_overheads,
            profit_calculation.nonproduction_payroll,
            profit_calculation.nonpayroll_opex,
            profit_calculation.depreciation,
            profit_calculation.interest_expense,
            profit_calculation.total_cogs,
            profit_calculation.gross_profit,
            profit_calculation.ebitda,
            (profit_calculation.ebitda - profit_calculation.depreciation) AS ebit,
            ((profit_calculation.ebitda - profit_calculation.depreciation) - profit_calculation.interest_expense) AS profit_before_tax
           FROM profit_calculation
        )
 SELECT budget_period,
    financial_year,
    revenue AS revenue_inr,
    raw_materials AS raw_materials_inr,
    direct_labour AS direct_labour_inr,
    factory_overheads AS factory_overheads_inr,
    total_cogs AS total_cogs_inr,
    gross_profit AS gross_profit_inr,
    (gross_profit / NULLIF(revenue, (0)::numeric)) AS gross_margin_pct,
    nonproduction_payroll AS nonproduction_payroll_inr,
    nonpayroll_opex AS nonpayroll_opex_inr,
    ebitda AS ebitda_inr,
    (ebitda / NULLIF(revenue, (0)::numeric)) AS ebitda_margin_pct,
    depreciation AS depreciation_inr,
    ebit AS ebit_inr,
    interest_expense AS interest_expense_inr,
    profit_before_tax AS profit_before_tax_inr,
    (GREATEST(profit_before_tax, (0)::numeric) * 0.25) AS income_tax_inr,
    (profit_before_tax - (GREATEST(profit_before_tax, (0)::numeric) * 0.25)) AS net_income_inr,
    ((profit_before_tax - (GREATEST(profit_before_tax, (0)::numeric) * 0.25)) / NULLIF(revenue, (0)::numeric)) AS net_profit_margin_pct
   FROM tax_calculation;


-- View: finance.budget_monthly_pnl_final
CREATE OR REPLACE VIEW finance.budget_monthly_pnl_final AS
WITH updated_interest AS (
         SELECT p.budget_period,
            p.financial_year,
            p.revenue_inr,
            p.raw_materials_inr,
            p.direct_labour_inr,
            p.factory_overheads_inr,
            p.total_cogs_inr,
            p.gross_profit_inr,
            p.gross_margin_pct,
            p.nonproduction_payroll_inr,
            p.nonpayroll_opex_inr,
            p.ebitda_inr,
            p.ebitda_margin_pct,
            p.depreciation_inr,
            p.ebit_inr,
            p.interest_expense_inr,
            p.profit_before_tax_inr,
            p.income_tax_inr,
            p.net_income_inr,
            p.net_profit_margin_pct,
            d.interest_expense_inr AS revised_interest_expense_inr
           FROM (finance.budget_monthly_pnl p
             JOIN finance.budget_fixed_asset_debt d ON ((p.budget_period = d.budget_period)))
        ), revised_profit AS (
         SELECT updated_interest.budget_period,
            updated_interest.financial_year,
            updated_interest.revenue_inr,
            updated_interest.raw_materials_inr,
            updated_interest.direct_labour_inr,
            updated_interest.factory_overheads_inr,
            updated_interest.total_cogs_inr,
            updated_interest.gross_profit_inr,
            updated_interest.gross_margin_pct,
            updated_interest.nonproduction_payroll_inr,
            updated_interest.nonpayroll_opex_inr,
            updated_interest.ebitda_inr,
            updated_interest.ebitda_margin_pct,
            updated_interest.depreciation_inr,
            updated_interest.ebit_inr,
            updated_interest.interest_expense_inr,
            updated_interest.profit_before_tax_inr,
            updated_interest.income_tax_inr,
            updated_interest.net_income_inr,
            updated_interest.net_profit_margin_pct,
            updated_interest.revised_interest_expense_inr,
            (updated_interest.ebit_inr - updated_interest.revised_interest_expense_inr) AS revised_pbt_inr
           FROM updated_interest
        )
 SELECT budget_period,
    financial_year,
    revenue_inr,
    raw_materials_inr,
    direct_labour_inr,
    factory_overheads_inr,
    total_cogs_inr,
    gross_profit_inr,
    gross_margin_pct,
    nonproduction_payroll_inr,
    nonpayroll_opex_inr,
    ebitda_inr,
    ebitda_margin_pct,
    depreciation_inr,
    ebit_inr,
    revised_interest_expense_inr AS interest_expense_inr,
    revised_pbt_inr AS profit_before_tax_inr,
    (GREATEST(revised_pbt_inr, (0)::numeric) * 0.25) AS income_tax_inr,
    (revised_pbt_inr - (GREATEST(revised_pbt_inr, (0)::numeric) * 0.25)) AS net_income_inr,
    ((revised_pbt_inr - (GREATEST(revised_pbt_inr, (0)::numeric) * 0.25)) / NULLIF(revenue_inr, (0)::numeric)) AS net_profit_margin_pct
   FROM revised_profit;


-- View: finance.budget_opex_detail
CREATE OR REPLACE VIEW finance.budget_opex_detail AS
WITH revenue_baseline AS (
         SELECT (sum(stg_monthly_pnl.revenue_inr) * 1.085) AS annual_revenue_budget
           FROM staging.stg_monthly_pnl
          WHERE (stg_monthly_pnl.financial_year = 'FY2025-26'::text)
        ), seasonality AS (
         SELECT (EXTRACT(month FROM stg_monthly_pnl.period))::integer AS month_number,
            (avg(stg_monthly_pnl.revenue_inr) / sum(avg(stg_monthly_pnl.revenue_inr)) OVER ()) AS monthly_share
           FROM staging.stg_monthly_pnl
          GROUP BY (EXTRACT(month FROM stg_monthly_pnl.period))
        ), monthly_revenue AS (
         SELECT make_date(
                CASE
                    WHEN (s.month_number >= 4) THEN 2026
                    ELSE 2027
                END, s.month_number, 1) AS budget_period,
            s.month_number,
            (rb.annual_revenue_budget * s.monthly_share) AS revenue_budget
           FROM (seasonality s
             CROSS JOIN revenue_baseline rb)
        ), historical_category_month AS (
         SELECT (EXTRACT(month FROM stg_operating_expense_transactions.period))::integer AS month_number,
            stg_operating_expense_transactions.department_id,
            stg_operating_expense_transactions.department_name,
            stg_operating_expense_transactions.expense_category,
            sum(stg_operating_expense_transactions.amount_inr) AS historical_expense
           FROM staging.stg_operating_expense_transactions
          WHERE ((stg_operating_expense_transactions.financial_year = 'FY2025-26'::text) AND (stg_operating_expense_transactions.expense_type = 'OPERATING EXPENSE'::text))
          GROUP BY (EXTRACT(month FROM stg_operating_expense_transactions.period)), stg_operating_expense_transactions.department_id, stg_operating_expense_transactions.department_name, stg_operating_expense_transactions.expense_category
        ), category_month_mix AS (
         SELECT historical_category_month.month_number,
            historical_category_month.department_id,
            historical_category_month.department_name,
            historical_category_month.expense_category,
            historical_category_month.historical_expense,
            (historical_category_month.historical_expense / NULLIF(sum(historical_category_month.historical_expense) OVER (PARTITION BY historical_category_month.month_number), (0)::numeric)) AS monthly_expense_mix
           FROM historical_category_month
        )
 SELECT mr.budget_period,
    'FY2026-27'::text AS financial_year,
    cm.department_id,
    cm.department_name,
    cm.expense_category,
    mr.revenue_budget AS monthly_revenue_budget_inr,
    (mr.revenue_budget * 0.115) AS monthly_opex_target_inr,
    cm.monthly_expense_mix,
    ((mr.revenue_budget * 0.115) * cm.monthly_expense_mix) AS budget_opex_inr
   FROM (monthly_revenue mr
     JOIN category_month_mix cm ON ((cm.month_number = mr.month_number)));


-- View: finance.budget_payroll_detail
CREATE OR REPLACE VIEW finance.budget_payroll_detail AS
WITH revenue_baseline AS (
         SELECT (sum(stg_monthly_pnl.revenue_inr) * 1.085) AS annual_revenue_budget
           FROM staging.stg_monthly_pnl
          WHERE (stg_monthly_pnl.financial_year = 'FY2025-26'::text)
        ), seasonality AS (
         SELECT (EXTRACT(month FROM stg_monthly_pnl.period))::integer AS month_number,
            (avg(stg_monthly_pnl.revenue_inr) / sum(avg(stg_monthly_pnl.revenue_inr)) OVER ()) AS monthly_share
           FROM staging.stg_monthly_pnl
          GROUP BY (EXTRACT(month FROM stg_monthly_pnl.period))
        ), monthly_revenue AS (
         SELECT make_date(
                CASE
                    WHEN (s.month_number >= 4) THEN 2026
                    ELSE 2027
                END, s.month_number, 1) AS budget_period,
            s.month_number,
            (rb.annual_revenue_budget * s.monthly_share) AS revenue_budget
           FROM (seasonality s
             CROSS JOIN revenue_baseline rb)
        ), historical_payroll AS (
         SELECT (EXTRACT(month FROM stg_payroll_headcount.period))::integer AS month_number,
            stg_payroll_headcount.department_id,
            stg_payroll_headcount.department_name,
            sum(stg_payroll_headcount.payroll_cost_inr) AS historical_payroll,
            avg(stg_payroll_headcount.headcount) AS historical_headcount
           FROM staging.stg_payroll_headcount
          WHERE (stg_payroll_headcount.financial_year = 'FY2025-26'::text)
          GROUP BY (EXTRACT(month FROM stg_payroll_headcount.period)), stg_payroll_headcount.department_id, stg_payroll_headcount.department_name
        ), payroll_classification AS (
         SELECT historical_payroll.month_number,
            historical_payroll.department_id,
            historical_payroll.department_name,
            historical_payroll.historical_payroll,
            historical_payroll.historical_headcount,
                CASE
                    WHEN (historical_payroll.department_id = 'D01'::text) THEN 'DIRECT_LABOUR'::text
                    ELSE 'NON_PRODUCTION_PAYROLL'::text
                END AS payroll_bucket
           FROM historical_payroll
        ), department_mix AS (
         SELECT payroll_classification.month_number,
            payroll_classification.department_id,
            payroll_classification.department_name,
            payroll_classification.historical_payroll,
            payroll_classification.historical_headcount,
            payroll_classification.payroll_bucket,
            (payroll_classification.historical_payroll / NULLIF(sum(payroll_classification.historical_payroll) OVER (PARTITION BY payroll_classification.month_number, payroll_classification.payroll_bucket), (0)::numeric)) AS department_payroll_mix
           FROM payroll_classification
        ), budget_output AS (
         SELECT mr.budget_period,
            'FY2026-27'::text AS financial_year,
            dm.department_id,
            dm.department_name,
            dm.payroll_bucket,
            mr.revenue_budget,
                CASE
                    WHEN (dm.payroll_bucket = 'DIRECT_LABOUR'::text) THEN (mr.revenue_budget * 0.105)
                    ELSE (mr.revenue_budget * 0.083)
                END AS payroll_budget_target,
            dm.department_payroll_mix,
            dm.historical_headcount AS budget_headcount,
            (
                CASE
                    WHEN (dm.payroll_bucket = 'DIRECT_LABOUR'::text) THEN (mr.revenue_budget * 0.105)
                    ELSE (mr.revenue_budget * 0.083)
                END * dm.department_payroll_mix) AS budget_payroll
           FROM (monthly_revenue mr
             JOIN department_mix dm ON ((dm.month_number = mr.month_number)))
        )
 SELECT budget_period,
    financial_year,
    department_id,
    department_name,
    payroll_bucket,
    revenue_budget AS monthly_revenue_budget_inr,
    payroll_budget_target AS monthly_payroll_target_inr,
    department_payroll_mix,
    budget_headcount,
    budget_payroll AS budget_payroll_inr,
    (budget_payroll / NULLIF(budget_headcount, (0)::numeric)) AS monthly_payroll_cost_per_employee_inr
   FROM budget_output;


-- View: finance.budget_working_capital
CREATE OR REPLACE VIEW finance.budget_working_capital AS
WITH opening_balance AS (
         SELECT stg_monthly_balance_sheet.accounts_receivable_inr AS opening_ar,
            stg_monthly_balance_sheet.inventory_inr AS opening_inventory,
            stg_monthly_balance_sheet.accounts_payable_inr AS opening_ap
           FROM staging.stg_monthly_balance_sheet
          WHERE (stg_monthly_balance_sheet.period = '2026-03-01'::date)
        ), assumptions AS (
         SELECT max(stg_business_assumptions.assumption_value) FILTER (WHERE (lower(stg_business_assumptions.assumption_name) = 'dso'::text)) AS dso,
            max(stg_business_assumptions.assumption_value) FILTER (WHERE (lower(stg_business_assumptions.assumption_name) = 'inventory days'::text)) AS inventory_days,
            max(stg_business_assumptions.assumption_value) FILTER (WHERE (lower(stg_business_assumptions.assumption_name) = 'dpo'::text)) AS dpo
           FROM staging.stg_business_assumptions
        ), monthly_calculation AS (
         SELECT p.budget_period,
            p.revenue_inr,
            p.total_cogs_inr,
            p.raw_materials_inr,
            EXTRACT(day FROM (date_trunc('month'::text, (p.budget_period)::timestamp with time zone) + '1 mon -1 days'::interval)) AS days_in_month,
            a.dso,
            a.inventory_days,
            a.dpo,
            ((p.revenue_inr / EXTRACT(day FROM (date_trunc('month'::text, (p.budget_period)::timestamp with time zone) + '1 mon -1 days'::interval))) * a.dso) AS budget_ar,
            ((p.total_cogs_inr / EXTRACT(day FROM (date_trunc('month'::text, (p.budget_period)::timestamp with time zone) + '1 mon -1 days'::interval))) * a.inventory_days) AS budget_inventory,
            ((p.raw_materials_inr / EXTRACT(day FROM (date_trunc('month'::text, (p.budget_period)::timestamp with time zone) + '1 mon -1 days'::interval))) * a.dpo) AS budget_ap
           FROM (finance.budget_monthly_pnl p
             CROSS JOIN assumptions a)
        ), balance_changes AS (
         SELECT monthly_calculation.budget_period,
            monthly_calculation.revenue_inr,
            monthly_calculation.total_cogs_inr,
            monthly_calculation.raw_materials_inr,
            monthly_calculation.days_in_month,
            monthly_calculation.dso,
            monthly_calculation.inventory_days,
            monthly_calculation.dpo,
            monthly_calculation.budget_ar,
            monthly_calculation.budget_inventory,
            monthly_calculation.budget_ap,
            COALESCE(lag(monthly_calculation.budget_ar) OVER (ORDER BY monthly_calculation.budget_period), ( SELECT opening_balance.opening_ar
                   FROM opening_balance)) AS previous_ar,
            COALESCE(lag(monthly_calculation.budget_inventory) OVER (ORDER BY monthly_calculation.budget_period), ( SELECT opening_balance.opening_inventory
                   FROM opening_balance)) AS previous_inventory,
            COALESCE(lag(monthly_calculation.budget_ap) OVER (ORDER BY monthly_calculation.budget_period), ( SELECT opening_balance.opening_ap
                   FROM opening_balance)) AS previous_ap
           FROM monthly_calculation
        )
 SELECT budget_period,
    'FY2026-27'::text AS financial_year,
    revenue_inr,
    total_cogs_inr,
    raw_materials_inr,
    dso,
    inventory_days,
    dpo,
    budget_ar AS accounts_receivable_inr,
    budget_inventory AS inventory_inr,
    budget_ap AS accounts_payable_inr,
    (budget_ar - previous_ar) AS change_in_ar_inr,
    (budget_inventory - previous_inventory) AS change_in_inventory_inr,
    (budget_ap - previous_ap) AS change_in_ap_inr
   FROM balance_changes;


-- View: finance.fct_monthly_financials
CREATE OR REPLACE VIEW finance.fct_monthly_financials AS
SELECT p.period,
    p.financial_year,
    p.revenue_inr,
    p.raw_materials_inr,
    p.direct_labour_inr,
    p.factory_overheads_inr,
    p.total_cogs_inr,
    p.gross_profit_inr,
    round(((p.gross_profit_inr / NULLIF(p.revenue_inr, (0)::numeric)) * (100)::numeric), 2) AS gross_margin_pct,
    p.nonproduction_payroll_inr,
    p.nonpayroll_opex_inr,
    p.depreciation_inr,
    p.ebitda_inr,
    round(((p.ebitda_inr / NULLIF(p.revenue_inr, (0)::numeric)) * (100)::numeric), 2) AS ebitda_margin_pct,
    p.ebit_inr,
    round(((p.ebit_inr / NULLIF(p.revenue_inr, (0)::numeric)) * (100)::numeric), 2) AS ebit_margin_pct,
    p.interest_expense_inr,
    p.profit_before_tax_inr,
    p.income_tax_inr,
    p.net_income_inr,
    round(((p.net_income_inr / NULLIF(p.revenue_inr, (0)::numeric)) * (100)::numeric), 2) AS net_profit_margin_pct,
    b.cash_inr,
    b.accounts_receivable_inr,
    b.inventory_inr,
    b.net_property_plant_equipment_inr,
    b.other_assets_inr,
    b.total_assets_inr,
    b.accounts_payable_inr,
    b.accrued_expenses_inr,
    b.other_liabilities_inr,
    b.debt_inr,
    b.total_liabilities_inr,
    b.share_capital_inr,
    b.retained_earnings_inr,
    b.total_equity_inr,
    b.total_liabilities_and_equity_inr,
    b.balance_check_inr,
    c.opening_cash_inr,
    c.net_income_inr AS cash_flow_net_income_inr,
    c.depreciation_addback_inr,
    c.change_in_receivables_inr,
    c.change_in_inventory_inr,
    c.change_in_payables_inr,
    c.change_in_accruals_inr,
    c.net_cash_from_operations_inr,
    c.capital_expenditure_inr,
    c.debt_drawdown_inr,
    c.debt_repayment_inr,
    c.dividends_inr,
    c.net_cash_from_financing_inr,
    c.closing_cash_inr
   FROM ((staging.stg_monthly_pnl p
     LEFT JOIN staging.stg_monthly_balance_sheet b ON ((p.period = b.period)))
     LEFT JOIN staging.stg_monthly_cash_flow c ON ((p.period = c.period)));


-- View: finance.fct_monthly_kpis
CREATE OR REPLACE VIEW finance.fct_monthly_kpis AS
WITH monthly_metrics AS (
         SELECT fct_monthly_financials.period,
            fct_monthly_financials.financial_year,
            fct_monthly_financials.revenue_inr,
            fct_monthly_financials.gross_profit_inr,
            fct_monthly_financials.gross_margin_pct,
            fct_monthly_financials.ebitda_inr,
            fct_monthly_financials.ebitda_margin_pct,
            fct_monthly_financials.ebit_inr,
            fct_monthly_financials.net_income_inr,
            fct_monthly_financials.net_profit_margin_pct,
            fct_monthly_financials.cash_inr,
            fct_monthly_financials.closing_cash_inr,
            fct_monthly_financials.accounts_receivable_inr,
            fct_monthly_financials.inventory_inr,
            fct_monthly_financials.accounts_payable_inr,
            fct_monthly_financials.accrued_expenses_inr,
            fct_monthly_financials.debt_inr,
            fct_monthly_financials.total_equity_inr,
            fct_monthly_financials.net_cash_from_operations_inr,
            lag(fct_monthly_financials.revenue_inr, 1) OVER (ORDER BY fct_monthly_financials.period) AS previous_month_revenue,
            lag(fct_monthly_financials.revenue_inr, 12) OVER (ORDER BY fct_monthly_financials.period) AS previous_year_revenue,
            lag(fct_monthly_financials.ebitda_inr, 12) OVER (ORDER BY fct_monthly_financials.period) AS previous_year_ebitda
           FROM finance.fct_monthly_financials
        )
 SELECT period,
    financial_year,
    revenue_inr,
    previous_month_revenue,
    previous_year_revenue,
    round((((revenue_inr / NULLIF(previous_month_revenue, (0)::numeric)) - (1)::numeric) * (100)::numeric), 2) AS revenue_mom_growth_pct,
    round((((revenue_inr / NULLIF(previous_year_revenue, (0)::numeric)) - (1)::numeric) * (100)::numeric), 2) AS revenue_yoy_growth_pct,
    gross_profit_inr,
    gross_margin_pct,
    ebitda_inr,
    ebitda_margin_pct,
    ebit_inr,
    net_income_inr,
    net_profit_margin_pct,
    round((((ebitda_inr / NULLIF(previous_year_ebitda, (0)::numeric)) - (1)::numeric) * (100)::numeric), 2) AS ebitda_yoy_growth_pct,
    cash_inr,
    accounts_receivable_inr,
    inventory_inr,
    accounts_payable_inr,
    accrued_expenses_inr,
    (((accounts_receivable_inr + inventory_inr) - accounts_payable_inr) - accrued_expenses_inr) AS operating_working_capital_proxy_inr,
    debt_inr,
    total_equity_inr,
    round((debt_inr / NULLIF(total_equity_inr, (0)::numeric)), 2) AS debt_to_equity_ratio,
    net_cash_from_operations_inr,
    closing_cash_inr,
    round((net_cash_from_operations_inr / NULLIF(net_income_inr, (0)::numeric)), 2) AS operating_cash_flow_to_net_income_ratio
   FROM monthly_metrics;
