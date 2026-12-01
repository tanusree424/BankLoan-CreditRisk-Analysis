# Bank Loan & Credit Risk Analysis — Dataset Guide

**Data disclaimer:** Fully synthetic, simulated Indian retail lending data. No real bank, applicant, or customer records. Deliberately unclean for learning. Currency INR. Do not use for real credit decisions.

## Files and grain

| File | Grain | Rows including injected duplicates | Key |
|---|---|---:|---|
| customers_raw.csv | one customer | 6,024 | customer_id |
| applications_raw.csv | one application | 8,532 | application_id |
| loans_raw.csv | one issued loan | 2,758 | loan_id |
| repayments_raw.csv | one scheduled installment | 41,962 | payment_id |

## Join relationships

- `customers.customer_id` 1 → many `applications.customer_id`
- `applications.application_id` 1 → 0/1 `loans.application_id`
- `loans.loan_id` 1 → many `repayments.loan_id`
- `loans.customer_id` also points to `customers.customer_id` for reconciliation

Deduplicate by keys and investigate inconsistencies before modeling. **Do not join repayments directly into a loan-level aggregation without pre-aggregating payments**, or you will duplicate loan principal and default counts.

## Columns

**customers:** customer_id, age, gender, annual_income_inr, employment_type, employment_years, region, existing_debt_inr, credit_score, customer_since.

**applications:** application_id, customer_id, application_date, requested_amount_inr, loan_purpose, loan_term_months, interest_rate_pct, application_status, decision_date, reported_monthly_income_inr.

**loans:** loan_id, application_id, customer_id, disbursement_date, principal_inr, annual_interest_rate_pct, term_months, loan_status, default_flag, outstanding_principal_inr.

**repayments:** payment_id, loan_id, due_date, payment_date, scheduled_amount_inr, paid_amount_inr, days_past_due, payment_status.

## Known intentional data-quality issues

- Exact duplicate rows / duplicate IDs in each file
- Inconsistent case and whitespace in categories and statuses
- Missing and placeholder values (`N/A`, `unknown`, blank)
- Misspelled regions, invalid negative or absent incomes and requested amounts
- Missing or malformed payment dates
- Some simulated payment dates and status fields may not align perfectly; validate before analysis

## Business metrics and denominators

- **Application approval rate:** approved unique applications / all valid unique applications.
- **Loan default rate (count):** unique defaulted loans / all unique issued loans with a known outcome. This is a *snapshot proxy*, not a fully matured cohort default probability.
- **Defaulted principal share:** sum original principal for defaulted loans / sum original principal for all issued loans. Not realized credit loss.
- **Average credit score / income:** compute over valid observed values; track missingness separately.
- **Debt-to-income proxy:** `(existing_debt_inr * 0.16 + requested_amount_inr * 0.20) / annual_income_inr`. This is an illustrative annual burden proxy, not a lender-standard DTI measure.
- **Delinquency:** overdue / late payment indicators from installments; avoid using post-origination delinquency as a predictor at application time.

## Important analytical safeguards

1. The dataset intentionally makes credit score, income-to-loan burden, and employment correlate with outcomes. Findings describe the **simulation**, not real-world causal evidence.
2. `default_flag`, `loan_status`, `outstanding_principal_inr`, and repayment history are **post-origination outcomes**; never use them as inputs to a model claiming to predict risk at application time.
3. Rejected applications do not have observable loan defaults. Compare default only among disbursed loans and explain selection bias.
4. Older and newer loans have unequal observation windows; compare vintage/cohort and loan age before making default-risk claims.
5. Gender and age are present for exploratory fairness auditing; avoid recommending discriminatory lending decisions or using protected traits to deny credit.
6. No recoveries, actual losses, verified billing histories, or true loan performance time series are modeled.

## Suggested project workflow

1. Profile each raw file in Python (`shape`, `info`, missingness, duplicates, unique keys).
2. Standardize categories, parse dates, coerce numeric types, flag invalid values, resolve duplicates, and preserve a cleaning audit log.
3. Export four cleaned CSVs and load into MySQL with primary/foreign keys or validated staging tables.
4. Write SQL JOIN and CTE queries for approvals, defaults, loan purpose, income bands, credit score bands, and cohorts.
5. Perform Python EDA with distribution plots and group-level comparisons; quantify sample sizes and missingness.
6. Build Power BI pages: (1) Loan Portfolio Overview, (2) Credit Risk & Default Drivers, (3) Repayment & Delinquency Monitoring.
7. Write a business insights report separating observation, possible explanation, recommendation, and limitation.

## Suggested Power BI DAX (after building a one-to-many star-like model)

```dax
Applications = DISTINCTCOUNT(applications[application_id])
Approved Applications = CALCULATE([Applications], applications[application_status] = "Approved")
Approval Rate % = DIVIDE([Approved Applications], [Applications])
Issued Loans = DISTINCTCOUNT(loans[loan_id])
Defaulted Loans = CALCULATE([Issued Loans], loans[default_flag] = 1)
Default Rate % = DIVIDE([Defaulted Loans], [Issued Loans])
Total Disbursed = SUM(loans[principal_inr])
```

For true outcome-complete default rates, define an appropriate matured cohort and exclude unknown outcomes; the simplified DAX above is a descriptive snapshot.
