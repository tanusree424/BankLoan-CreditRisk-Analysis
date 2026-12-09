# Bank Loan & Credit Risk Analysis

**An end-to-end data analytics portfolio project using Python, MySQL, Power BI and DAX.**

![Python](https://img.shields.io/badge/Python-Data%20Analysis-3776AB)
![MySQL](https://img.shields.io/badge/MySQL-SQL%20Analysis-4479A1)
![Power BI](https://img.shields.io/badge/Power%20BI-Dashboard-F2C811)

## Project Overview

This project analyzes a synthetic bank loan portfolio to understand loan performance, customer risk profiles, financial affordability, repayment behavior and outstanding credit exposure. It combines data preparation, exploratory data analysis, SQL analysis and interactive business intelligence reporting to identify borrower and loan characteristics associated with elevated default rates.

> **Dataset disclaimer:** This project uses synthetic banking data for educational and portfolio purposes. It does not represent an actual bank or its customers. The risk classification is an illustrative analytical framework, not a validated credit scoring model.

## Business Problem

Which types of borrowers and loans are associated with higher default risk, and how can a bank identify vulnerable portfolio segments and prioritize repayment monitoring?

## Business Objectives

- Evaluate loan applications, issued loans, disbursement and portfolio default rates.
- Identify customer characteristics associated with higher observed default rates.
- Examine credit scores, income, employment stability and repayment affordability.
- Analyze collection efficiency, repayment delays and collection shortfalls.
- Combine credit score and EMI burden to classify loan risk and evaluate risk concentration.
- Translate analytical findings into actionable, evidence-based business recommendations.

## Tools and Technologies

| Tool | Purpose |
| --- | --- |
| Python, Pandas, NumPy | Data cleaning, exploratory analysis and feature engineering |
| Jupyter Notebook | Reproducible analytical workflow |
| MySQL, SQL | Data storage, aggregation and business analysis |
| Power Query | Data transformation and preparation for reporting |
| Power BI | Interactive dashboards and visual analysis |
| DAX | KPI calculations, default rates, collection metrics and risk lift |

## Dataset Overview

The project integrates four core data entities:

| Dataset | Description |
| --- | --- |
| Customers | Demographics, income, employment, credit scores and existing debt |
| Applications | Requested loan amounts, purposes, application dates and decisions |
| Loans | Issued principal, interest rates, loan terms, default flags and outstanding principal |
| Repayments | Scheduled payments, actual payments, due dates and repayment delays |

Loan-level analytical and repayment performance tables support the reporting workflow.

## Project Workflow

1. **Data cleaning:** Inspect missing values, duplicates, data types and inconsistent records.
2. **Exploratory data analysis:** Examine distributions, outliers and relationships across customer and loan attributes.
3. **Feature engineering:** Create credit score bands, income bands, employment stability groups, loan segments, estimated monthly EMI, EMI-to-income ratios, loan-to-income ratios, debt-to-income indicators and repayment metrics.
4. **SQL analysis:** Load prepared data into MySQL and perform business-focused analysis covering portfolio performance, customer risk, affordability, loan characteristics, repayment performance and combined risk factors.
5. **Data modeling:** Prepare reporting tables, relationships, date filters and DAX measures in Power BI.
6. **Dashboard development:** Build five interactive report pages with KPI cards, charts, slicers and page navigation.
7. **Business interpretation:** Identify risk concentrations, evaluate repayment performance and document recommendations and limitations.

## Power BI Dashboards

### 1. Portfolio Overview

Provides an executive view of loan applications, issued loans, disbursed principal, default rates and interest rates. Visuals examine disbursement trends, regional distribution, loan status, employment type, loan purpose and loan term.

### 2. Customer Risk Analysis

Examines observed default rates across credit score bands, income bands, age groups, employment stability and regions. A scatter chart explores the relationship between credit score and annual income.

### 3. Financial Risk Analysis

Evaluates loan affordability and financial exposure through EMI burden, loan size, loan term, interest rate bands and income-related metrics. A scatter chart compares monthly income with estimated monthly EMI.

### 4. Repayment Risk Analysis

Tracks scheduled and collected amounts, collection rate, collection shortfall, repayment delays and delinquency. Visuals compare repayment performance across loan segments and regions.

### 5. Risk Intelligence Analysis

Combines credit score and EMI burden into illustrative risk categories. The dashboard includes a risk heatmap, default rates by risk category, risk distribution, high-risk outstanding exposure and credit score risk lift.

## Key Performance Indicators

The following figures are from the submitted dashboard screenshots with slicers set to All. Amounts are rounded where appropriate.

| KPI | Reported result |
| --- | ---: |
| Loan applications | 8,449 |
| Issued loans | 2,738 |
| Total disbursed principal | ₹130.74 crore |
| Flagged defaulted loans | 90 |
| Portfolio default rate | 3.29% |
| Average interest rate | 16.52% |
| Average loan amount | ₹4,77,484 |
| Average monthly EMI | ₹22,112.96 |
| Average EMI-to-income ratio | 41.31% |
| Collection rate | 94.88% |
| Collection shortfall | ₹4.68 crore |
| High-risk loans | 704 |
| High-risk share of issued loans | 25.71% |
| High-risk default rate | 8.24% |
| High-risk risk lift | 2.51× |
| High-risk outstanding exposure | Approximately ₹44.03 crore |

## Key Business Insights

- **Credit quality:** The Poor credit score band exhibits the highest observed default rate and a risk lift of approximately 3.89× relative to the portfolio baseline.
- **Income and affordability:** Low-income borrowers and loans with very high EMI burden show elevated observed default rates. These patterns support further investigation of repayment affordability.
- **Loan size:** Very large loans show the highest observed default rate among loan-size segments. Large loans account for the largest amount of high-risk outstanding principal, highlighting the distinction between default frequency and monetary exposure.
- **Repayment behavior:** The reported collection rate is 94.88%, leaving a collection shortfall of approximately ₹4.68 crore. The repayment scatter chart indicates that longer delays are associated with weaker collection performance, subject to verification of its axis field.
- **Combined risk:** The illustrative high-risk category records an 8.24% default rate versus 3.29% for the portfolio, a difference of 4.95 percentage points and a risk lift of approximately 2.51×.

These are descriptive associations in synthetic data, not evidence of causal relationships or future default probabilities.

## Business Recommendations

- Investigate combined credit score and affordability indicators rather than relying on a single risk factor.
- Review affordability and repayment capacity for high-EMI-burden loan segments.
- Prioritize monitoring of high-risk outstanding balances and large-loan exposure.
- Explore early repayment reminders and appropriate borrower support for emerging delinquency.
- Monitor collection performance by region and loan segment, accounting for sample size and portfolio composition.
- Validate risk thresholds on independent data before considering any operational use. Review fairness, data quality and regulatory requirements before applying risk rules to real lending decisions.

## Data Quality and Analytical Limitations

- The overview reports 90 flagged defaults, while the loan-status distribution implies 111 loans labeled Defaulted. These definitions require reconciliation.
- The customer page reports 6,000 borrowers, which may include customers without issued loans. Unique issued borrowers and unique defaulted borrowers should be verified separately.
- Risk and delinquency donut charts display 2,716 loans versus 2,738 issued loans. Investigate missing categories, filters or unmatched records before final publication.
- The High-Risk Loans card displays 70400% because a count is formatted as a percentage. The reported count is 704.
- The repayment scatter chart has an inconsistent X-axis title; confirm the underlying days-past-due field. The financial page's Loan-to-Income Ratio visual also displays income bands and needs a title or field correction.
- Collection rate and shortfall should be validated against the same repayment reporting cutoff. A net collection shortfall is not necessarily current arrears.
- The proposed risk categories are rule-based, not statistically validated predictions. Repayment behavior observed after loan issuance should not be used as an origination-time predictor without appropriate time controls.

## Suggested Repository Structure

Organize the repository as follows, adapting the filenames to your actual files:

```text
Bank-Loan-Credit-Risk-Analysis/
├── data/                 # Synthetic raw and cleaned datasets
├── notebooks/            # Python cleaning, EDA and feature engineering
├── sql/                  # SQL scripts and business queries
├── powerbi/              # Power BI report (.pbix)
├── dashboards/           # Screenshots of the five report pages
├── reports/              # Business insights report
└── README.md
```

## How to Explore the Project

1. Review the data preparation and feature engineering notebooks.
2. Import the prepared datasets into MySQL and execute the SQL analysis scripts.
3. Open the Power BI report in Power BI Desktop. Update local data source paths and database connection settings if required.
4. Explore the five report pages using the navigation buttons and slicers.
5. Review the business insights report and data validation notes.

## Conclusion

This project demonstrates an end-to-end analytical approach to credit risk assessment, combining data preparation, SQL, business intelligence and business interpretation. The analysis highlights how credit quality, affordability, loan size and repayment behavior can be examined together to understand portfolio risk concentrations and support further investigation.
