# Release 1.0 packaging status

## Included in this package
- 19 synthetic raw CSV datasets, 151,448 rows.
- Excel integration-ready workbook plus separate VBA module and setup/event source.
- Raw-table setup SQL.
- Exported definitions for 17 staging views and 10 finance views (27 total).
- Reconstructed SQL financial validation controls and the 252-row result export (252 PASS, 0 FAIL, 0 REVIEW across seven checks and 36 months).
- Database object/column inventory and AI audit/run-history exports.
- Implementation handbook and project documentation.

## Still outstanding
- Actual tested n8n workflow JSON export from the live development instance; not included yet.
- User-side confirmation of the `.xlsm` macro button after opening on Windows. The package includes `.xlsx` plus VBA source, not a macro-enabled workbook.
- Genuine screenshots suitable for the public repository.

## Scope and limitations
- SQL assets are exported/reference scripts, not a guaranteed one-click deployment. Create schemas/raw tables and load source CSVs before restoring views; inspect view dependencies. The original `asterion_fpna` schema SQL is retained as historical package content and is not equivalent to the current Supabase raw/staging/finance schema.
- Deterministic validation PASS results demonstrate internal consistency of synthetic data only. An AI run-history REVIEW item remains subject to human review.
- Power BI dashboards are Release 2.0 and are not included as completed work.
- No secrets, API keys, webhook auth keys, or database credentials should be committed.
