# Validation evidence

`Asterion_Financial_Validation_Run_Results.csv` contains 252 period-level results: seven financial controls across 36 months. The exported run shows 252 PASS, zero FAIL, and zero REVIEW. Maximum absolute differences: balance sheet equation ₹0.00; cash flow to balance sheet cash ₹0.00; net income cross-check ₹0.00; non-production payroll to P&L ₹0.02; operating expense detail to P&L ₹0.04; production cost detail to P&L ₹0.00; revenue detail to P&L ₹0.02.

The controls cover balance sheet equation, cash flow-to-balance-sheet cash, net income cross-check, non-production payroll, operating expense detail, production cost detail, and revenue detail. Amounts are synthetic and the checks validate internal consistency of this demonstration dataset, not real-world financial accuracy or audit assurance.

The two AI audit exports are separate records from AI-assisted review. An AI REVIEW status in the run-history export is not overridden by the 252 deterministic SQL PASS results; AI commentary remains advisory and human review is required.
